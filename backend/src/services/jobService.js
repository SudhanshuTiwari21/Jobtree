import db from '../database/connection.js';
import logger from '../utils/logger.js';
import s3Service from './s3Service.js';

const LISTING_ACTIVE_DAYS = 90;

/**
 * Job Service
 * Handles all job-related business logic
 */
class JobService {
  _isVisibleToSeekers(row) {
    if (!row || row.status !== 'active') return false;
    if (!row.expires_at) return true;
    return new Date(row.expires_at) > new Date();
  }

  async _renewListingExpiry(jobId) {
    await db.query(
      `UPDATE jobs SET expires_at = CURRENT_TIMESTAMP + INTERVAL '${LISTING_ACTIVE_DAYS} days'
       WHERE id = $1 AND status = 'active'`,
      [jobId]
    );
  }

  _normalizeShiftType(shiftType) {
    const shiftMap = {
      full_day: 'flexible',
      shift_based: 'flexible',
      part_time_freelance: 'flexible',
      morning: 'morning',
      evening: 'evening',
      night: 'night',
      flexible: 'flexible',
    };
    return shiftMap[shiftType] || 'flexible';
  }

  /**
   * Create a new job posting
   */
  async createJob(salonId, jobData) {
    const {
      jobRole,
      otherCategory,
      customRoleName,
      skills = [],
      location,
      numberOfStaff = 1,
      salaryMin,
      salaryMax,
      workType,
      experience,
      accommodation,
      preferredGender,
      shiftType,
      weeklyOff = [],
      facilities = [],
      description,
    } = jobData;

    const normalizedShift = shiftType ? this._normalizeShiftType(shiftType) : null;

    try {
      const result = await db.query(
        `INSERT INTO jobs (
          salon_id, job_role, other_category, custom_role_name, skills,
          location, number_of_staff, salary_min, salary_max,
          work_type, experience, accommodation, preferred_gender,
          shift_type, weekly_off, facilities, description,
          status, completion_percent, expires_at
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, 'active', 40,
          CURRENT_TIMESTAMP + INTERVAL '${LISTING_ACTIVE_DAYS} days')
        RETURNING *`,
        [
          salonId,
          jobRole,
          otherCategory || null,
          customRoleName || null,
          JSON.stringify(skills),
          location,
          numberOfStaff,
          salaryMin,
          salaryMax,
          workType,
          experience,
          accommodation || null,
          preferredGender || 'any',
          normalizedShift,
          JSON.stringify(weeklyOff),
          JSON.stringify(facilities),
          description || null,
        ]
      );

      // Auto-calculate completion percentage based on filled fields
      const jobData = result.rows[0];
      const completion = this.calculateJobCompletion(jobData);

      // Update with calculated completion if different from default
      if (completion !== 40) {
        await db.query(
          'UPDATE jobs SET completion_percent = $1 WHERE id = $2',
          [completion, jobData.id]
        );
        jobData.completion_percent = completion;
      }

      const job = this._formatJob(jobData);
      logger.info(`Job created: ${job.id} by salon: ${salonId} - Completion: ${completion}%`);
      
      return { success: true, job };
    } catch (error) {
      logger.error('Create job error:', error.message);
      throw error;
    }
  }

  /**
   * Get job by ID
   */
  async getJobById(jobId, salonId = null) {
    try {
      let query = 'SELECT * FROM jobs WHERE id = $1';
      const params = [jobId];

      // If salonId provided, ensure the job belongs to this salon
      if (salonId) {
        query += ' AND salon_id = $2';
        params.push(salonId);
      }

      const result = await db.query(query, params);

      if (result.rows.length === 0) {
        return { success: false, message: 'Job not found' };
      }

      return { success: true, job: this._formatJob(result.rows[0]) };
    } catch (error) {
      logger.error('Get job error:', error.message);
      throw error;
    }
  }

