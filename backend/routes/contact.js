const express = require('express');
const router = express.Router();
const ContactMessage = require('../models/ContactMessage');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');

// POST /api/contact
router.post('/', async (req, res) => {
  try {
    const { name, email, subject, message, phone } = req.body;
    if (!name || !email || !subject || !message)
      return res.status(400).json({ message: 'Name, email, subject, and message are required' });

    const msg = await ContactMessage.create({
      name,
      email,
      subject,
      message,
      phone: phone || '',
      ip: req.ip,
      submittedBy: req.userId || null,
    });

    res.status(201).json({ message: 'Message sent successfully. We\'ll get back to you soon!', id: msg._id });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/contact (admin)
router.get('/', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { page = 1, limit = 20, status, search } = req.query;
    const query = {};
    if (status) query.status = status;
    if (search) query.$or = [
      { name: { $regex: search, $options: 'i' } },
      { email: { $regex: search, $options: 'i' } },
      { subject: { $regex: search, $options: 'i' } },
    ];

    const skip = (Number(page) - 1) * Number(limit);
    const [messages, total] = await Promise.all([
      ContactMessage.find(query).sort('-createdAt').skip(skip).limit(Number(limit)).lean(),
      ContactMessage.countDocuments(query),
    ]);

    res.json({ messages, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/contact/:id (admin)
router.get('/:id', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const msg = await ContactMessage.findById(req.params.id);
    if (!msg) return res.status(404).json({ message: 'Message not found' });
    if (!msg.isRead) {
      msg.isRead = true;
      msg.status = 'read';
      await msg.save();
    }
    res.json({ message: msg });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/contact/:id/reply (admin)
router.put('/:id/reply', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { reply } = req.body;
    if (!reply) return res.status(400).json({ message: 'Reply text is required' });

    const msg = await ContactMessage.findByIdAndUpdate(
      req.params.id,
      { adminReply: reply, repliedAt: new Date(), repliedBy: req.userId, status: 'replied', isRead: true },
      { new: true }
    );
    if (!msg) return res.status(404).json({ message: 'Message not found' });
    res.json({ message: 'Reply sent', data: msg });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/contact/:id/archive (admin)
router.put('/:id/archive', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    await ContactMessage.findByIdAndUpdate(req.params.id, { status: 'archived' });
    res.json({ message: 'Message archived' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// DELETE /api/contact/:id (admin)
router.delete('/:id', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    await ContactMessage.findByIdAndDelete(req.params.id);
    res.json({ message: 'Message deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
