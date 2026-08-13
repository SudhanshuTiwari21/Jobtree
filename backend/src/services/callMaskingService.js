import db from '../database/connection.js';
import config from '../config/index.js';
import logger from '../utils/logger.js';

/**
 * Call Masking Service — dialer + Twilio proxy
 *
 * Flow (replaces double-ring click-to-call):
 * 1. User taps Call in the app
 * 2. Backend creates a pending call_session and returns the Twilio proxy number
 * 3. App opens the native dialer with tel:+TwilioNumber
 * 4. User places a normal outbound call to Twilio
 * 5. Twilio inbound webhook matches caller (From) → Dial other party
 * 6. Both sides only see the Twilio number (real numbers stay hidden)
 */
class CallMaskingService {
  constructor() {
    this.twilioClient = null;
    this._initTwilio();
  }

  _initTwilio() {
    const { accountSid, authToken } = config.twilio;
    if (accountSid && authToken) {
      try {
        import('twilio').then((twilioModule) => {
          const Twilio = twilioModule.default;
          this.twilioClient = new Twilio(accountSid, authToken);
          logger.info('Twilio client initialized for call masking');
        }).catch(() => {
          logger.warn('Twilio package not installed. Call masking will run in dry-run mode.');
        });
      } catch (err) {
        logger.warn('Twilio initialization failed:', err.message);
      }
    } else {
      logger.warn('Twilio credentials not configured. Call masking runs in dry-run mode.');
    }
  }

  static CALLABLE_STATUSES = ['shortlisted', 'interview'];
  static SESSION_TTL_MINUTES = 10;

  get proxyNumber() {
    return config.twilio.phoneNumber || null;
  }

  async validateCallRequest(applicationId, salonId) {
    const result = await db.query(
      `SELECT 
        a.id AS application_id,
        a.status,
        a.job_id,
        a.seeker_id,
        j.salon_id,
        j.job_role,
        j.custom_role_name,
        s.phone_number AS owner_phone,
        s.country_code AS owner_country_code,
        sp.phone_number AS seeker_phone,
        sp.country_code AS seeker_country_code,
        sp.full_name AS seeker_name
      FROM applications a
      JOIN jobs j ON a.job_id = j.id
      JOIN salons s ON j.salon_id = s.id
      JOIN seeker_profiles sp ON a.seeker_id = sp.id
      WHERE a.id = $1`,
      [applicationId]
    );

    if (result.rows.length === 0) {
      throw Object.assign(new Error('Application not found'), { statusCode: 404 });
    }

    const data = result.rows[0];

    if (data.salon_id !== salonId) {
      throw Object.assign(new Error('Access denied'), { statusCode: 403 });
    }

    if (!CallMaskingService.CALLABLE_STATUSES.includes(data.status)) {
      throw Object.assign(
        new Error(`Cannot call candidates with status '${data.status}'. Only shortlisted or interview candidates can be called.`),
        { statusCode: 400, code: 'INVALID_CALL_STATUS' }
      );
    }

    return {
      applicationId: data.application_id,
      jobId: data.job_id,
      seekerId: data.seeker_id,
      ownerId: data.salon_id,
      status: data.status,
      jobRole: data.custom_role_name || data.job_role,
      ownerPhone: this._formatPhone(data.owner_phone, data.owner_country_code),
      seekerPhone: this._formatPhone(data.seeker_phone, data.seeker_country_code),
      seekerName: data.seeker_name,
    };
  }

  async validateSeekerCallRequest(applicationId, seekerId) {
    const result = await db.query(
      `SELECT
        a.id AS application_id,
        a.status,
        a.job_id,
        a.seeker_id,
        j.salon_id,
        j.job_role,
        j.custom_role_name,
        s.salon_name,
        s.phone_number AS owner_phone,
        s.country_code AS owner_country_code,
        sp.phone_number AS seeker_phone,
        sp.country_code AS seeker_country_code,
        sp.full_name AS seeker_name
      FROM applications a
      JOIN jobs j ON a.job_id = j.id
      JOIN salons s ON j.salon_id = s.id
      JOIN seeker_profiles sp ON a.seeker_id = sp.id
      WHERE a.id = $1`,
      [applicationId]
    );

    if (result.rows.length === 0) {
      throw Object.assign(new Error('Application not found'), { statusCode: 404 });
    }

    const data = result.rows[0];

    if (data.seeker_id !== seekerId) {
      throw Object.assign(new Error('Access denied'), { statusCode: 403 });
    }

    if (!['shortlisted', 'interview', 'hired'].includes(data.status)) {
      throw Object.assign(
        new Error('Call unlocks after the salon shortlists you.'),
        { statusCode: 400, code: 'INVALID_CALL_STATUS' }
      );
    }

    return {
      applicationId: data.application_id,
      jobId: data.job_id,
      seekerId: data.seeker_id,
      ownerId: data.salon_id,
      status: data.status,
      salonName: data.salon_name,
      ownerPhone: this._formatPhone(data.owner_phone, data.owner_country_code),
      seekerPhone: this._formatPhone(data.seeker_phone, data.seeker_country_code),
      seekerName: data.seeker_name,
    };
  }