  /**
   * Get all jobs for a salon (with per-job candidate counts)
   */
  async getJobsBySalon(salonId, options = {}) {
    const { status, limit = 20, offset = 0 } = options;

    try {
      // Main query with LEFT JOIN for per-status application counts
      let query = `
        SELECT j.*,
          COALESCE(ac.total_applications, 0) AS total_applications_real,
          COALESCE(ac.shortlisted_count, 0) AS shortlisted_count,
          COALESCE(ac.interview_count, 0) AS interview_count,
          COALESCE(ac.hired_count, 0) AS hired_count
        FROM jobs j
        LEFT JOIN (
          SELECT 
            job_id,
            COUNT(*) AS total_applications,
            COUNT(*) FILTER (WHERE status = 'shortlisted') AS shortlisted_count,
            COUNT(*) FILTER (WHERE status = 'interview') AS interview_count,
            COUNT(*) FILTER (WHERE status = 'hired') AS hired_count
          FROM applications
          GROUP BY job_id
        ) ac ON ac.job_id = j.id
        WHERE j.salon_id = $1
      `;
      const params = [salonId];
      let paramIndex = 2;

      if (status) {
        query += ` AND j.status = $${paramIndex}`;
        params.push(status);
        paramIndex++;
      }

      query += ` ORDER BY j.created_at DESC LIMIT $${paramIndex} OFFSET $${paramIndex + 1}`;
      params.push(limit, offset);

      const result = await db.query(query, params);

      // Get total count
      let countQuery = 'SELECT COUNT(*) FROM jobs WHERE salon_id = $1';
      const countParams = [salonId];
      if (status) {
        countQuery += ' AND status = $2';
        countParams.push(status);
      }
      const countResult = await db.query(countQuery, countParams);

      return {
        success: true,
        jobs: result.rows.map((row) => ({
          ...this._formatJob(row),
          totalApplications: parseInt(row.total_applications_real) || 0,
          shortlistedCount: parseInt(row.shortlisted_count) || 0,
          interviewCount: parseInt(row.interview_count) || 0,
          hiredCount: parseInt(row.hired_count) || 0,
        })),
        total: parseInt(countResult.rows[0].count),
        limit,
        offset,
      };
    } catch (error) {
      logger.error('Get jobs by salon error:', error.message);
      throw error;
    }
  }

  /**
   * Search/browse active jobs (for job seekers)
   */
  async searchJobs(filters = {}) {
    const {
      location,
      jobRole,
      workType,
      experience,
      salaryMin,
      salaryMax,
      limit = 20,
      offset = 0,
    } = filters;

    try {
      let query = `
        SELECT j.*, s.salon_name, s.owner_name, s.city as salon_city, s.phone_number as salon_phone, s.verification_status as salon_verification_status
        FROM jobs j
        LEFT JOIN salons s ON j.salon_id = s.id
        WHERE j.status = 'active'
        AND j.expires_at > NOW()
      `;
      const params = [];
      let paramIndex = 1;

      if (location) {
        query += ` AND LOWER(j.location) LIKE LOWER($${paramIndex})`;
        params.push(`%${location}%`);
        paramIndex++;
      }

      if (jobRole) {
        query += ` AND j.job_role = $${paramIndex}`;
        params.push(jobRole);
        paramIndex++;
      }

      if (workType) {
        query += ` AND j.work_type = $${paramIndex}`;
        params.push(workType);
        paramIndex++;
      }

      if (experience) {
        query += ` AND j.experience = $${paramIndex}`;
        params.push(experience);
        paramIndex++;
      }

      if (salaryMin) {
        query += ` AND j.salary_max >= $${paramIndex}`;
        params.push(salaryMin);
        paramIndex++;
      }

      if (salaryMax) {
        query += ` AND j.salary_min <= $${paramIndex}`;
        params.push(salaryMax);
        paramIndex++;
      }

      query += ` ORDER BY j.is_featured DESC, j.created_at DESC`;
      query += ` LIMIT $${paramIndex} OFFSET $${paramIndex + 1}`;
      params.push(limit, offset);

      const result = await db.query(query, params);

      const salonIds = [...new Set(result.rows.map((r) => r.salon_id).filter(Boolean))];
      /** @type {Map<string, string[]>} */
      const photosBySalon = new Map();
      const maxPhotosPerSalon = 12;

      if (salonIds.length > 0) {
        const mediaRes = await db.query(
          `SELECT salon_id, media_url, is_primary, display_order
           FROM salon_media
           WHERE salon_id = ANY($1::uuid[])
             AND media_type IN ('photo', 'logo')
           ORDER BY salon_id, is_primary DESC, display_order ASC NULLS LAST`,
          [salonIds]
        );

        for (const m of mediaRes.rows) {
          const sid = m.salon_id;
          if (!photosBySalon.has(sid)) photosBySalon.set(sid, []);
          const arr = photosBySalon.get(sid);
          if (arr.length < maxPhotosPerSalon && m.media_url) {
            arr.push(m.media_url);
          }
        }

        for (const [sid, urls] of photosBySalon.entries()) {
          photosBySalon.set(sid, await s3Service.presignGetUrls(urls));
        }
      }

      return {
        success: true,
        jobs: result.rows.map((row) => ({
          ...this._formatJob(row),
          salonName: row.salon_name,
          ownerName: row.owner_name,
          // Never expose salon phone to seekers — calls go through Twilio masking.
          salonVerificationStatus: row.salon_verification_status || 'unverified',
          salonPhotoUrls: photosBySalon.get(row.salon_id) || [],
        })),
        limit,
        offset,
      };
    } catch (error) {
      logger.error('Search jobs error:', error.message);
      throw error;
    }
  }

