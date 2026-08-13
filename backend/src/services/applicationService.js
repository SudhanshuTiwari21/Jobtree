import db from '../database/connection.js';
import logger from '../utils/logger.js';
import pushService from './pushService.js';
import s3Service from './s3Service.js';

class ApplicationService {
  /**
   * Apply to a job
   * - Prevents duplicate applications
   * - Increments applications_count on the job
   */
  async apply(seekerId, jobId) {
    // Check if job exists and is active
    const jobResult = await db.query(
      "SELECT * FROM jobs WHERE id = $1 AND status = 'active'",
      [jobId]
    );
    if (jobResult.rows.length === 0) {
      throw Object.assign(new Error('Job not found or no longer active'), { statusCode: 404 });
    }

    // Check seeker profile minimum completeness (must have name + city at least)
    const seekerResult = await db.query(
      'SELECT full_name, city, profile_completion_percent FROM seeker_profiles WHERE id = $1',
      [seekerId]
    );
    if (seekerResult.rows.length === 0) {
      throw Object.assign(new Error('Seeker profile not found'), { statusCode: 404 });
    }
    const seeker = seekerResult.rows[0];
    if (!seeker.full_name || !seeker.city) {
      throw Object.assign(
        new Error('Please complete your profile (name and city required) before applying'),
        { statusCode: 400, code: 'PROFILE_INCOMPLETE' }
      );
    }

    // Check for duplicate
    const existingResult = await db.query(
      'SELECT id FROM applications WHERE job_id = $1 AND seeker_id = $2',
      [jobId, seekerId]
    );
    if (existingResult.rows.length > 0) {
      throw Object.assign(new Error('You have already applied to this job'), { statusCode: 409 });
    }

    // Insert application
    const result = await db.query(
      `INSERT INTO applications (job_id, seeker_id, status)
       VALUES ($1, $2, 'applied')
       RETURNING *`,
      [jobId, seekerId]
    );

    // Increment applications_count on the job
    await db.query(
      'UPDATE jobs SET applications_count = applications_count + 1 WHERE id = $1',
      [jobId]
    );

    logger.info(`Seeker ${seekerId} applied to job ${jobId}`);

    const job = jobResult.rows[0];
    const applicationId = result.rows[0].id;
    pushService.sendNotification(job.salon_id, 'owner', {
      type: 'new_application',
      title: 'New application',
      body: 'A candidate applied to your job.',
      data: {
        deepLink: `app://owner/job/${jobId}?applicationId=${encodeURIComponent(String(applicationId))}`,
        jobId,
        applicationId: String(applicationId),
        seekerId: seekerId ? String(seekerId) : '',
      },
    });

    return this._formatApplication(result.rows[0]);
  }

