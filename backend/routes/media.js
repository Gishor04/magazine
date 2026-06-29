const express = require('express');
const router = express.Router();
const Media = require('../models/Media');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');
const upload = require('../middleware/uploadMiddleware');
const path = require('path');
const fs = require('fs');

const getMediaType = (mimetype) => {
  if (mimetype.startsWith('image/')) return 'image';
  if (mimetype.startsWith('video/')) return 'video';
  if (mimetype.startsWith('audio/')) return 'audio';
  if (mimetype.includes('pdf') || mimetype.includes('doc') || mimetype.includes('text')) return 'document';
  return 'other';
};

// POST /api/media/upload
router.post('/upload', authMiddleware, upload.single('file'), async (req, res) => {
  try {
    if (!req.file) return res.status(400).json({ message: 'No file uploaded' });

    const baseUrl = process.env.BASE_URL || `http://localhost:${process.env.PORT || 3000}`;
    const fileUrl = `${baseUrl}/uploads/${req.file.filename}`;

    const media = await Media.create({
      filename: req.file.filename,
      originalName: req.file.originalname,
      mimetype: req.file.mimetype,
      size: req.file.size,
      url: fileUrl,
      path: req.file.path,
      type: getMediaType(req.file.mimetype),
      uploadedBy: req.userId,
      alt: req.body.alt || '',
      description: req.body.description || '',
    });

    res.status(201).json({ message: 'File uploaded', media, url: fileUrl });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/media
router.get('/', authMiddleware, async (req, res) => {
  try {
    const { page = 1, limit = 20, type } = req.query;
    const query = {};
    const user = await require('../models/User').findById(req.userId);

    if (user.role !== 'admin') query.uploadedBy = req.userId;
    if (type) query.type = type;

    const skip = (Number(page) - 1) * Number(limit);
    const [media, total] = await Promise.all([
      Media.find(query).populate('uploadedBy', 'username').sort('-createdAt').skip(skip).limit(Number(limit)).lean(),
      Media.countDocuments(query),
    ]);

    res.json({ media, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// DELETE /api/media/:id
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const media = await Media.findById(req.params.id);
    if (!media) return res.status(404).json({ message: 'Media not found' });

    const user = await require('../models/User').findById(req.userId);
    if (media.uploadedBy.toString() !== req.userId && user.role !== 'admin')
      return res.status(403).json({ message: 'Not authorized' });

    if (fs.existsSync(media.path)) fs.unlinkSync(media.path);
    await Media.findByIdAndDelete(req.params.id);
    res.json({ message: 'Media deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
