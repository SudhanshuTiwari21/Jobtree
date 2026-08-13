import db from '../database/connection.js';
import s3Service from './s3Service.js';
import pushService from './pushService.js';
import logger from '../utils/logger.js';

/**
 * Reels: short video/photo posts shared across the whole app (seekers + owners).
 * Includes an Instagram-style ranked, infinite-scroll feed plus the full social
 * layer (likes, comments, saves, reports, views) and an owner→seeker "connect"
 * bridge so owners can chat/hire/schedule straight from a creator's profile.
 */
class ReelService {
  // ----------------------------------------------------------------------------
  // Author / viewer helpers
  // ----------------------------------------------------------------------------

  _authorTargetType(authorType) {
    return authorType === 'owner' ? 'owner' : 'seeker';
  }

  async _getViewerContext(userType, userId) {
    if (userType === 'seeker') {
      const r = await db.query(
        `SELECT id, full_name, city, preferred_role, skills FROM seeker_profiles WHERE id = $1`,
        [userId]
      );
      const s = r.rows[0] || {};
      return {
        userType,
        userId,
        city: s.city || null,
        role: s.preferred_role || null,
        skills: this._asArray(s.skills),
      };
    }
    const r = await db.query(`SELECT id, salon_name, city FROM salons WHERE id = $1`, [userId]);
    const s = r.rows[0] || {};
    // Owners are usually looking for candidates for the roles they hire for.
    const roleRes = await db.query(
      `SELECT job_role FROM jobs WHERE salon_id = $1 AND status = 'active' ORDER BY created_at DESC LIMIT 10`,
      [userId]
    ).catch(() => ({ rows: [] }));
    return {
      userType,
      userId,
      city: s.city || null,
      role: null,
      hiringRoles: roleRes.rows.map((x) => x.job_role).filter(Boolean),
      skills: [],
    };
  }

  _asArray(val) {
    if (Array.isArray(val)) return val;
    if (typeof val === 'string') {
      try {
        const p = JSON.parse(val);
        return Array.isArray(p) ? p : [];
      } catch {
        return [];
      }
    }
    return [];
  }

  /** Batch-load primary salon logo/photo for avatar rings on owner reels. */
  async _loadSalonAvatarUrls(salonIds) {
    const map = new Map();
    if (!salonIds.length) return map;
    const mediaRes = await db.query(
      `SELECT DISTINCT ON (salon_id) salon_id, media_url
       FROM salon_media
       WHERE salon_id = ANY($1::uuid[]) AND media_type IN ('logo', 'photo')
       ORDER BY salon_id, is_primary DESC, display_order ASC NULLS LAST`,
      [salonIds]
    );
    await Promise.all(
      mediaRes.rows.map(async (m) => {
        if (m.media_url) {
          map.set(m.salon_id, await s3Service.presignGetUrl(m.media_url));
        }
      })
    );
    return map;
  }

  async _getActorDisplayName(userType, userId) {
    if (userType === 'seeker') {
      const r = await db.query(`SELECT full_name FROM seeker_profiles WHERE id = $1`, [userId]);
      return r.rows[0]?.full_name || 'Someone';
    }
    const r = await db.query(`SELECT salon_name, owner_name FROM salons WHERE id = $1`, [userId]);
    const row = r.rows[0];
    return row?.salon_name || row?.owner_name || 'Someone';
  }

  _reelDeepLink(authorType, reelId) {
    const host = authorType === 'owner' ? 'owner' : 'seeker';
    return `app://${host}/reels/${reelId}`;
  }

