const express = require('express');
const router = express.Router();
const Post = require('../models/Post');
const Comment = require('../models/Comment');
const User = require('../models/User');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');
const upload = require('../middleware/uploadMiddleware');

// GET /api/posts
router.get('/', async (req, res) => {
  try {
    const { page = 1, limit = 10, category, search } = req.query;
    const query = { status: 'approved' };
    if (category) query.categoryName = { $regex: category, $options: 'i' };
    if (search) query.$or = [
      { title: { $regex: search, $options: 'i' } },
      { content: { $regex: search, $options: 'i' } },
    ];

    const skip = (Number(page) - 1) * Number(limit);
    const [posts, total] = await Promise.all([
      Post.find(query).populate('author', 'username avatar').sort('-createdAt').skip(skip).limit(Number(limit)).lean(),
      Post.countDocuments(query),
    ]);

    res.json({ posts, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/posts/my
router.get('/my', authMiddleware, async (req, res) => {
  try {
    const { page = 1, limit = 10 } = req.query;
    const skip = (Number(page) - 1) * Number(limit);
    const [posts, total] = await Promise.all([
      Post.find({ author: req.userId }).sort('-createdAt').skip(skip).limit(Number(limit)).lean(),
      Post.countDocuments({ author: req.userId }),
    ]);
    res.json({ posts, total, page: Number(page), pages: Math.ceil(total / Number(limit)) });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/posts/:id
router.get('/:id', async (req, res) => {
  try {
    const post = await Post.findById(req.params.id).populate('author', 'username avatar bio').lean();
    if (!post) return res.status(404).json({ message: 'Post not found' });
    await Post.findByIdAndUpdate(req.params.id, { $inc: { views: 1 } });
    res.json({ post });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/posts
router.post('/', authMiddleware, upload.array('images', 5), async (req, res) => {
  try {
    const { title, content, categoryName, tags } = req.body;
    if (!title || !content) return res.status(400).json({ message: 'Title and content are required' });

    const images = req.files ? req.files.map(f => `/uploads/${f.filename}`) : [];
    const post = await Post.create({
      title,
      content,
      images,
      author: req.userId,
      categoryName: categoryName || 'General',
      tags: tags ? (Array.isArray(tags) ? tags : tags.split(',').map(t => t.trim())) : [],
      status: 'pending',
    });

    await post.populate('author', 'username avatar');
    res.status(201).json({ message: 'Post submitted for review', post });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/posts/:id
router.put('/:id', authMiddleware, upload.array('images', 5), async (req, res) => {
  try {
    const post = await Post.findById(req.params.id);
    if (!post) return res.status(404).json({ message: 'Post not found' });
    if (post.author.toString() !== req.userId) return res.status(403).json({ message: 'Not authorized' });
    if (post.status === 'approved') return res.status(400).json({ message: 'Cannot edit approved posts' });

    const { title, content, categoryName, tags } = req.body;
    if (title) post.title = title;
    if (content) post.content = content;
    if (categoryName) post.categoryName = categoryName;
    if (tags) post.tags = Array.isArray(tags) ? tags : tags.split(',').map(t => t.trim());
    if (req.files?.length) post.images = [...post.images, ...req.files.map(f => `/uploads/${f.filename}`)];
    post.status = 'pending';
    await post.save();
    res.json({ message: 'Post updated and re-submitted for review', post });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// DELETE /api/posts/:id
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const post = await Post.findById(req.params.id);
    if (!post) return res.status(404).json({ message: 'Post not found' });

    const user = await User.findById(req.userId);
    if (post.author.toString() !== req.userId && user.role !== 'admin')
      return res.status(403).json({ message: 'Not authorized' });

    await Promise.all([Post.findByIdAndDelete(req.params.id), Comment.deleteMany({ post: req.params.id })]);
    res.json({ message: 'Post deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/posts/:id/like
router.post('/:id/like', authMiddleware, async (req, res) => {
  try {
    const post = await Post.findById(req.params.id);
    if (!post) return res.status(404).json({ message: 'Post not found' });

    const idx = post.likes.indexOf(req.userId);
    if (idx === -1) post.likes.push(req.userId);
    else post.likes.splice(idx, 1);
    post.likesCount = post.likes.length;
    await post.save({ validateBeforeSave: false });
    res.json({ liked: idx === -1, likesCount: post.likesCount });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/posts/:id/comments
router.get('/:id/comments', async (req, res) => {
  try {
    const comments = await Comment.find({ post: req.params.id, isDeleted: false, isApproved: true })
      .populate('author', 'username avatar')
      .sort('-createdAt')
      .lean();
    res.json({ comments });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/posts/:id/comments
router.post('/:id/comments', authMiddleware, async (req, res) => {
  try {
    const { content } = req.body;
    if (!content?.trim()) return res.status(400).json({ message: 'Content is required' });

    const comment = await Comment.create({ content: content.trim(), author: req.userId, post: req.params.id });
    await Post.findByIdAndUpdate(req.params.id, { $inc: { commentsCount: 1 } });
    await comment.populate('author', 'username avatar');
    res.status(201).json({ comment });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