  /**
   * Get applications by seeker (with job details)
   */
  async getBySeeker(seekerId, { limit = 20, offset = 0 } = {}) {
    const result = await db.query(
      `SELECT a.*, j.id as job_id_full, j.job_role, j.custom_role_name, j.location, j.salary_min, j.salary_max,
              j.work_type, j.experience, j.status as job_status, j.description, j.skills,
              j.accommodation, j.preferred_gender, j.shift_type, j.weekly_off,
              j.number_of_staff, j.facilities,
              s.id as salon_id, s.salon_name, s.phone_number AS salon_phone,
              s.verification_status as salon_verification_status
       FROM applications a
       JOIN jobs j ON a.job_id = j.id
       LEFT JOIN salons s ON j.salon_id = s.id
       WHERE a.seeker_id = $1
       ORDER BY a.created_at DESC
       LIMIT $2 OFFSET $3`,
      [seekerId, limit, offset]
    );

    const countResult = await db.query(
      'SELECT COUNT(*) FROM applications WHERE seeker_id = $1',
      [seekerId]
    );

    // Attach salon media (photos) similar to jobService's seeker-facing job listings.
    const salonIds = [...new Set(result.rows.map((r) => r.salon_id).filter(Boolean))];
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
        if (arr.length < maxPhotosPerSalon && m.media_url) arr.push(m.media_url);
      }
      for (const [sid, urls] of photosBySalon.entries()) {
        photosBySalon.set(sid, await s3Service.presignGetUrls(urls));
      }
    }

    return {
      applications: result.rows.map((row) => ({
        id: row.id,
        jobId: row.job_id,
        seekerId: row.seeker_id,
        status: row.status,
        createdAt: row.created_at,
        interviewStatus: row.interview_status || 'not_scheduled',
        interviewScheduledAt: row.interview_scheduled_at,
        interviewMode: row.interview_mode,
        interviewNotes: row.interview_notes,
        job: {
          id: row.job_id_full,
          jobRole: row.job_role,
          customRoleName: row.custom_role_name,
          location: row.location,
          salaryMin: parseFloat(row.salary_min),
          salaryMax: parseFloat(row.salary_max),
          workType: row.work_type,
          experience: row.experience,
          jobStatus: row.job_status,
          description: row.description,
          skills: typeof row.skills === 'string' ? JSON.parse(row.skills) : row.skills || [],
          accommodation: row.accommodation,
          preferredGender: row.preferred_gender,
          shiftType: row.shift_type,
          weeklyOff: typeof row.weekly_off === 'string' ? JSON.parse(row.weekly_off) : row.weekly_off || [],
          numberOfStaff: row.number_of_staff,
          facilities: typeof row.facilities === 'string' ? JSON.parse(row.facilities) : row.facilities || [],
          salonName: row.salon_name,
          salonVerificationStatus: row.salon_verification_status || 'unverified',
          salonPhotoUrls: photosBySalon.get(row.salon_id) || [],
          // Never expose salon phone to seekers — calls go through Twilio masking.
        },
      })),
      total: parseInt(countResult.rows[0].count),
    };
  }

  /**
   * Get applications by job (for salon owner)
   */
  async getByJob(jobId, { limit = 50, offset = 0 } = {}) {
    const result = await db.query(
      `SELECT a.*, sp.full_name, sp.phone_number, sp.gender, sp.city,
              sp.preferred_role, sp.experience, sp.profile_photo_url
       FROM applications a
       JOIN seeker_profiles sp ON a.seeker_id = sp.id
       WHERE a.job_id = $1
       ORDER BY a.created_at DESC
       LIMIT $2 OFFSET $3`,
      [jobId, limit, offset]
    );

    return {
      applications: result.rows.map((row) => ({
        id: row.id,
        jobId: row.job_id,
        seekerId: row.seeker_id,
        status: row.status,
        createdAt: row.created_at,
        seeker: {
          fullName: row.full_name,
          phoneNumber: row.phone_number,
          gender: row.gender,
          city: row.city,
          preferredRole: row.preferred_role,
          experience: row.experience,
          profilePhotoUrl: row.profile_photo_url,
        },
      })),
    };
  }

  /**
   * Check if seeker has applied to a specific job
   */
  async hasApplied(seekerId, jobId) {
    const result = await db.query(
      'SELECT id FROM applications WHERE job_id = $1 AND seeker_id = $2',
      [jobId, seekerId]
    );
    return result.rows.length > 0;
  }

  /**
   * Get applied job IDs for a seeker (for badge display in feed)
   */
  async getAppliedJobIds(seekerId) {
    const result = await db.query(
      'SELECT job_id FROM applications WHERE seeker_id = $1',
      [seekerId]
    );
    return result.rows.map((r) => r.job_id);
  }

  /**
   * Map of jobId → { applicationId, status } for seeker feed gating (Call/Chat after shortlist).
   */
  async getApplicationStatusByJob(seekerId) {
    const result = await db.query(
      `SELECT id, job_id, status
       FROM applications
       WHERE seeker_id = $1
       ORDER BY updated_at DESC NULLS LAST, created_at DESC`,
      [seekerId]
    );
    const map = {};
    for (const row of result.rows) {
      const jid = row.job_id;
      if (!map[jid]) {
        map[jid] = { applicationId: row.id, status: row.status };
      }
    }
    return map;
  }

  /**
   * Format a single application row
   */
  _formatApplication(row) {
    return {
      id: row.id,
      jobId: row.job_id,
      seekerId: row.seeker_id,
      status: row.status,
      createdAt: row.created_at,
    };
  }
}

export default new ApplicationService();