  /**
   * Attach author display info + viewer-specific flags (liked/saved) and presign media.
   */
  async _enrichReels(rows, viewer) {
    if (rows.length === 0) return [];

    const seekerIds = [...new Set(rows.filter((r) => r.author_type === 'seeker').map((r) => r.author_id))];
    const salonIds = [...new Set(rows.filter((r) => r.author_type === 'owner').map((r) => r.author_id))];

    const seekerMap = {};
    if (seekerIds.length) {
      const sr = await db.query(
        `SELECT id, full_name, profile_photo_url, preferred_role, city FROM seeker_profiles WHERE id = ANY($1::uuid[])`,
        [seekerIds]
      );
      for (const row of sr.rows) seekerMap[row.id] = row;
    }

    const salonMap = {};
    const salonAvatarMap = await this._loadSalonAvatarUrls(salonIds);
    if (salonIds.length) {
      const or = await db.query(
        `SELECT id, salon_name, owner_name, city, verification_status FROM salons WHERE id = ANY($1::uuid[])`,
        [salonIds]
      );
      for (const row of or.rows) salonMap[row.id] = row;
    }

    // Viewer-specific liked / saved sets
    const reelIds = rows.map((r) => r.id);
    const likedSet = new Set();
    const savedSet = new Set();
    if (viewer && viewer.userId) {
      const [lr, svr] = await Promise.all([
        db.query(
          `SELECT reel_id FROM reel_likes WHERE user_type = $1 AND user_id = $2 AND reel_id = ANY($3::uuid[])`,
          [viewer.userType, viewer.userId, reelIds]
        ),
        db.query(
          `SELECT reel_id FROM reel_saves WHERE user_type = $1 AND user_id = $2 AND reel_id = ANY($3::uuid[])`,
          [viewer.userType, viewer.userId, reelIds]
        ),
      ]);
      for (const row of lr.rows) likedSet.add(row.reel_id);
      for (const row of svr.rows) savedSet.add(row.reel_id);
    }

    return Promise.all(
      rows.map(async (r) => {
        let author;
        if (r.author_type === 'seeker') {
          const s = seekerMap[r.author_id] || {};
          author = {
            id: r.author_id,
            type: 'seeker',
            name: s.full_name || 'Job seeker',
            avatarUrl: s.profile_photo_url ? await s3Service.presignGetUrl(s.profile_photo_url) : null,
            role: s.preferred_role || null,
            city: s.city || null,
            verified: false,
          };
        } else {
          const o = salonMap[r.author_id] || {};
          author = {
            id: r.author_id,
            type: 'owner',
            name: o.salon_name || o.owner_name || 'Salon',
            avatarUrl: salonAvatarMap.get(r.author_id) || null,
            role: null,
            city: o.city || null,
            verified: o.verification_status === 'verified',
          };
        }

        return {
          id: r.id,
          mediaType: r.media_type,
          mediaUrl: await s3Service.presignGetUrl(r.media_url),
          thumbnailUrl: r.thumbnail_url ? await s3Service.presignGetUrl(r.thumbnail_url) : null,
          caption: r.caption || '',
          jobRole: r.job_role || null,
          city: r.city || null,
          likeCount: r.like_count,
          commentCount: r.comment_count,
          viewCount: r.view_count,
          shareCount: r.share_count,
          createdAt: r.created_at,
          author,
          isLiked: likedSet.has(r.id),
          isSaved: savedSet.has(r.id),
          isMine: viewer && r.author_type === viewer.userType && r.author_id === viewer.userId,
        };
      })
    );
  }

  // ----------------------------------------------------------------------------
  // Create / delete
  // ----------------------------------------------------------------------------

  async createReel(userType, userId, { mediaType, mediaUrl, thumbnailUrl, caption, jobRole, city }) {
    if (!mediaUrl) {
      throw Object.assign(new Error('mediaUrl is required'), { statusCode: 400 });
    }
    const type = mediaType === 'image' ? 'image' : 'video';

    // Fall back to the author's own city if none supplied.
    let reelCity = city || null;
    if (!reelCity) {
      const table = userType === 'seeker' ? 'seeker_profiles' : 'salons';
      const cr = await db.query(`SELECT city FROM ${table} WHERE id = $1`, [userId]).catch(() => ({ rows: [] }));
      reelCity = cr.rows[0]?.city || null;
    }

    const result = await db.query(
      `INSERT INTO reels (author_type, author_id, media_type, media_url, thumbnail_url, caption, job_role, city)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
       RETURNING *`,
      [this._authorTargetType(userType), userId, type, mediaUrl, thumbnailUrl || null, caption || null, jobRole || null, reelCity]
    );

    const viewer = { userType, userId };
    const [enriched] = await this._enrichReels(result.rows, viewer);
    return enriched;
  }

  async deleteReel(userType, userId, reelId) {
    const r = await db.query(`SELECT author_type, author_id FROM reels WHERE id = $1`, [reelId]);
    if (r.rows.length === 0) throw Object.assign(new Error('Reel not found'), { statusCode: 404 });
    const reel = r.rows[0];
    if (reel.author_type !== this._authorTargetType(userType) || reel.author_id !== userId) {
      throw Object.assign(new Error('Not allowed'), { statusCode: 403 });
    }
    await db.query(`UPDATE reels SET is_active = false, updated_at = CURRENT_TIMESTAMP WHERE id = $1`, [reelId]);
    return { deleted: true };
  }