  /**
   * Personalized job feed for a seeker's home tab.
   *
   * Scores a broad pool of active jobs against the seeker's profile:
   *  - preferred role match
   *  - skill overlap
   *  - location: exact city > preferred/nearby city > shared area token
   *  - salary range fit
   *  - experience fit
   *  - recency, verified salon, featured
   *
   * This expands reach beyond the seeker's exact current city (nearby /
   * preferred cities still surface) while ranking the most relevant first.
   */
  async getRecommendedJobs(seeker = {}, prefs = {}, options = {}) {
    const { limit = 20, offset = 0 } = options;
    const poolLimit = 300;

    try {
      const result = await db.query(
        `SELECT j.*, s.salon_name, s.owner_name, s.city as salon_city,
                s.phone_number as salon_phone, s.verification_status as salon_verification_status
         FROM jobs j
         LEFT JOIN salons s ON j.salon_id = s.id
         WHERE j.status = 'active' AND j.expires_at > NOW()
         ORDER BY j.is_featured DESC, j.created_at DESC
         LIMIT $1`,
        [poolLimit]
      );
      const rows = result.rows;

      // ---- Seeker signals ----
      const seekerCity = (seeker.city || '').trim().toLowerCase();
      const preferredRole = (seeker.preferred_role || '').trim();
      let seekerSkills = [];
      try {
        seekerSkills = typeof seeker.skills === 'string' ? JSON.parse(seeker.skills) : (seeker.skills || []);
      } catch { seekerSkills = []; }
      const seekerSkillSet = new Set((seekerSkills || []).map((s) => String(s).toLowerCase()));
      const expSalary = seeker.expected_salary != null ? parseFloat(seeker.expected_salary) : null;
      const expSalaryMax = seeker.expected_salary_max != null ? parseFloat(seeker.expected_salary_max) : null;
      const experienceYears = seeker.experience_years != null ? Number(seeker.experience_years) : null;

      let preferredCities = [];
      try {
        const raw = prefs.preferred_cities;
        preferredCities = Array.isArray(raw) ? raw : (typeof raw === 'string' ? JSON.parse(raw) : []);
      } catch { preferredCities = []; }
      const preferredCitySet = new Set(
        (preferredCities || []).map((c) => String(c).trim().toLowerCase()).filter(Boolean)
      );

      const now = Date.now();
      const cityTokens = new Set(seekerCity.split(/[^a-z]+/).filter(Boolean));

      const scored = rows.map((row) => {
        let score = 0;
        const jobCity = (row.location || '').trim().toLowerCase();
        const jobRole = (row.job_role || '').trim();

        if (preferredRole && jobRole && preferredRole === jobRole) score += 40;

        let jobSkills = [];
        try {
          jobSkills = typeof row.skills === 'string' ? JSON.parse(row.skills) : (row.skills || []);
        } catch { jobSkills = []; }
        if (seekerSkillSet.size > 0 && jobSkills.length > 0) {
          let overlap = 0;
          for (const sk of jobSkills) {
            if (seekerSkillSet.has(String(sk).toLowerCase())) overlap++;
          }
          score += Math.min(30, overlap * 10);
        }

        // Location: exact > preferred/nearby > shared area token
        let locScore = 0;
        if (jobCity) {
          if (seekerCity && jobCity === seekerCity) locScore = 25;
          else if (preferredCitySet.has(jobCity)) locScore = 16;
          else if (cityTokens.size > 0) {
            const shared = jobCity.split(/[^a-z]+/).filter((t) => t && cityTokens.has(t)).length;
            if (shared > 0) locScore = 8;
          }
        }
        score += locScore;

        // Salary fit
        const jMin = parseFloat(row.salary_min) || 0;
        const jMax = parseFloat(row.salary_max) || 0;
        if (expSalary != null || expSalaryMax != null) {
          const lo = expSalary != null ? expSalary : 0;
          const hi = expSalaryMax != null ? expSalaryMax : Number.MAX_SAFE_INTEGER;
          if (jMax >= lo && jMin <= hi) score += 10;
          else if (jMax >= lo * 0.8) score += 4;
        }

        if (experienceYears != null) {
          const jexp = (row.experience || '').toLowerCase();
          if (jexp.includes('fresher') || experienceYears >= 1) score += 6;
        }

        const created = row.created_at ? new Date(row.created_at).getTime() : now;
        const ageDays = Math.max(0, (now - created) / (1000 * 60 * 60 * 24));
        score += Math.max(0, 10 - Math.min(10, ageDays / 3));

        if (row.salon_verification_status === 'verified') score += 5;
        if (row.is_featured) score += 5;

        return { row, score };
      });

      scored.sort((a, b) => b.score - a.score);

      // Home feed: only jobs that match the seeker's job type (and preferred cities when set).
      // Do not fall back to "all active jobs" — that made home look identical to browse-all.
      let matched = scored;
      if (preferredRole) {
        matched = matched.filter(({ row }) => {
          const jobRole = (row.job_role || '').trim();
          if (jobRole && jobRole === preferredRole) return true;
          // Taxonomy compound skills: categoryId/skill — treat category prefix as role match
          let jobSkills = [];
          try {
            jobSkills = typeof row.skills === 'string' ? JSON.parse(row.skills) : (row.skills || []);
          } catch { jobSkills = []; }
          return (jobSkills || []).some((s) => String(s).startsWith(`${preferredRole}/`));
        });
      }
      if (preferredCitySet.size > 0 || seekerCity) {
        const locFiltered = matched.filter(({ row }) => {
          const jobCity = (row.location || '').trim().toLowerCase();
          if (!jobCity) return false;
          if (seekerCity && jobCity === seekerCity) return true;
          if (preferredCitySet.has(jobCity)) return true;
          return false;
        });
        // Only apply location filter when it still leaves results; otherwise keep role matches.
        if (locFiltered.length > 0) matched = locFiltered;
      }

      const total = matched.length;
      const pageRows = matched.slice(offset, offset + limit).map((x) => x.row);

      // Presign salon photos for the returned page only
      const salonIds = [...new Set(pageRows.map((r) => r.salon_id).filter(Boolean))];
      const photosBySalon = new Map();
      const maxPhotosPerSalon = 12;
      if (salonIds.length > 0) {
        const mediaRes = await db.query(
          `SELECT salon_id, media_url, is_primary, display_order
           FROM salon_media
           WHERE salon_id = ANY($1::uuid[]) AND media_type IN ('photo', 'logo')
           ORDER BY salon_id, is_primary DESC, display_order ASC NULLS LAST`,
          [salonIds]
        );
        for (const m of mediaRes.rows) {
          const sid = m.salon_id;
          if (!photosBySalon.has(sid)) photosBySalon.set(sid, []);
          const arr = photosBySalon.get(sid);
          if (arr.length < maxPhotosPerSalon && m.media_url) arr.push(m.media_url);
        }
        for (const [sid, urls] of photosBySalon.entries()) {
          photosBySalon.set(sid, await s3Service.presignGetUrls(urls));
        }
      }

      return {
        success: true,
        jobs: pageRows.map((row) => ({
          ...this._formatJob(row),
          salonName: row.salon_name,
          ownerName: row.owner_name,
          // Never expose salon phone to seekers — calls go through Twilio masking.
          salonVerificationStatus: row.salon_verification_status || 'unverified',
          salonPhotoUrls: photosBySalon.get(row.salon_id) || [],
        })),
        total,
        limit,
        offset,
      };
    } catch (error) {
      logger.error('Recommended jobs error:', error.message);
      // Fallback to plain search on the seeker's city/role
      return this.searchJobs({
        location: seeker.city || null,
        jobRole: seeker.preferred_role || null,
        limit,
        offset,
      });
    }
  }

