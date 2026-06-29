const express = require('express');
const router = express.Router();
const Category = require('../models/Category');
const Article = require('../models/Article');
const authMiddleware = require('../middleware/authMiddleware');
const adminMiddleware = require('../middleware/adminMiddleware');

// GET /api/categories
router.get('/', async (req, res) => {
  try {
    const categories = await Category.find({ isActive: true }).sort({ order: 1, name: 1 });
    res.json({ categories });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/categories/all (admin)
router.get('/all', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const categories = await Category.find().sort({ order: 1, name: 1 });
    res.json({ categories });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// GET /api/categories/:id
router.get('/:id', async (req, res) => {
  try {
    const cat = await Category.findById(req.params.id);
    if (!cat) return res.status(404).json({ message: 'Category not found' });
    res.json({ category: cat });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// POST /api/categories (admin)
router.post('/', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { name, description, color, icon, image, order } = req.body;
    const existing = await Category.findOne({ name: new RegExp(`^${name}$`, 'i') });
    if (existing) return res.status(409).json({ message: 'Category already exists' });

    const cat = await Category.create({ name, description, color, icon, image, order });
    res.status(201).json({ message: 'Category created', category: cat });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// PUT /api/categories/:id (admin)
router.put('/:id', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const { name, description, color, icon, image, order, isActive } = req.body;
    const cat = await Category.findByIdAndUpdate(
      req.params.id,
      { name, description, color, icon, image, order, isActive },
      { new: true, runValidators: true }
    );
    if (!cat) return res.status(404).json({ message: 'Category not found' });
    res.json({ message: 'Category updated', category: cat });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

// DELETE /api/categories/:id (admin)
router.delete('/:id', authMiddleware, adminMiddleware, async (req, res) => {
  try {
    const articleCount = await Article.countDocuments({ category: req.params.id });
    if (articleCount > 0)
      return res.status(400).json({ message: `Cannot delete: ${articleCount} articles use this category` });
    await Category.findByIdAndDelete(req.params.id);
    res.json({ message: 'Category deleted' });
  } catch (err) {
    res.status(500).json({ message: 'Server error', error: err.message });
  }
});

module.exports = router;