  // ----------------------------------------------------------------------------
  // Feed (Instagram-style ranking + infinite scroll)
  // ----------------------------------------------------------------------------

  /**
   * Ranked feed for a viewer. Prioritises fresh, engaging, relevant, unseen reels.
   * Infinite scroll: unseen reels rank first; once exhausted, previously-seen
   * reels are recycled so the feed never truly ends.
   */
  async getFeed(userType, userId, { limit = 10, offset = 0 } = {}) {
    const viewer = await this._getViewerContext(userType, userId);
    const targetType = this._authorTargetType(userType);
    const poolSize = 400;

    // Candidate pool: active reels not authored by the viewer, with a "seen" flag.
    const poolRes = await db.query(
      `SELECT r.*,
              (v.reel_id IS NOT NULL) AS seen
       FROM reels r
       LEFT JOIN reel_views v
         ON v.reel_id = r.id AND v.user_type = $1 AND v.user_id = $2
       WHERE r.is_active = true
         AND NOT (r.author_type = $3 AND r.author_id = $2)
       ORDER BY r.created_at DESC
       LIMIT $4`,
      [userType, userId, targetType, poolSize]
    );

    const now = Date.now();
    const scored = poolRes.rows.map((row) => {
      let score = 0;

      // Engagement (log-damped so a few viral reels don't dominate forever)
      score += 6 * Math.log1p(Number(row.like_count) || 0);
      score += 8 * Math.log1p(Number(row.comment_count) || 0);
      score += 2 * Math.log1p(Number(row.view_count) || 0);
      score += 3 * Math.log1p(Number(row.share_count) || 0);

      // Recency - strong fresh boost, decays over ~10 days
      const ageDays = Math.max(0, (now - new Date(row.created_at).getTime()) / 86400000);
      score += Math.max(0, 25 - ageDays * 2.5);

      // Relevance: role + city
      const role = row.job_role || null;
      if (role) {
        if (viewer.role && role === viewer.role) score += 20;
        if (viewer.hiringRoles && viewer.hiringRoles.includes(role)) score += 18;
      }
      if (row.city && viewer.city && String(row.city).toLowerCase() === String(viewer.city).toLowerCase()) {
        score += 15;
      }

      // Skill overlap for seekers browsing peer work
      if (viewer.skills?.length && row.job_role) {
        const roleTokens = String(row.job_role).split('_');
        if (viewer.skills.some((s) => roleTokens.some((t) => String(s).includes(t)))) score += 8;
      }

      // Cross-audience intent: owners discover candidates; seekers discover salons/peers
      if (viewer.userType === 'owner' && row.author_type === 'seeker') score += 12;
      if (viewer.userType === 'seeker' && row.author_type === 'owner') score += 6;
      if (viewer.userType === 'seeker' && row.author_type === 'seeker') score += 4;

      // Freshness of exposure - unseen ranks far above seen (infinite-scroll recycle)
      if (row.seen) score -= 40;
      else score += 18;

      // Light moderation penalty
      score -= 4 * (Number(row.report_count) || 0);

      // Exploration jitter for variety (Instagram-style discovery mix)
      score += Math.random() * 8;

      return { row, score, authorKey: `${row.author_type}:${row.author_id}` };
    });

    scored.sort((a, b) => b.score - a.score);

    // Author diversity: avoid back-to-back posts from the same creator in one page
    const pageRows = [];
    const usedAuthors = new Set();
    const deferred = [];
    for (const item of scored) {
      if (pageRows.length >= limit + offset) break;
      if (usedAuthors.has(item.authorKey) && pageRows.length < offset + limit) {
        deferred.push(item);
        continue;
      }
      pageRows.push(item);
      usedAuthors.add(item.authorKey);
    }
    for (const item of deferred) {
      if (pageRows.length >= limit + offset) break;
      pageRows.push(item);
    }

    const page = pageRows.slice(offset, offset + limit).map((s) => s.row);
    const items = await this._enrichReels(page, viewer);

    return {
      items,
      nextOffset: offset + page.length,
      hasMore: offset + page.length < pageRows.length,
    };
  }

