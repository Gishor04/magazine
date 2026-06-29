const express = require('express');
const router = express.Router();
const User = require('../models/User');
const Article = require('../models/Article');
const Notification = require('../models/Notification');
const authMiddleware = require('../middleware/authMiddleware');

// GET /api/users/bookmarks
router.get('/bookmarks', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.userId)
      .populate({
        path: 'bookmarks',
        match: { status: 'published' },
        select: 'title description featuredImage categoryName categorySlug publishedAt readTime views likesCount commentsCount',
        options: { sort: { publishedAt: -1 } },
      })
      .lean();

    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json({ bookmarks: user.bookmarks || [] });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/users/reading-history
router.get('/reading-history', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.userId)
      .populate({
        path: 'readingHistory.article',
        select: 'title featuredImage categoryName publishedAt readTime',
      })
      .lean();

    if (!user) return res.status(404).json({ message: 'User not found' });

    const history = (user.readingHistory || [])
      .filter(h => h.article)
      .sort((a, b) => new Date(b.readAt) - new Date(a.readAt))
      .slice(0, 50);

    res.json({ history });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/users/reading-history
router.post('/reading-history', authMiddleware, async (req, res) => {
  try {
    const { articleId } = req.body;
    const user = await User.findById(req.userId);
    const existing = user.readingHistory.find(h => h.article?.toString() === articleId);
    if (existing) {
      existing.readAt = new Date();
    } else {
      user.readingHistory.push({ article: articleId, readAt: new Date() });
      if (user.readingHistory.length > 100) user.readingHistory.shift();
    }
    await user.save({ validateBeforeSave: false });
    res.json({ message: 'Reading history updated' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/users/recommended
router.get('/recommended', authMiddleware, async (req, res) => {
  try {
    const user = await User.findById(req.userId).lean();
    const interests = user.interests || [];

    const query = { status: 'published' };
    if (interests.length) {
      query.$or = [
        { categorySlug: { $in: interests } },
        { tags: { $in: interests } },
      ];
    }

    const articles = await Article.find(query)
      .sort('-views -publishedAt')
      .limit(8)
      .select('title description featuredImage categoryName categorySlug publishedAt readTime views likesCount')
      .lean();

    res.json({ articles });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