  async checkRateLimit(ownerId, seekerId) {
    const maxCalls = config.twilio.maxCallsPerCandidatePerDay;

    const result = await db.query(
      `SELECT COUNT(*) FROM call_sessions 
       WHERE owner_id = $1 AND seeker_id = $2 
       AND created_at >= CURRENT_DATE
       AND call_status NOT IN ('failed')`,
      [ownerId, seekerId]
    );

    const callsToday = parseInt(result.rows[0].count, 10);
    const remaining = Math.max(0, maxCalls - callsToday);

    return {
      allowed: callsToday < maxCalls,
      remaining,
      limit: maxCalls,
      callsToday,
    };
  }

  /**
   * Create a pending dialer session (no Twilio outbound API call).
   * App should open tel:proxyNumber so the user dials the proxy themselves.
   */
  async _createDialerSession({ jobId, applicationId, ownerId, seekerId, initiatedBy }) {
    // Expire other pending dialer sessions for this pair
    await db.query(
      `UPDATE call_sessions
       SET call_status = 'failed',
           failure_reason = 'superseded_by_new_dial',
           ended_at = CURRENT_TIMESTAMP
       WHERE owner_id = $1 AND seeker_id = $2
         AND call_status = 'initiated'
         AND ended_at IS NULL`,
      [ownerId, seekerId]
    );

    try {
      const sessionResult = await db.query(
        `INSERT INTO call_sessions (job_id, application_id, owner_id, seeker_id, call_status, provider, initiated_by)
         VALUES ($1, $2, $3, $4, 'initiated', 'twilio', $5)
         RETURNING *`,
        [jobId, applicationId, ownerId, seekerId, initiatedBy]
      );
      return sessionResult.rows[0];
    } catch (err) {
      if (err && /initiated_by/.test(err.message)) {
        const sessionResult = await db.query(
          `INSERT INTO call_sessions (job_id, application_id, owner_id, seeker_id, call_status, provider)
           VALUES ($1, $2, $3, $4, 'initiated', 'twilio')
           RETURNING *`,
          [jobId, applicationId, ownerId, seekerId]
        );
        return sessionResult.rows[0];
      }
      throw err;
    }
  }

  _dialerResponse({ session, rateLimit, extra = {} }) {
    const proxy = this.proxyNumber;
    return {
      sessionId: session.id,
      callStatus: 'awaiting_dial',
      mode: 'dialer_proxy',
      proxyNumber: proxy,
      remainingCallsToday: Math.max(0, rateLimit.remaining - 1),
      isDryRun: !proxy,
      ...extra,
    };
  }

  /**
   * Owner taps Call → open dialer to Twilio proxy → bridge to seeker on inbound.
   */
  async initiateCall(applicationId, salonId) {
    const callData = await this.validateCallRequest(applicationId, salonId);

    const rateLimit = await this.checkRateLimit(callData.ownerId, callData.seekerId);
    if (!rateLimit.allowed) {
      throw Object.assign(
        new Error(`Daily call limit reached (${rateLimit.limit} calls/candidate/day). Try again tomorrow.`),
        { statusCode: 429, code: 'CALL_RATE_LIMIT' }
      );
    }

    if (!this.proxyNumber) {
      throw Object.assign(
        new Error('Call proxy number is not configured.'),
        { statusCode: 503, code: 'PROXY_NOT_CONFIGURED' }
      );
    }

    const session = await this._createDialerSession({
      jobId: callData.jobId,
      applicationId,
      ownerId: callData.ownerId,
      seekerId: callData.seekerId,
      initiatedBy: 'owner',
    });

    logger.info(
      `Dialer call ready: session=${session.id}, owner dials ${this.proxyNumber} → seeker ${callData.seekerPhone}`,
    );

    return this._dialerResponse({
      session,
      rateLimit,
      extra: { seekerName: callData.seekerName },
    });
  }

