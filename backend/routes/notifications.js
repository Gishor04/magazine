const express = require('express');
const router = express.Router();
const Notification = require('../models/Notification');
const User = require('../models/User');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');

// GET /api/notifications
router.get('/', authMiddleware, async (req, res) => {
  try {
    const { page = 1, limit = 20 } = req.query;
    const skip = (Number(page) - 1) * Number(limit);

    const [notifications, total, unreadCount] = await Promise.all([
      Notification.find({ user: req.userId }).sort('-createdAt').skip(skip).limit(Number(limit)).lean(),
      Notification.countDocuments({ user: req.userId }),
      Notification.countDocuments({ user: req.userId, isRead: false }),
    ]);

    res.json({ notifications, total, unreadCount, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/notifications/:id/read
router.put('/:id/read', authMiddleware, async (req, res) => {
  try {
    await Notification.findOneAndUpdate({ _id: req.params.id, user: req.userId }, { isRead: true });
    res.json({ message: 'Notification marked as read' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/notifications/read-all
router.put('/read-all', authMiddleware, async (req, res) => {
  try {
    await Notification.updateMany({ user: req.userId, isRead: false }, { isRead: true });
    res.json({ message: 'All notifications marked as read' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// DELETE /api/notifications/:id
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    await Notification.findOneAndDelete({ _id: req.params.id, user: req.userId });
    res.json({ message: 'Notification deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/notifications/broadcast (admin)
router.post('/broadcast', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { title, message, type, link, userIds } = req.body;
    if (!title || !message) return res.status(400).json({ message: 'Title and message are required' });

    let targetUsers;
    if (userIds?.length) {
      targetUsers = userIds;
    } else {
      const users = await User.find({ status: 'active' }).select('_id').lean();
      targetUsers = users.map(u => u._id);
    }

    const notifications = targetUsers.map(userId => ({
      user: userId,
      type: type || 'announcement',
      title,
      message,
      link: link || '',
    }));

    await Notification.insertMany(notifications);
    res.json({ message: `Notification sent to ${targetUsers.length} users` });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