  /**
   * Update job (partial update)
   */
  async updateJob(jobId, salonId, updates) {
    // Normalize shift type from UI to allowed DB values
    if (updates.shiftType) {
      updates.shiftType = this._normalizeShiftType(updates.shiftType);
    }

    const allowedFields = [
      'job_role', 'other_category', 'custom_role_name', 'skills',
      'location', 'number_of_staff', 'salary_min', 'salary_max',
      'work_type', 'experience', 'accommodation', 'preferred_gender',
      'status', 'description', 'shift_type', 'weekly_off', 'facilities',
      'completion_percent',
    ];

    // Convert camelCase to snake_case and filter allowed fields
    const fieldMapping = {
      jobRole: 'job_role',
      otherCategory: 'other_category',
      customRoleName: 'custom_role_name',
      numberOfStaff: 'number_of_staff',
      salaryMin: 'salary_min',
      salaryMax: 'salary_max',
      workType: 'work_type',
      preferredGender: 'preferred_gender',
      shiftType: 'shift_type',
      weeklyOff: 'weekly_off',
      completionPercent: 'completion_percent',
    };

    const updateFields = [];
    const values = [];
    let paramIndex = 1;

    for (const [key, value] of Object.entries(updates)) {
      const dbField = fieldMapping[key] || key;
      if (allowedFields.includes(dbField) && value !== undefined) {
        updateFields.push(`${dbField} = $${paramIndex}`);
        // Handle JSON fields
        if (['skills', 'weekly_off', 'facilities'].includes(dbField)) {
          values.push(JSON.stringify(value));
        } else {
          values.push(value);
        }
        paramIndex++;
      }
    }

    if (updateFields.length === 0) {
      return { success: false, message: 'No valid fields to update' };
    }

    try {
      values.push(jobId, salonId);
      const result = await db.query(
        `UPDATE jobs SET ${updateFields.join(', ')}, updated_at = NOW()
         WHERE id = $${paramIndex} AND salon_id = $${paramIndex + 1}
         RETURNING *`,
        values
      );

      if (result.rows.length === 0) {
        return { success: false, message: 'Job not found or access denied' };
      }

      // Auto-calculate and update completion percentage
      const updatedJob = result.rows[0];
      const completion = this.calculateJobCompletion(updatedJob);

      // Update completion if it changed
      if (updatedJob.completion_percent !== completion) {
        await db.query(
          'UPDATE jobs SET completion_percent = $1 WHERE id = $2',
          [completion, jobId]
        );
        updatedJob.completion_percent = completion;
      }

      if (updatedJob.status === 'active') {
        await this._renewListingExpiry(jobId);
        const refreshed = await db.query('SELECT * FROM jobs WHERE id = $1', [jobId]);
        if (refreshed.rows[0]) {
          Object.assign(updatedJob, refreshed.rows[0]);
        }
      }

      logger.info(`Job updated: ${jobId} - Completion: ${completion}%`);
      return { success: true, job: this._formatJob(updatedJob) };
    } catch (error) {
      logger.error('Update job error:', error.message);
      throw error;
    }
  }