  async getReelById(userType, userId, reelId) {
    const r = await db.query(`SELECT * FROM reels WHERE id = $1 AND is_active = true`, [reelId]);
    if (r.rows.length === 0) throw Object.assign(new Error('Reel not found'), { statusCode: 404 });
    const [enriched] = await this._enrichReels(r.rows, { userType, userId });
    return enriched;
  }

  async getAuthorReels(viewerType, viewerId, authorType, authorId, { limit = 30, offset = 0 } = {}) {
    const r = await db.query(
      `SELECT * FROM reels
       WHERE is_active = true AND author_type = $1 AND author_id = $2
       ORDER BY created_at DESC
       LIMIT $3 OFFSET $4`,
      [this._authorTargetType(authorType), authorId, limit, offset]
    );
    return this._enrichReels(r.rows, { userType: viewerType, userId: viewerId });
  }

  async getSavedReels(userType, userId, { limit = 30, offset = 0 } = {}) {
    const r = await db.query(
      `SELECT r.* FROM reel_saves s
       JOIN reels r ON r.id = s.reel_id
       WHERE s.user_type = $1 AND s.user_id = $2 AND r.is_active = true
       ORDER BY s.created_at DESC
       LIMIT $3 OFFSET $4`,
      [userType, userId, limit, offset]
    );
    return this._enrichReels(r.rows, { userType, userId });
  }

  // ----------------------------------------------------------------------------
  // Social actions
  // ----------------------------------------------------------------------------

  async recordView(userType, userId, reelId) {
    const ins = await db.query(
      `INSERT INTO reel_views (reel_id, user_type, user_id)
       VALUES ($1, $2, $3)
       ON CONFLICT (reel_id, user_type, user_id) DO NOTHING
       RETURNING id`,
      [reelId, userType, userId]
    );
    if (ins.rows.length > 0) {
      await db.query(`UPDATE reels SET view_count = view_count + 1 WHERE id = $1`, [reelId]);
    }
    return { ok: true };
  }

  async likeReel(userType, userId, reelId) {
    const ins = await db.query(
      `INSERT INTO reel_likes (reel_id, user_type, user_id)
       VALUES ($1, $2, $3)
       ON CONFLICT (reel_id, user_type, user_id) DO NOTHING
       RETURNING id`,
      [reelId, userType, userId]
    );
    if (ins.rows.length > 0) {
      const upd = await db.query(
        `UPDATE reels SET like_count = like_count + 1 WHERE id = $1 RETURNING like_count, author_type, author_id`,
        [reelId]
      );
      const reel = upd.rows[0];
      if (reel && !(reel.author_type === userType && reel.author_id === userId)) {
        const actorName = await this._getActorDisplayName(userType, userId);
        this._notifyAuthor(reel, {
          type: 'reel_like',
          title: `${actorName} liked your reel`,
          body: 'Tap to view your reel.',
          data: { deepLink: this._reelDeepLink(reel.author_type, reelId), reelId: String(reelId) },
        });
      }
      return { liked: true, likeCount: reel?.like_count ?? null };
    }
    const cur = await db.query(`SELECT like_count FROM reels WHERE id = $1`, [reelId]);
    return { liked: true, likeCount: cur.rows[0]?.like_count ?? null };
  }

  async unlikeReel(userType, userId, reelId) {
    const del = await db.query(
      `DELETE FROM reel_likes WHERE reel_id = $1 AND user_type = $2 AND user_id = $3 RETURNING id`,
      [reelId, userType, userId]
    );
    if (del.rows.length > 0) {
      const upd = await db.query(
        `UPDATE reels SET like_count = GREATEST(0, like_count - 1) WHERE id = $1 RETURNING like_count`,
        [reelId]
      );
      return { liked: false, likeCount: upd.rows[0]?.like_count ?? null };
    }
    const cur = await db.query(`SELECT like_count FROM reels WHERE id = $1`, [reelId]);
    return { liked: false, likeCount: cur.rows[0]?.like_count ?? null };
  }