  /**
   * Seeker taps Call → open dialer to Twilio proxy → bridge to owner on inbound.
   */
  async initiateSeekerCall(applicationId, seekerId) {
    const callData = await this.validateSeekerCallRequest(applicationId, seekerId);

    const rateLimit = await this.checkRateLimit(callData.ownerId, callData.seekerId);
    if (!rateLimit.allowed) {
      throw Object.assign(
        new Error(`Daily call limit reached (${rateLimit.limit} calls/day). Try again tomorrow.`),
        { statusCode: 429, code: 'CALL_RATE_LIMIT' }
      );
    }

    if (!this.proxyNumber) {
      throw Object.assign(
        new Error('Call proxy number is not configured.'),
        { statusCode: 503, code: 'PROXY_NOT_CONFIGURED' }
      );
    }

    const session = await this._createDialerSession({
      jobId: callData.jobId,
      applicationId,
      ownerId: callData.ownerId,
      seekerId: callData.seekerId,
      initiatedBy: 'seeker',
    });

    logger.info(
      `Dialer call ready: session=${session.id}, seeker dials ${this.proxyNumber} → owner ${callData.ownerPhone}`,
    );

    return this._dialerResponse({
      session,
      rateLimit,
      extra: { salonName: callData.salonName },
    });
  }

  /**
   * Twilio Voice webhook when someone dials the proxy number.
   * Matches caller → pending session → Dial the other party with masked caller ID.
   */
  async handleInboundProxyWebhook({ from, callSid }) {
    const callerDigits = this._phoneDigits(from);
    if (!callerDigits) {
      logger.warn('Inbound proxy call with empty From');
      return this._twimlHangup('We could not identify your number. Please try again from the Jobtree app.');
    }

    const ttl = CallMaskingService.SESSION_TTL_MINUTES;

    const result = await db.query(
      `SELECT
         cs.*,
         s.phone_number AS owner_phone,
         s.country_code AS owner_country_code,
         sp.phone_number AS seeker_phone,
         sp.country_code AS seeker_country_code
       FROM call_sessions cs
       JOIN salons s ON cs.owner_id = s.id
       JOIN seeker_profiles sp ON cs.seeker_id = sp.id
       WHERE cs.call_status = 'initiated'
         AND cs.ended_at IS NULL
         AND cs.created_at >= NOW() - ($1 * INTERVAL '1 minute')
         AND (
           RIGHT(REGEXP_REPLACE(COALESCE(s.country_code, '') || COALESCE(s.phone_number, ''), '[^0-9]', '', 'g'), 10)
             = RIGHT($2, 10)
           OR RIGHT(REGEXP_REPLACE(COALESCE(sp.country_code, '') || COALESCE(sp.phone_number, ''), '[^0-9]', '', 'g'), 10)
             = RIGHT($2, 10)
         )
       ORDER BY cs.created_at DESC
       LIMIT 1`,
      [ttl, callerDigits]
    );

    if (result.rows.length === 0) {
      logger.warn(`Inbound proxy: no pending session for caller …${callerDigits.slice(-4)}`);
      return this._twimlHangup(
        'No active Jobtree call found. Please tap Call in the app again, then dial this number.',
      );
    }

    const session = result.rows[0];
    const ownerPhone = this._formatPhone(session.owner_phone, session.owner_country_code);
    const seekerPhone = this._formatPhone(session.seeker_phone, session.seeker_country_code);
    const ownerDigits = this._phoneDigits(ownerPhone);
    const seekerDigits = this._phoneDigits(seekerPhone);

    let destination;
    let initiatedBy = session.initiated_by || null;

    if (ownerDigits && ownerDigits.slice(-10) === callerDigits.slice(-10)) {
      destination = seekerPhone;
      initiatedBy = initiatedBy || 'owner';
    } else if (seekerDigits && seekerDigits.slice(-10) === callerDigits.slice(-10)) {
      destination = ownerPhone;
      initiatedBy = initiatedBy || 'seeker';
    } else {
      return this._twimlHangup('Caller could not be matched. Please try again from the Jobtree app.');
    }

    if (!destination) {
      return this._twimlHangup('Destination number unavailable.');
    }

    await db.query(
      `UPDATE call_sessions
       SET call_status = 'ringing',
           provider_call_sid = COALESCE($1, provider_call_sid),
           initiated_by = COALESCE(initiated_by, $2)
       WHERE id = $3`,
      [callSid || null, initiatedBy, session.id]
    ).catch(async (err) => {
      // Column may be missing on older DBs
      if (err && /initiated_by/.test(err.message)) {
        await db.query(
          `UPDATE call_sessions
           SET call_status = 'ringing',
               provider_call_sid = COALESCE($1, provider_call_sid)
           WHERE id = $2`,
          [callSid || null, session.id]
        );
        return;
      }
      throw err;
    });

    const proxy = this.proxyNumber || '+0000000000';
    const statusUrl = `${config.twilio.webhookBaseUrl}/api/calls/webhook/status/${session.id}`;

    logger.info(
      `Inbound proxy: session=${session.id} caller=…${callerDigits.slice(-4)} → ${destination} via ${proxy}`,
    );

    return `<?xml version="1.0" encoding="UTF-8"?>
<Response>
  <Dial callerId="${proxy}" action="${statusUrl}" method="POST" timeout="45">
    <Number statusCallback="${statusUrl}" statusCallbackEvent="initiated ringing answered completed" statusCallbackMethod="POST">${destination}</Number>
  </Dial>
</Response>`;
  }