  /**
   * Extend listing visibility for seekers (active jobs only).
   */
  async renewJobListing(jobId, salonId) {
    try {
      const result = await db.query(
        `UPDATE jobs SET expires_at = CURRENT_TIMESTAMP + INTERVAL '${LISTING_ACTIVE_DAYS} days', updated_at = NOW()
         WHERE id = $1 AND salon_id = $2 AND status = 'active'
         RETURNING *`,
        [jobId, salonId]
      );
      if (result.rows.length === 0) {
        return { success: false, message: 'Job not found, not active, or access denied' };
      }
      return { success: true, job: this._formatJob(result.rows[0]) };
    } catch (error) {
      logger.error('Renew job listing error:', error.message);
      throw error;
    }
  }

  /**
   * Delete/close a job
   */
  async deleteJob(jobId, salonId) {
    try {
      // Soft delete by changing status to 'closed'
      const result = await db.query(
        `UPDATE jobs SET status = 'closed', updated_at = NOW()
         WHERE id = $1 AND salon_id = $2
         RETURNING id`,
        [jobId, salonId]
      );

      if (result.rows.length === 0) {
        return { success: false, message: 'Job not found or access denied' };
      }

      logger.info(`Job closed: ${jobId}`);
      return { success: true, message: 'Job closed successfully' };
    } catch (error) {
      logger.error('Delete job error:', error.message);
      throw error;
    }
  }

