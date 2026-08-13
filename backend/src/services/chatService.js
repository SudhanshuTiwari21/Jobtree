import db from '../database/connection.js';
import logger from '../utils/logger.js';
import { notifyCandidateReplied } from '../utils/notificationTriggers.js';

const MAX_BODY = 2000;

class ChatService {
  async getApplicationRow(applicationId) {
    const r = await db.query(
      `SELECT a.id, a.job_id, a.seeker_id, a.status, j.salon_id
       FROM applications a
       INNER JOIN jobs j ON j.id = a.job_id
       WHERE a.id = $1`,
      [applicationId]
    );
    return r.rows[0] || null;
  }

  /**
   * @param {'owner'|'seeker'} userType
   * @param {string} userId — salon id (owner) or seeker id
   * @returns {{ role: 'owner'|'seeker', row: object }}
   */
  async assertParticipant(applicationId, userType, userId) {
    const row = await this.getApplicationRow(applicationId);
    if (!row) {
      const err = new Error('Application not found');
      err.statusCode = 404;
      throw err;
    }
    if (userType === 'owner' && row.salon_id === userId) {
      return { role: 'owner', row };
    }
    if (userType === 'seeker' && row.seeker_id === userId) {
      return { role: 'seeker', row };
    }
    const err = new Error('Not allowed to access this chat');
    err.statusCode = 403;
    throw err;
  }

  async listMessages(applicationId, { limit = 50, before = null } = {}) {
    const lim = Math.min(Math.max(parseInt(limit, 10) || 50, 1), 100);
    const params = [applicationId, lim];
    let beforeClause = '';
    if (before) {
      beforeClause = 'AND created_at < $3';
      params.push(before);
    }
    const r = await db.query(
      `SELECT id, application_id, sender_role, body, created_at
       FROM chat_messages
       WHERE application_id = $1 ${beforeClause}
       ORDER BY created_at DESC
       LIMIT $2`,
      params
    );
    return r.rows.map((m) => ({
      id: m.id,
      applicationId: m.application_id,
      senderRole: m.sender_role,
      body: m.body,
      createdAt: m.created_at,
    })).reverse();
  }

  async insertMessage(applicationId, senderRole, body) {
    const text = String(body || '').trim();
    if (!text) {
      const err = new Error('Message body required');
      err.statusCode = 400;
      throw err;
    }
    const safe = text.slice(0, MAX_BODY);
    const r = await db.query(
      `INSERT INTO chat_messages (application_id, sender_role, body)
       VALUES ($1, $2, $3)
       RETURNING id, application_id, sender_role, body, created_at`,
      [applicationId, senderRole, safe]
    );
    const m = r.rows[0];
    logger.info(`Chat message ${m.id} on application ${applicationId} (${senderRole})`);

    if (senderRole === 'seeker') {
      // Fire-and-forget: don't let a notification failure block message delivery.
      this._notifyOwnerOfReply(applicationId).catch((e) =>
        logger.error('Chat: failed to notify owner of reply:', e.message)
      );
    }

    return {
      id: m.id,
      applicationId: m.application_id,
      senderRole: m.sender_role,
      body: m.body,
      createdAt: m.created_at,
    };
  }

  async _notifyOwnerOfReply(applicationId) {
    const r = await db.query(
      `SELECT j.salon_id, j.id AS job_id, sp.full_name AS seeker_name
       FROM applications a
       INNER JOIN jobs j ON j.id = a.job_id
       LEFT JOIN seeker_profiles sp ON sp.id = a.seeker_id
       WHERE a.id = $1`,
      [applicationId]
    );
    const row = r.rows[0];
    if (!row) return;
    await notifyCandidateReplied(row.salon_id, applicationId, row.seeker_name || 'Candidate', row.job_id);
  }

