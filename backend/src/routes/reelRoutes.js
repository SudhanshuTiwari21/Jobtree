import express from 'express';
import { param, body, validationResult } from 'express-validator';
import reelService from '../services/reelService.js';
import s3Service from '../services/s3Service.js';
import { authenticateOwnerOrSeeker, authenticate } from '../middleware/auth.js';
import { asyncHandler } from '../middleware/errorHandler.js';
import logger from '../utils/logger.js';

const router = express.Router();

const handleValidationErrors = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(400).json({ success: false, message: 'Validation failed', errors: errors.array() });
  }
  next();
};

// ---------------------------------------------------------------------------
// Media upload (raw binary) - returns the stored URL to attach to a reel
// ---------------------------------------------------------------------------
router.post(
  '/media/upload',
  authenticateOwnerOrSeeker,
  express.raw({ limit: '40mb', type: '*/*' }),
  asyncHandler(async (req, res) => {
    const rawCt = (req.get('Content-Type') || '').split(';')[0].trim().toLowerCase();
    if (!req.body || !req.body.length) {
      return res.status(400).json({ success: false, message: 'Empty upload body' });
    }
    const headerMediaType = String(req.get('X-Media-Type') || '').toLowerCase();
    const mediaType = headerMediaType === 'image' || rawCt.startsWith('image/') ? 'photo' : 'video';
    const filename = req.get('X-Filename') || '';

    let fileUrl;
    if (req.userType === 'seeker') {
      fileUrl = await s3Service.uploadSeekerBuffer(req.userId, mediaType, rawCt, req.body, { filename });
    } else {
      fileUrl = await s3Service.uploadSalonBuffer(req.userId, mediaType, rawCt, req.body, { filename });
    }
    const displayUrl = await s3Service.presignGetUrl(fileUrl);

    res.status(201).json({ success: true, fileUrl, displayUrl, mediaType: mediaType === 'photo' ? 'image' : 'video' });
  })
);

// ---------------------------------------------------------------------------
// Create a reel
// ---------------------------------------------------------------------------
router.post(
  '/',
  authenticateOwnerOrSeeker,
  [
    body('mediaUrl').isString().trim().notEmpty(),
    body('mediaType').optional().isIn(['video', 'image']),
    body('caption').optional().isString().isLength({ max: 2200 }),
    body('jobRole').optional().isString().isLength({ max: 100 }),
    body('city').optional().isString().isLength({ max: 100 }),
    body('thumbnailUrl').optional().isString(),
    handleValidationErrors,
  ],
  asyncHandler(async (req, res) => {
    const reel = await reelService.createReel(req.userType, req.userId, {
      mediaType: req.body.mediaType,
      mediaUrl: req.body.mediaUrl,
      thumbnailUrl: req.body.thumbnailUrl,
      caption: req.body.caption,
      jobRole: req.body.jobRole,
      city: req.body.city,
    });
    res.status(201).json({ success: true, reel });
  })
);

// ---------------------------------------------------------------------------
// Feed (ranked + infinite scroll)
// ---------------------------------------------------------------------------
router.get(
  '/feed',
  authenticateOwnerOrSeeker,
  asyncHandler(async (req, res) => {
    const limit = Math.min(parseInt(req.query.limit, 10) || 10, 20);
    const offset = Math.max(parseInt(req.query.offset, 10) || 0, 0);
    const result = await reelService.getFeed(req.userType, req.userId, { limit, offset });
    res.json({ success: true, ...result });
  })
);

router.get(
  '/saved',
  authenticateOwnerOrSeeker,
  asyncHandler(async (req, res) => {
    const items = await reelService.getSavedReels(req.userType, req.userId, {
      limit: Math.min(parseInt(req.query.limit, 10) || 30, 50),
      offset: Math.max(parseInt(req.query.offset, 10) || 0, 0),
    });
    res.json({ success: true, items });
  })
);

router.get(
  '/author/:authorType/:authorId',
  authenticateOwnerOrSeeker,
  [
    param('authorType').isIn(['seeker', 'owner']),
    param('authorId').isUUID(),
    handleValidationErrors,
  ],
  asyncHandler(async (req, res) => {
    const items = await reelService.getAuthorReels(
      req.userType,
      req.userId,
      req.params.authorType,
      req.params.authorId,
      {
        limit: Math.min(parseInt(req.query.limit, 10) || 30, 50),
        offset: Math.max(parseInt(req.query.offset, 10) || 0, 0),
      }
    );
    res.json({ success: true, items });
  })
);

// ---------------------------------------------------------------------------
// Owner → seeker connect (enables chat / hire / interview from a reel)
// ---------------------------------------------------------------------------
router.post(
  '/connect/:seekerId',
  authenticate, // owner only
  [param('seekerId').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const result = await reelService.connectOwnerToSeeker(req.salonId, req.params.seekerId, req.body?.jobId || null);
    res.status(201).json({ success: true, ...result });
  })
);

// ---------------------------------------------------------------------------
// Single reel + social actions
// ---------------------------------------------------------------------------
router.get(
  '/:id',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const reel = await reelService.getReelById(req.userType, req.userId, req.params.id);
    res.json({ success: true, reel });
  })
);

router.delete(
  '/:id',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    await reelService.deleteReel(req.userType, req.userId, req.params.id);
    res.json({ success: true });
  })
);

router.post(
  '/:id/view',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const r = await reelService.recordView(req.userType, req.userId, req.params.id);
    res.json({ success: true, ...r });
  })
);

router.post(
  '/:id/like',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const r = await reelService.likeReel(req.userType, req.userId, req.params.id);
    res.json({ success: true, ...r });
  })
);

router.delete(
  '/:id/like',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const r = await reelService.unlikeReel(req.userType, req.userId, req.params.id);
    res.json({ success: true, ...r });
  })
);

router.post(
  '/:id/save',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const r = await reelService.toggleSave(req.userType, req.userId, req.params.id);
    res.json({ success: true, ...r });
  })
);

router.post(
  '/:id/share',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const r = await reelService.incrementShare(req.params.id);
    res.json({ success: true, ...r });
  })
);

router.post(
  '/:id/report',
  authenticateOwnerOrSeeker,
  [
    param('id').isUUID(),
    body('reason').optional().isString(),
    body('details').optional().isString(),
    handleValidationErrors,
  ],
  asyncHandler(async (req, res) => {
    const r = await reelService.reportReel(req.userType, req.userId, req.params.id, req.body?.reason, req.body?.details);
    res.json({ success: true, ...r });
  })
);

router.get(
  '/:id/comments',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const items = await reelService.listComments(req.params.id, {
      limit: Math.min(parseInt(req.query.limit, 10) || 50, 100),
      offset: Math.max(parseInt(req.query.offset, 10) || 0, 0),
    });
    res.json({ success: true, items });
  })
);

router.post(
  '/:id/comments',
  authenticateOwnerOrSeeker,
  [param('id').isUUID(), body('body').isString().trim().notEmpty(), handleValidationErrors],
  asyncHandler(async (req, res) => {
    const comment = await reelService.addComment(req.userType, req.userId, req.params.id, req.body.body);
    res.status(201).json({ success: true, comment });
  })
);

export default router;