  /**
   * Increment view count
   */
  async incrementViews(jobId) {
    try {
      await db.query(
        'UPDATE jobs SET views_count = views_count + 1 WHERE id = $1',
        [jobId]
      );
      return { success: true };
    } catch (error) {
      logger.error('Increment views error:', error.message);
      return { success: false };
    }
  }

  /**
   * Get job completion percentage
   */
  async getJobCompletion(jobId, salonId) {
    try {
      const result = await db.query(
        'SELECT completion_percent FROM jobs WHERE id = $1 AND salon_id = $2',
        [jobId, salonId]
      );

      if (result.rows.length === 0) {
        return { success: false, message: 'Job not found' };
      }

      return {
        success: true,
        completionPercent: result.rows[0].completion_percent,
      };
    } catch (error) {
      logger.error('Get job completion error:', error.message);
      throw error;
    }
  }

  /**
   * Calculate and update job completion percentage
   */
  /**
   * Calculate job completion percentage based on filled fields
   * @param {object} job - Job data object
   * @returns {number} Completion percentage (0-100)
   */
  calculateJobCompletion(job) {
    let completion = 0;
    const maxCompletion = 100;

    // Step 1 - Basic Job Details (40% total)
    // Job role is always required (10%)
    completion += 10;

    // Location is required (10%)
    if (job.location && job.location.trim().length > 0) {
      completion += 10;
    }

    // Salary range (5%)
    if (job.salary_min && job.salary_max && job.salary_max > job.salary_min) {
      completion += 5;
    }

    // Number of staff (2%)
    if (job.number_of_staff && job.number_of_staff > 0) {
      completion += 2;
    }

    // Skills (5%)
    if (job.skills) {
      try {
        const skills = typeof job.skills === 'string' ? JSON.parse(job.skills) : job.skills;
        if (Array.isArray(skills) && skills.length > 0) {
          completion += 5;
        }
      } catch (e) {
        // Invalid JSON, skip
      }
    }

    // Custom role name (if "other" selected) (3%)
    if (job.job_role === 'other' && job.custom_role_name && job.custom_role_name.trim().length > 0) {
      completion += 3;
    }

    // Accommodation (Step 2 optional) (2%)
    if (job.accommodation) {
      completion += 2;
    }

    // Preferred gender (Step 2 optional) (3%)
    if (job.preferred_gender && job.preferred_gender !== 'any') {
      completion += 3;
    }

    // Step 2 - Work Details (10% total)
    // Work type is required (5%)
    if (job.work_type) {
      completion += 5;
    }

    // Experience is required (5%)
    if (job.experience) {
      completion += 5;
    }

    // Step 3 - Profile Enrichment (50% total)
    // Description (15%)
    if (job.description && job.description.trim().length > 20) {
      completion += 15;
    }

    // Shift type (10%)
    if (job.shift_type) {
      completion += 10;
    }

    // Weekly off (10%)
    if (job.weekly_off) {
      try {
        const weeklyOff = typeof job.weekly_off === 'string' ? JSON.parse(job.weekly_off) : job.weekly_off;
        if (Array.isArray(weeklyOff) && weeklyOff.length > 0) {
          completion += 10;
        }
      } catch (e) {
        // Invalid JSON, skip
      }
    }

    // Facilities (15%)
    if (job.facilities) {
      try {
        const facilities = typeof job.facilities === 'string' ? JSON.parse(job.facilities) : job.facilities;
        if (Array.isArray(facilities) && facilities.length > 0) {
          completion += 15;
        }
      } catch (e) {
        // Invalid JSON, skip
      }
    }

    // Cap at 100%
    return Math.min(Math.round(completion), maxCompletion);
  }

