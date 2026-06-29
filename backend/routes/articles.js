const express = require('express');
const router = express.Router();
const Article = require('../models/Article');
const Comment = require('../models/Comment');
const Category = require('../models/Category');
const User = require('../models/User');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');
const upload = require('../middleware/uploadMiddleware');

// GET /api/articles - list with search, filter, sort, pagination
router.get('/', async (req, res) => {
  try {
    const {
      page = 1,
      limit = 12,
      category,
      tag,
      search,
      sort = '-publishedAt',
      featured,
      trending,
      author,
    } = req.query;

    const query = { status: 'published' };
    if (category) query.categorySlug = category;
    if (tag) query.tags = { $in: [tag] };
    if (featured === 'true') query.isFeatured = true;
    if (trending === 'true') query.isTrending = true;
    if (author) query.author = author;
    if (search) {
      query.$or = [
        { title: { $regex: search, $options: 'i' } },
        { description: { $regex: search, $options: 'i' } },
        { tags: { $in: [new RegExp(search, 'i')] } },
      ];
    }

    const skip = (Number(page) - 1) * Number(limit);
    const [articles, total] = await Promise.all([
      Article.find(query)
        .sort(sort)
        .skip(skip)
        .limit(Number(limit))
        .select('-content -likes')
        .lean(),
      Article.countDocuments(query),
    ]);

    res.json({
      articles,
      total,
      page: Number(page),
      pages: Math.ceil(total / Number(limit)),
      hasMore: skip + articles.length < total,
    });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/articles/featured
router.get('/featured', async (req, res) => {
  try {
    const articles = await Article.find({ status: 'published', isFeatured: true })
      .sort('-publishedAt')
      .limit(5)
      .select('-content -likes')
      .lean();
    res.json({ articles });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/articles/trending
router.get('/trending', async (req, res) => {
  try {
    const articles = await Article.find({ status: 'published', isTrending: true })
      .sort('-views')
      .limit(8)
      .select('-content -likes')
      .lean();
    res.json({ articles });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/articles/breaking
router.get('/breaking', async (req, res) => {
  try {
    const articles = await Article.find({ status: 'published', isBreaking: true })
      .sort('-publishedAt')
      .limit(10)
      .select('title slug categoryName categorySlug publishedAt')
      .lean();
    res.json({ articles });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/articles/:id
router.get('/:id', async (req, res) => {
  try {
    const article = await Article.findById(req.params.id).lean();
    if (!article || article.status === 'archived')
      return res.status(404).json({ message: 'Article not found' });
    res.json({ article });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/articles/:id/view
router.post('/:id/view', async (req, res) => {
  try {
    await Article.findByIdAndUpdate(req.params.id, { $inc: { views: 1 } });
    res.json({ message: 'View recorded' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/articles/:id/like
router.post('/:id/like', authMiddleware, async (req, res) => {
  try {
    const article = await Article.findById(req.params.id);
    if (!article) return res.status(404).json({ message: 'Article not found' });

    const idx = article.likes.indexOf(req.userId);
    if (idx === -1) {
      article.likes.push(req.userId);
    } else {
      article.likes.splice(idx, 1);
    }
    article.likesCount = article.likes.length;
    await article.save({ validateBeforeSave: false });

    res.json({ liked: idx === -1, likesCount: article.likesCount });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/articles/:id/bookmark
router.post('/:id/bookmark', authMiddleware, async (req, res) => {
  try {
    const article = await Article.findById(req.params.id);
    if (!article) return res.status(404).json({ message: 'Article not found' });

    const user = await User.findById(req.userId);
    const idx = user.bookmarks.indexOf(req.params.id);
    if (idx === -1) {
      user.bookmarks.push(req.params.id);
      article.bookmarksCount = (article.bookmarksCount || 0) + 1;
    } else {
      user.bookmarks.splice(idx, 1);
      article.bookmarksCount = Math.max(0, (article.bookmarksCount || 1) - 1);
    }
    await Promise.all([user.save({ validateBeforeSave: false }), article.save({ validateBeforeSave: false })]);

    res.json({ bookmarked: idx === -1, bookmarksCount: article.bookmarksCount });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/articles/:id/comments
router.get('/:id/comments', async (req, res) => {
  try {
    const comments = await Comment.find({ article: req.params.id, isDeleted: false, isApproved: true, parent: null })
      .populate('author', 'username avatar')
      .sort('-createdAt')
      .lean();
    res.json({ comments });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/articles/:id/comments
router.post('/:id/comments', authMiddleware, async (req, res) => {
  try {
    const { content, parentId } = req.body;
    if (!content?.trim()) return res.status(400).json({ message: 'Comment content is required' });

    const article = await Article.findById(req.params.id);
    if (!article) return res.status(404).json({ message: 'Article not found' });

    const comment = await Comment.create({
      content: content.trim(),
      author: req.userId,
      article: req.params.id,
      parent: parentId || null,
    });
    article.commentsCount += 1;
    await article.save({ validateBeforeSave: false });

    await comment.populate('author', 'username avatar');
    res.status(201).json({ message: 'Comment added', comment });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/articles (admin)
router.post('/', authMiddleware, adminMiddleware, upload.single('featuredImage'), async (req, res) => {
  try {
    const { title, description, content, categoryId, tags, status, isFeatured, isTrending, isBreaking, readTime } = req.body;
    if (!title || !description) return res.status(400).json({ message: 'Title and description are required' });

    let categoryName = '';
    let categorySlug = '';
    if (categoryId) {
      const cat = await Category.findById(categoryId);
      if (cat) {
        categoryName = cat.name;
        categorySlug = cat.slug;
        await Category.findByIdAndUpdate(categoryId, { $inc: { articleCount: 1 } });
      }
    }

    const featuredImage = req.file ? `/uploads/${req.file.filename}` : (req.body.featuredImage || '');

    const article = await Article.create({
      title,
      description,
      content: content || '',
      featuredImage,
      author: req.userId,
      authorName: req.user.username,
      category: categoryId || null,
      categoryName,
      categorySlug,
      tags: tags ? (Array.isArray(tags) ? tags : tags.split(',').map(t => t.trim())) : [],
      status: status || 'published',
      isFeatured: isFeatured === 'true' || isFeatured === true,
      isTrending: isTrending === 'true' || isTrending === true,
      isBreaking: isBreaking === 'true' || isBreaking === true,
      readTime: Number(readTime) || 5,
    });

    res.status(201).json({ message: 'Article created', article });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/articles/:id (admin)
router.put('/:id', authMiddleware, adminMiddleware, upload.single('featuredImage'), async (req, res) => {
  try {
    const article = await Article.findById(req.params.id);
    if (!article) return res.status(404).json({ message: 'Article not found' });

    const { title, description, content, categoryId, tags, status, isFeatured, isTrending, isBreaking, readTime } = req.body;

    if (title) article.title = title;
    if (description) article.description = description;
    if (content !== undefined) article.content = content;
    if (req.file) article.featuredImage = `/uploads/${req.file.filename}`;
    else if (req.body.featuredImage !== undefined) article.featuredImage = req.body.featuredImage;
    if (status) article.status = status;
    if (isFeatured !== undefined) article.isFeatured = isFeatured === 'true' || isFeatured === true;
    if (isTrending !== undefined) article.isTrending = isTrending === 'true' || isTrending === true;
    if (isBreaking !== undefined) article.isBreaking = isBreaking === 'true' || isBreaking === true;
    if (readTime) article.readTime = Number(readTime);
    if (tags) article.tags = Array.isArray(tags) ? tags : tags.split(',').map(t => t.trim());
    if (categoryId) {
      const cat = await Category.findById(categoryId);
      if (cat) {
        article.category = categoryId;
        article.categoryName = cat.name;
        article.categorySlug = cat.slug;
      }
    }

    await article.save();
    res.json({ message: 'Article updated', article });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// DELETE /api/articles/:id (admin)
router.delete('/:id', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const article = await Article.findByIdAndDelete(req.params.id);
    if (!article) return res.status(404).json({ message: 'Article not found' });
    await Comment.deleteMany({ article: req.params.id });
    res.json({ message: 'Article deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
