const express = require('express');
const router = express.Router();
const User = require('../models/User');
const Article = require('../models/Article');
const Post = require('../models/Post');
const Comment = require('../models/Comment');
const Category = require('../models/Category');
const ContactMessage = require('../models/ContactMessage');
const Notification = require('../models/Notification');
const Settings = require('../models/Settings');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');

// All admin routes require auth + admin
router.use(authMiddleware, adminMiddleware);

// --- DASHBOARD ---
router.get('/dashboard', async (req, res) => {
  try {
    const [
      totalUsers,
      totalArticles,
      totalPosts,
      totalComments,
      totalCategories,
      totalMessages,
      pendingPosts,
      unreadMessages,
      recentUsers,
      recentArticles,
      topArticles,
    ] = await Promise.all([
      User.countDocuments(),
      Article.countDocuments({ status: 'published' }),
      Post.countDocuments(),
      Comment.countDocuments({ isDeleted: false }),
      Category.countDocuments(),
      ContactMessage.countDocuments(),
      Post.countDocuments({ status: 'pending' }),
      ContactMessage.countDocuments({ isRead: false }),
      User.find().sort('-createdAt').limit(5).select('username email avatar role status createdAt').lean(),
      Article.find({ status: 'published' }).sort('-publishedAt').limit(5).select('title categoryName views likesCount publishedAt').lean(),
      Article.find({ status: 'published' }).sort('-views').limit(5).select('title views likesCount commentsCount categoryName').lean(),
    ]);

    // Monthly user growth (last 6 months)
    const now = new Date();
    const monthlyStats = [];
    for (let i = 5; i >= 0; i--) {
      const start = new Date(now.getFullYear(), now.getMonth() - i, 1);
      const end = new Date(now.getFullYear(), now.getMonth() - i + 1, 0);
      const [users, articles] = await Promise.all([
        User.countDocuments({ createdAt: { $gte: start, $lte: end } }),
        Article.countDocuments({ status: 'published', publishedAt: { $gte: start, $lte: end } }),
      ]);
      monthlyStats.push({
        month: start.toLocaleString('default', { month: 'short' }),
        users,
        articles,
      });
    }

    res.json({
      stats: {
        totalUsers,
        totalArticles,
        totalPosts,
        totalComments,
        totalCategories,
        totalMessages,
        pendingPosts,
        unreadMessages,
      },
      recentUsers,
      recentArticles,
      topArticles,
      monthlyStats,
    });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// --- USER MANAGEMENT ---
router.get('/users', async (req, res) => {
  try {
    const { page = 1, limit = 20, search, role, status, sort = '-createdAt' } = req.query;
    const query = {};
    if (role) query.role = role;
    if (status) query.status = status;
    if (search) query.$or = [
      { username: { $regex: search, $options: 'i' } },
      { email: { $regex: search, $options: 'i' } },
    ];

    const skip = (Number(page) - 1) * Number(limit);
    const [users, total] = await Promise.all([
      User.find(query).select('-password -loginHistory -resetPasswordToken').sort(sort).skip(skip).limit(Number(limit)).lean(),
      User.countDocuments(query),
    ]);

    res.json({ users, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.get('/users/:id', async (req, res) => {
  try {
    const user = await User.findById(req.params.id).select('-password -resetPasswordToken').lean();
    if (!user) return res.status(404).json({ message: 'User not found' });

    const [articleCount, postCount, commentCount] = await Promise.all([
      Article.countDocuments({ author: req.params.id }),
      Post.countDocuments({ author: req.params.id }),
      Comment.countDocuments({ author: req.params.id }),
    ]);

    res.json({ user: { ...user, articleCount, postCount, commentCount } });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.post('/users', async (req, res) => {
  try {
    const { username, email, password, role } = req.body;
    if (!username || !email || !password) return res.status(400).json({ message: 'All fields required' });

    const existing = await User.findOne({ email: email.toLowerCase() });
    if (existing) return res.status(409).json({ message: 'Email already in use' });

    const user = await User.create({ username, email, password, role: role || 'member' });
    res.status(201).json({ message: 'User created', user: { id: user._id, username: user.username, email: user.email, role: user.role } });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/users/:id', async (req, res) => {
  try {
    const { username, email, role, status, bio, phone } = req.body;
    const user = await User.findByIdAndUpdate(
      req.params.id,
      { username, email, role, status, bio, phone },
      { new: true, runValidators: true }
    ).select('-password');
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json({ message: 'User updated', user });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.delete('/users/:id', async (req, res) => {
  try {
    if (req.params.id === req.userId) return res.status(400).json({ message: 'Cannot delete your own account' });
    await User.findByIdAndDelete(req.params.id);
    res.json({ message: 'User deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/users/:id/suspend', async (req, res) => {
  try {
    await User.findByIdAndUpdate(req.params.id, { status: 'suspended' });
    res.json({ message: 'User suspended' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/users/:id/activate', async (req, res) => {
  try {
    await User.findByIdAndUpdate(req.params.id, { status: 'active' });
    res.json({ message: 'User activated' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/users/:id/role', async (req, res) => {
  try {
    const { role } = req.body;
    if (!['member', 'admin'].includes(role)) return res.status(400).json({ message: 'Invalid role' });
    await User.findByIdAndUpdate(req.params.id, { role });
    res.json({ message: 'Role updated' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// --- ARTICLE MANAGEMENT ---
router.get('/articles', async (req, res) => {
  try {
    const { page = 1, limit = 20, status, category, search, sort = '-createdAt' } = req.query;
    const query = {};
    if (status) query.status = status;
    if (category) query.categorySlug = category;
    if (search) query.$or = [
      { title: { $regex: search, $options: 'i' } },
      { description: { $regex: search, $options: 'i' } },
    ];

    const skip = (Number(page) - 1) * Number(limit);
    const [articles, total] = await Promise.all([
      Article.find(query).sort(sort).skip(skip).limit(Number(limit)).select('-content -likes').lean(),
      Article.countDocuments(query),
    ]);

    res.json({ articles, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/articles/:id/publish', async (req, res) => {
  try {
    await Article.findByIdAndUpdate(req.params.id, { status: 'published', publishedAt: new Date() });
    res.json({ message: 'Article published' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/articles/:id/unpublish', async (req, res) => {
  try {
    await Article.findByIdAndUpdate(req.params.id, { status: 'draft' });
    res.json({ message: 'Article unpublished' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/articles/:id/archive', async (req, res) => {
  try {
    await Article.findByIdAndUpdate(req.params.id, { status: 'archived' });
    res.json({ message: 'Article archived' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/articles/:id/feature', async (req, res) => {
  try {
    const { isFeatured } = req.body;
    await Article.findByIdAndUpdate(req.params.id, { isFeatured });
    res.json({ message: 'Article featured status updated' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// --- POST MANAGEMENT ---
router.get('/posts', async (req, res) => {
  try {
    const { page = 1, limit = 20, status, search } = req.query;
    const query = {};
    if (status) query.status = status;
    if (search) query.title = { $regex: search, $options: 'i' };

    const skip = (Number(page) - 1) * Number(limit);
    const [posts, total] = await Promise.all([
      Post.find(query).populate('author', 'username email avatar').sort('-createdAt').skip(skip).limit(Number(limit)).lean(),
      Post.countDocuments(query),
    ]);

    res.json({ posts, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/posts/:id/approve', async (req, res) => {
  try {
    await Post.findByIdAndUpdate(req.params.id, { status: 'approved' });
    res.json({ message: 'Post approved' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/posts/:id/reject', async (req, res) => {
  try {
    const { reason } = req.body;
    await Post.findByIdAndUpdate(req.params.id, { status: 'rejected', rejectionReason: reason || '' });
    res.json({ message: 'Post rejected' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.delete('/posts/:id', async (req, res) => {
  try {
    await Post.findByIdAndDelete(req.params.id);
    await Comment.deleteMany({ post: req.params.id });
    res.json({ message: 'Post deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// --- COMMENT MANAGEMENT ---
router.get('/comments', async (req, res) => {
  try {
    const { page = 1, limit = 20, search } = req.query;
    const query = { isDeleted: false };
    if (search) query.content = { $regex: search, $options: 'i' };

    const skip = (Number(page) - 1) * Number(limit);
    const [comments, total] = await Promise.all([
      Comment.find(query).populate('author', 'username email avatar').sort('-createdAt').skip(skip).limit(Number(limit)).lean(),
      Comment.countDocuments(query),
    ]);

    res.json({ comments, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.delete('/comments/:id', async (req, res) => {
  try {
    await Comment.findByIdAndUpdate(req.params.id, { isDeleted: true });
    res.json({ message: 'Comment deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/comments/:id/approve', async (req, res) => {
  try {
    await Comment.findByIdAndUpdate(req.params.id, { isApproved: true });
    res.json({ message: 'Comment approved' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// --- ANALYTICS ---
router.get('/analytics', async (req, res) => {
  try {
    const now = new Date();
    const last30 = new Date(now - 30 * 24 * 60 * 60 * 1000);

    const [
      newUsersLast30,
      topArticles,
      categoryStats,
      articlesByStatus,
      postsByStatus,
    ] = await Promise.all([
      User.countDocuments({ createdAt: { $gte: last30 } }),
      Article.find({ status: 'published' }).sort('-views').limit(10).select('title views likesCount commentsCount categoryName').lean(),
      Article.aggregate([
        { $match: { status: 'published' } },
        { $group: { _id: '$categoryName', count: { $sum: 1 }, totalViews: { $sum: '$views' } } },
        { $sort: { count: -1 } },
      ]),
      Article.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
      Post.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
    ]);

    // Convert aggregation arrays to plain maps for easy consumption
    const articlesByStatusMap = {};
    articlesByStatus.forEach(s => { articlesByStatusMap[s._id] = s.count; });
    const postsByStatusMap = {};
    postsByStatus.forEach(s => { postsByStatusMap[s._id] = s.count; });

    res.json({ newUsersLast30, topArticles, categoryStats, articlesByStatus: articlesByStatusMap, postsByStatus: postsByStatusMap });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// --- SETTINGS ---
router.get('/settings', async (req, res) => {
  try {
    const settings = await Settings.find().lean();
    res.json({ settings });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/settings', async (req, res) => {
  try {
    const { settings } = req.body;
    // Accept either an array [{key, value, group}] or a plain object {key: value}
    const entries = Array.isArray(settings)
      ? settings
      : Object.entries(settings).map(([key, value]) => ({ key, value }));

    const ops = entries.map(({ key, value, group, label }) => ({
      updateOne: {
        filter: { key },
        update: { $set: { key, value, ...(group ? { group } : {}), ...(label ? { label } : {}) } },
        upsert: true,
      },
    }));
    await Settings.bulkWrite(ops);
    res.json({ message: 'Settings updated' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// --- MESSAGES (Contact Messages) ---
router.get('/messages', async (req, res) => {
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

router.put('/messages/:id/read', async (req, res) => {
  try {
    await ContactMessage.findByIdAndUpdate(req.params.id, { isRead: true, status: 'read' });
    res.json({ message: 'Message marked as read' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.put('/messages/:id/reply', async (req, res) => {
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

router.put('/messages/:id/archive', async (req, res) => {
  try {
    await ContactMessage.findByIdAndUpdate(req.params.id, { status: 'archived' });
    res.json({ message: 'Message archived' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

router.delete('/messages/:id', async (req, res) => {
  try {
    await ContactMessage.findByIdAndDelete(req.params.id);
    res.json({ message: 'Message deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