  async addComment(userType, userId, reelId, body) {
    const text = (body || '').trim();
    if (!text) throw Object.assign(new Error('Comment cannot be empty'), { statusCode: 400 });
    if (text.length > 1000) throw Object.assign(new Error('Comment too long'), { statusCode: 400 });

    const reelRes = await db.query(`SELECT id, author_type, author_id FROM reels WHERE id = $1 AND is_active = true`, [reelId]);
    if (reelRes.rows.length === 0) throw Object.assign(new Error('Reel not found'), { statusCode: 404 });

    const ins = await db.query(
      `INSERT INTO reel_comments (reel_id, user_type, user_id, body) VALUES ($1, $2, $3, $4) RETURNING *`,
      [reelId, userType, userId, text]
    );
    await db.query(`UPDATE reels SET comment_count = comment_count + 1 WHERE id = $1`, [reelId]);

    const reel = reelRes.rows[0];
    if (!(reel.author_type === userType && reel.author_id === userId)) {
      const actorName = await this._getActorDisplayName(userType, userId);
      this._notifyAuthor(reel, {
        type: 'reel_comment',
        title: `${actorName} commented on your reel`,
        body: text.length > 80 ? `${text.slice(0, 77)}…` : text,
        data: { deepLink: this._reelDeepLink(reel.author_type, reelId), reelId: String(reelId) },
      });
    }

    const [enriched] = await this._enrichComments([ins.rows[0]]);
    return enriched;
  }

  async listComments(reelId, { limit = 50, offset = 0 } = {}) {
    const r = await db.query(
      `SELECT * FROM reel_comments WHERE reel_id = $1 ORDER BY created_at DESC LIMIT $2 OFFSET $3`,
      [reelId, limit, offset]
    );
    return this._enrichComments(r.rows);
  }

  async _enrichComments(rows) {
    if (rows.length === 0) return [];
    const seekerIds = [...new Set(rows.filter((r) => r.user_type === 'seeker').map((r) => r.user_id))];
    const salonIds = [...new Set(rows.filter((r) => r.user_type === 'owner').map((r) => r.user_id))];
    const seekerMap = {};
    const salonMap = {};
    if (seekerIds.length) {
      const sr = await db.query(
        `SELECT id, full_name, profile_photo_url FROM seeker_profiles WHERE id = ANY($1::uuid[])`,
        [seekerIds]
      );
      for (const row of sr.rows) seekerMap[row.id] = row;
    }
    const salonAvatarMap = await this._loadSalonAvatarUrls(salonIds);
    if (salonIds.length) {
      const or = await db.query(`SELECT id, salon_name, owner_name FROM salons WHERE id = ANY($1::uuid[])`, [salonIds]);
      for (const row of or.rows) salonMap[row.id] = row;
    }
    return Promise.all(
      rows.map(async (r) => {
        let name = 'User';
        let avatarUrl = null;
        if (r.user_type === 'seeker') {
          const s = seekerMap[r.user_id] || {};
          name = s.full_name || 'Job seeker';
          avatarUrl = s.profile_photo_url ? await s3Service.presignGetUrl(s.profile_photo_url) : null;
        } else {
          const o = salonMap[r.user_id] || {};
          name = o.salon_name || o.owner_name || 'Salon';
          avatarUrl = salonAvatarMap.get(r.user_id) || null;
        }
        return {
          id: r.id,
          body: r.body,
          createdAt: r.created_at,
          author: { id: r.user_id, type: r.user_type, name, avatarUrl },
        };
      })
    );
  }

  async toggleSave(userType, userId, reelId) {
    const existing = await db.query(
      `SELECT id FROM reel_saves WHERE reel_id = $1 AND user_type = $2 AND user_id = $3`,
      [reelId, userType, userId]
    );
    if (existing.rows.length > 0) {
      await db.query(`DELETE FROM reel_saves WHERE reel_id = $1 AND user_type = $2 AND user_id = $3`, [reelId, userType, userId]);
      return { saved: false };
    }
    await db.query(
      `INSERT INTO reel_saves (reel_id, user_type, user_id) VALUES ($1, $2, $3) ON CONFLICT DO NOTHING`,
      [reelId, userType, userId]
    );
    return { saved: true };
  }

  async incrementShare(reelId) {
    await db.query(`UPDATE reels SET share_count = share_count + 1 WHERE id = $1`, [reelId]);
    return { ok: true };
  }