  /**
   * Owner thread list — prefer conversations with messages; still include
   * shortlisted+ applications so Call/Chat unlocks appear as chat threads.
   */
  async listThreadsForSalon(salonId) {
    try {
      const r = await db.query(
        `SELECT
           a.id AS "applicationId",
           a.status,
           j.id AS "jobId",
           j.job_role AS "jobRole",
           j.custom_role_name AS "customRoleName",
           j.location,
           COALESCE(sp.full_name, 'Candidate') AS "seekerName",
           lm.body AS "lastBody",
           lm.created_at AS "lastMessageAt"
         FROM applications a
         INNER JOIN jobs j ON j.id = a.job_id
         LEFT JOIN seeker_profiles sp ON sp.id = a.seeker_id
         LEFT JOIN LATERAL (
           SELECT m.body, m.created_at
           FROM chat_messages m
           WHERE m.application_id = a.id
           ORDER BY m.created_at DESC
           LIMIT 1
         ) lm ON true
         WHERE j.salon_id = $1
           AND (
             lm.created_at IS NOT NULL
             OR a.status IN ('shortlisted', 'interview', 'hired')
           )
         ORDER BY COALESCE(lm.created_at, a.updated_at, a.created_at) DESC
         LIMIT 200`,
        [salonId]
      );
      return r.rows;
    } catch (err) {
      logger.error('listThreadsForSalon failed:', err.message);
      // Fallback without LATERAL (older Postgres) — still return something usable.
      const r = await db.query(
        `SELECT
           a.id AS "applicationId",
           a.status,
           j.id AS "jobId",
           j.job_role AS "jobRole",
           j.custom_role_name AS "customRoleName",
           j.location,
           COALESCE(sp.full_name, 'Candidate') AS "seekerName",
           NULL AS "lastBody",
           (SELECT MAX(m.created_at) FROM chat_messages m WHERE m.application_id = a.id) AS "lastMessageAt"
         FROM applications a
         INNER JOIN jobs j ON j.id = a.job_id
         LEFT JOIN seeker_profiles sp ON sp.id = a.seeker_id
         WHERE j.salon_id = $1
           AND a.status IN ('shortlisted', 'interview', 'hired', 'applied')
         ORDER BY COALESCE(
           (SELECT MAX(m.created_at) FROM chat_messages m WHERE m.application_id = a.id),
           a.created_at
         ) DESC
         LIMIT 200`,
        [salonId]
      );
      return r.rows;
    }
  }

  async listThreadsForSeeker(seekerId) {
    try {
      const r = await db.query(
        `SELECT
           a.id AS "applicationId",
           a.status,
           j.id AS "jobId",
           j.job_role AS "jobRole",
           j.custom_role_name AS "customRoleName",
           j.location,
           COALESCE(s.salon_name, 'Salon') AS "salonName",
           lm.body AS "lastBody",
           lm.created_at AS "lastMessageAt"
         FROM applications a
         INNER JOIN jobs j ON j.id = a.job_id
         LEFT JOIN salons s ON s.id = j.salon_id
         LEFT JOIN LATERAL (
           SELECT m.body, m.created_at
           FROM chat_messages m
           WHERE m.application_id = a.id
           ORDER BY m.created_at DESC
           LIMIT 1
         ) lm ON true
         WHERE a.seeker_id = $1
           AND (
             lm.created_at IS NOT NULL
             OR a.status IN ('shortlisted', 'interview', 'hired')
           )
         ORDER BY COALESCE(lm.created_at, a.updated_at, a.created_at) DESC
         LIMIT 200`,
        [seekerId]
      );
      return r.rows;
    } catch (err) {
      logger.error('listThreadsForSeeker failed:', err.message);
      const r = await db.query(
        `SELECT
           a.id AS "applicationId",
           a.status,
           j.id AS "jobId",
           j.job_role AS "jobRole",
           j.custom_role_name AS "customRoleName",
           j.location,
           COALESCE(s.salon_name, 'Salon') AS "salonName",
           NULL AS "lastBody",
           (SELECT MAX(m.created_at) FROM chat_messages m WHERE m.application_id = a.id) AS "lastMessageAt"
         FROM applications a
         INNER JOIN jobs j ON j.id = a.job_id
         LEFT JOIN salons s ON s.id = j.salon_id
         WHERE a.seeker_id = $1
           AND a.status IN ('shortlisted', 'interview', 'hired', 'applied')
         ORDER BY COALESCE(
           (SELECT MAX(m.created_at) FROM chat_messages m WHERE m.application_id = a.id),
           a.created_at
         ) DESC
         LIMIT 200`,
        [seekerId]
      );
      return r.rows;
    }
  }
}

export default new ChatService();