  /** @deprecated Kept for older Twilio number config pointing at connect webhooks */
  async handleConnectWebhook(sessionId) {
    const result = await db.query(
      `SELECT cs.*, sp.phone_number AS seeker_phone, sp.country_code AS seeker_country_code
       FROM call_sessions cs
       JOIN seeker_profiles sp ON cs.seeker_id = sp.id
       WHERE cs.id = $1`,
      [sessionId]
    );

    if (result.rows.length === 0) {
      return this._twimlHangup('Call session not found');
    }

    const session = result.rows[0];
    const seekerPhone = this._formatPhone(session.seeker_phone, session.seeker_country_code);

    await db.query(
      `UPDATE call_sessions SET call_status = 'in_progress' WHERE id = $1`,
      [sessionId]
    );

    return `<?xml version="1.0" encoding="UTF-8"?>
<Response>
  <Dial callerId="${config.twilio.phoneNumber || '+0000000000'}">
    <Number>${seekerPhone}</Number>
  </Dial>
</Response>`;
  }

  /** @deprecated Kept for older Twilio number config */
  async handleConnectWebhookToOwner(sessionId) {
    const result = await db.query(
      `SELECT cs.*, s.phone_number AS owner_phone, s.country_code AS owner_country_code
       FROM call_sessions cs
       JOIN salons s ON cs.owner_id = s.id
       WHERE cs.id = $1`,
      [sessionId]
    );

    if (result.rows.length === 0) {
      return this._twimlHangup('Call session not found');
    }

    const session = result.rows[0];
    const ownerPhone = this._formatPhone(session.owner_phone, session.owner_country_code);

    await db.query(
      `UPDATE call_sessions SET call_status = 'in_progress' WHERE id = $1`,
      [sessionId]
    );

    return `<?xml version="1.0" encoding="UTF-8"?>
<Response>
  <Dial callerId="${config.twilio.phoneNumber || '+0000000000'}">
    <Number>${ownerPhone}</Number>
  </Dial>
</Response>`;
  }

  async handleStatusWebhook(sessionId, statusData) {
    const { CallStatus, DialCallStatus, CallDuration, DialCallDuration } = statusData;

    const raw = DialCallStatus || CallStatus;
    const statusMap = {
      initiated: 'initiated',
      ringing: 'ringing',
      'in-progress': 'in_progress',
      answered: 'in_progress',
      completed: 'completed',
      failed: 'failed',
      'no-answer': 'no_answer',
      busy: 'busy',
      canceled: 'failed',
      cancelled: 'failed',
    };

    const mappedStatus = statusMap[raw] || (raw ? 'failed' : null);
    if (!mappedStatus) return;

    const duration = parseInt(DialCallDuration || CallDuration, 10) || 0;

    await db.query(
      `UPDATE call_sessions 
       SET call_status = $1, 
           duration_seconds = GREATEST(COALESCE(duration_seconds, 0), $2), 
           ended_at = CASE WHEN $1 IN ('completed', 'failed', 'no_answer', 'busy') THEN CURRENT_TIMESTAMP ELSE ended_at END
       WHERE id = $3`,
      [mappedStatus, duration, sessionId]
    );

    logger.info(`Status webhook: session=${sessionId}, status=${mappedStatus}, duration=${duration}s`);
  }

  async getCallHistory(applicationId, salonId) {
    const result = await db.query(
      `SELECT cs.id, cs.call_status, cs.duration_seconds, cs.created_at, cs.ended_at
       FROM call_sessions cs
       WHERE cs.application_id = $1 AND cs.owner_id = $2
       ORDER BY cs.created_at DESC
       LIMIT 10`,
      [applicationId, salonId]
    );

    return {
      calls: result.rows.map((row) => ({
        id: row.id,
        status: row.call_status,
        duration: row.duration_seconds,
        createdAt: row.created_at,
        endedAt: row.ended_at,
      })),
      totalCalls: result.rows.length,
    };
  }

  _phoneDigits(phone) {
    if (!phone) return '';
    return String(phone).replace(/[^\d]/g, '');
  }

  _formatPhone(phone, countryCode) {
    if (!phone) return '';
    const cleaned = phone.replace(/[^\d]/g, '');
    const code = (countryCode || '+91').replace(/[^\d]/g, '');

    if (cleaned.startsWith(code)) {
      return `+${cleaned}`;
    }
    return `+${code}${cleaned}`;
  }

  _twimlHangup(reason) {
    const safe = String(reason || 'Call ended').replace(/[<>&]/g, '');
    return `<?xml version="1.0" encoding="UTF-8"?>
<Response>
  <Say voice="alice">${safe}</Say>
  <Hangup/>
</Response>`;
  }
}

export default new CallMaskingService();