  /**
   * Update job completion percentage based on filled fields
   * @param {string} jobId - Job UUID
   * @param {string} salonId - Salon UUID
   * @returns {Promise<object>} Update result
   */
  async updateJobCompletion(jobId, salonId) {
    try {
      const jobResult = await db.query(
        'SELECT * FROM jobs WHERE id = $1 AND salon_id = $2',
        [jobId, salonId]
      );

      if (jobResult.rows.length === 0) {
        return { success: false, message: 'Job not found' };
      }

      const job = jobResult.rows[0];
      const completion = this.calculateJobCompletion(job);

      await db.query(
        'UPDATE jobs SET completion_percent = $1 WHERE id = $2',
        [completion, jobId]
      );

      logger.info(`Job completion updated: ${jobId} - ${completion}%`);

      return { success: true, completionPercent: completion };
    } catch (error) {
      logger.error('Update job completion error:', error.message);
      throw error;
    }
  }

  /**
   * Format job from database row to API response
   */
  _formatJob(row) {
    if (!row) return null;

    return {
      id: row.id,
      salonId: row.salon_id,
      jobRole: row.job_role,
      otherCategory: row.other_category,
      customRoleName: row.custom_role_name,
      skills: typeof row.skills === 'string' ? JSON.parse(row.skills) : row.skills || [],
      location: row.location,
      numberOfStaff: row.number_of_staff,
      salaryMin: parseFloat(row.salary_min),
      salaryMax: parseFloat(row.salary_max),
      workType: row.work_type,
      experience: row.experience,
      accommodation: row.accommodation,
      preferredGender: row.preferred_gender,
      status: row.status,
      isFeatured: row.is_featured,
      viewsCount: row.views_count,
      applicationsCount: row.applications_count,
      description: row.description,
      shiftType: row.shift_type,
      weeklyOff: typeof row.weekly_off === 'string' ? JSON.parse(row.weekly_off) : row.weekly_off || [],
      facilities: typeof row.facilities === 'string' ? JSON.parse(row.facilities) : row.facilities || [],
      completionPercent: row.completion_percent,
      vacancyCount: row.vacancy_count || row.number_of_staff || 1,
      expiresAt: row.expires_at,
      visibleToSeekers: this._isVisibleToSeekers(row),
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    };
  }
}

export default new JobService();