  async reportReel(userType, userId, reelId, reason, details) {
    const validReasons = ['spam', 'nudity', 'violence', 'hate', 'scam', 'harassment', 'false_info', 'other'];
    const reasonKey = validReasons.includes(reason) ? reason : 'other';
    const ins = await db.query(
      `INSERT INTO reel_reports (reel_id, user_type, user_id, reason, details)
       VALUES ($1, $2, $3, $4, $5)
       ON CONFLICT (reel_id, user_type, user_id) DO NOTHING
       RETURNING id`,
      [reelId, userType, userId, reasonKey, (details || '').slice(0, 1000) || null]
    );
    if (ins.rows.length > 0) {
      const upd = await db.query(
        `UPDATE reels SET report_count = report_count + 1 WHERE id = $1 RETURNING report_count`,
        [reelId]
      );
      const count = upd.rows[0]?.report_count ?? 0;
      // Auto-hide after enough independent reports; admins can review later.
      if (count >= 5) {
        await db.query(`UPDATE reels SET is_active = false WHERE id = $1`, [reelId]);
        logger.warn(`Reel ${reelId} auto-hidden after ${count} reports`);
      }
    }
    return { reported: true };
  }

  // ----------------------------------------------------------------------------
  // Owner → seeker "connect" bridge (chat / hire / interview from a reel/profile)
  // ----------------------------------------------------------------------------

  /**
   * Ensures an application exists linking the owner (one of their active jobs) to
   * the seeker, so the owner can chat / schedule / hire straight from the reel.
   * Returns the applicationId to open the existing owner pipeline UI.
   */
  async connectOwnerToSeeker(ownerId, seekerId, jobId = null) {
    // Validate seeker exists
    const seekerRes = await db.query(`SELECT id FROM seeker_profiles WHERE id = $1`, [seekerId]);
    if (seekerRes.rows.length === 0) throw Object.assign(new Error('Seeker not found'), { statusCode: 404 });

    // Resolve a job owned by this owner
    let job;
    if (jobId) {
      const jr = await db.query(`SELECT id, job_role, custom_role_name FROM jobs WHERE id = $1 AND salon_id = $2`, [jobId, ownerId]);
      if (jr.rows.length === 0) throw Object.assign(new Error('Job not found'), { statusCode: 404 });
      job = jr.rows[0];
    } else {
      const jr = await db.query(
        `SELECT id, job_role, custom_role_name FROM jobs WHERE salon_id = $1 AND status = 'active' ORDER BY created_at DESC LIMIT 1`,
        [ownerId]
      );
      if (jr.rows.length === 0) {
        throw Object.assign(new Error('Post a job first to connect with candidates.'), {
          statusCode: 400,
          code: 'NO_ACTIVE_JOB',
        });
      }
      job = jr.rows[0];
    }

    // Existing application?
    const existing = await db.query(
      `SELECT id, status FROM applications WHERE job_id = $1 AND seeker_id = $2 LIMIT 1`,
      [job.id, seekerId]
    );
    if (existing.rows.length > 0) {
      return { applicationId: existing.rows[0].id, jobId: job.id, created: false, status: existing.rows[0].status };
    }

    // Create an owner-initiated application (owner reached out first)
    const created = await db.query(
      `INSERT INTO applications (job_id, seeker_id, status, owner_initiated)
       VALUES ($1, $2, 'shortlisted', true)
       RETURNING id, status`,
      [job.id, seekerId]
    ).catch(async (err) => {
      if (err && /owner_initiated/.test(err.message)) {
        return db.query(
          `INSERT INTO applications (job_id, seeker_id, status) VALUES ($1, $2, 'shortlisted') RETURNING id, status`,
          [job.id, seekerId]
        );
      }
      throw err;
    });

    // Let the seeker know an employer reached out
    pushService.sendNotification(seekerId, 'seeker', {
      type: 'owner_interested',
      title: 'An employer is interested in you',
      body: 'A salon viewed your profile and wants to connect.',
      data: { deepLink: `app://seeker/applications`, applicationId: String(created.rows[0].id) },
    });

    return { applicationId: created.rows[0].id, jobId: job.id, created: true, status: created.rows[0].status };
  }

  // ----------------------------------------------------------------------------

  _notifyAuthor(reel, payload) {
    try {
      pushService.sendNotification(reel.author_id, reel.author_type === 'owner' ? 'owner' : 'seeker', payload);
    } catch (e) {
      logger.warn(`Reel author notification failed: ${e.message}`);
    }
  }
}

export default new ReelService();
