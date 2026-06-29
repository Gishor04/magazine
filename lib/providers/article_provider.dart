import 'package:flutter/material.dart';
import '../models/article_model.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import '../constants/api_constants.dart';
import '../data/sample_data.dart';

class ArticleProvider extends ChangeNotifier {
  List<ArticleModel> _featured = [];
  List<ArticleModel> _trending = [];
  List<ArticleModel> _breaking = [];
  List<ArticleModel> _articles = [];
  List<ArticleModel> _editorsPicks = [];
  List<ArticleModel> _mostRead = [];
  List<CategoryModel> _categories = [];
  bool _loading = false;
  bool _hasMore = true;
  bool _usingSampleData = false;
  int _page = 1;
  String _selectedCategory = '';
  String _searchQuery = '';
  String _sortBy = '-publishedAt';

  List<ArticleModel> get featured => _featured;
  List<ArticleModel> get trending => _trending;
  List<ArticleModel> get breaking => _breaking;
  List<ArticleModel> get articles => _articles;
  List<ArticleModel> get editorsPicks => _editorsPicks;
  List<ArticleModel> get mostRead => _mostRead;
  List<CategoryModel> get categories => _categories;
  bool get loading => _loading;
  bool get hasMore => _hasMore;
  bool get usingSampleData => _usingSampleData;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  Future<void> loadHomeData() async {
    _loading = true;
    notifyListeners();

    final results = await Future.wait([
      _loadFeatured(),
      _loadTrending(),
      _loadBreaking(),
    ]);
    await loadCategories();

    final anySucceeded = results.any((r) => r == true);
    if (!anySucceeded) {
      _loadSampleData();
    } else {
      _editorsPicks = _featured.where((a) => a.likesCount > 500).take(4).toList();
      if (_editorsPicks.isEmpty) _editorsPicks = SampleData.editorsPicks;
      _mostRead = [];
    }

    await loadArticles(reset: true);
    _loading = false;
    notifyListeners();
  }

  void _loadSampleData() {
    _usingSampleData = true;
    _featured = SampleData.featured;
    _trending = SampleData.trending;
    _breaking = SampleData.breaking;
    _editorsPicks = SampleData.editorsPicks;
    _mostRead = SampleData.mostRead;
    _categories = SampleData.categories;
    _articles = _applyFilters(SampleData.articles);
    _hasMore = false;
  }

  List<ArticleModel> _applyFilters(List<ArticleModel> src) {
    var list = src;
    if (_selectedCategory.isNotEmpty) {
      list = list.where((a) => a.categorySlug == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((a) =>
        a.title.toLowerCase().contains(q) ||
        a.description.toLowerCase().contains(q) ||
        a.authorName.toLowerCase().contains(q) ||
        a.categoryName.toLowerCase().contains(q)).toList();
    }
    switch (_sortBy) {
      case '-views': list.sort((a, b) => b.views.compareTo(a.views)); break;
      case '-likesCount': list.sort((a, b) => b.likesCount.compareTo(a.likesCount)); break;
      default: list.sort((a, b) => b.displayDate.compareTo(a.displayDate));
    }
    return list;
  }

  Future<bool> _loadFeatured() async {
    try {
      final res = await ApiService.get(ApiConstants.featuredArticles, auth: false);
      if (res['success'] == true) {
        _featured = (res['articles'] as List).map((a) => ArticleModel.fromJson(a)).toList();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> _loadTrending() async {
    try {
      final res = await ApiService.get(ApiConstants.trendingArticles, auth: false);
      if (res['success'] == true) {
        _trending = (res['articles'] as List).map((a) => ArticleModel.fromJson(a)).toList();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> _loadBreaking() async {
    try {
      final res = await ApiService.get(ApiConstants.breakingNews, auth: false);
      if (res['success'] == true) {
        _breaking = (res['articles'] as List).map((a) => ArticleModel.fromJson(a)).toList();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> loadCategories() async {
    try {
      final res = await ApiService.get(ApiConstants.categories, auth: false);
      if (res['success'] == true) {
        _categories = (res['categories'] as List).map((c) => CategoryModel.fromJson(c)).toList();
        return;
      }
    } catch (_) {}
    _categories = SampleData.categories;
  }

  Future<void> loadArticles({bool reset = false}) async {
    if (_usingSampleData) {
      if (reset) _articles = _applyFilters(SampleData.articles);
      _hasMore = false;
      _loading = false;
      notifyListeners();
      return;
    }

    if (reset) {
      _page = 1;
      _hasMore = true;
      _articles = [];
    }
    if (!_hasMore) return;

    _loading = true;
    notifyListeners();

    final params = StringBuffer('?page=$_page&limit=12&sort=$_sortBy');
    if (_selectedCategory.isNotEmpty) params.write('&category=$_selectedCategory');
    if (_searchQuery.isNotEmpty) params.write('&search=${Uri.encodeComponent(_searchQuery)}');

    try {
      final res = await ApiService.get('${ApiConstants.articles}$params', auth: false);
      _loading = false;
      if (res['success'] == true) {
        final newArticles = (res['articles'] as List).map((a) => ArticleModel.fromJson(a)).toList();
        _articles = [..._articles, ...newArticles];
        _hasMore = res['hasMore'] ?? false;
        _page++;
      }
    } catch (_) {
      _loading = false;
      if (_articles.isEmpty) {
        _loadSampleData();
      }
    }
    notifyListeners();
  }

  void setCategory(String slug) {
    _selectedCategory = slug;
    if (_usingSampleData) {
      _articles = _applyFilters(SampleData.articles);
      notifyListeners();
    } else {
      loadArticles(reset: true);
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    if (_usingSampleData) {
      _articles = _applyFilters(SampleData.articles);
      notifyListeners();
    } else {
      loadArticles(reset: true);
    }
  }

  void setSort(String sort) {
    _sortBy = sort;
    if (_usingSampleData) {
      _articles = _applyFilters(SampleData.articles);
      notifyListeners();
    } else {
      loadArticles(reset: true);
    }
  }

  Future<ArticleModel?> getArticle(String id) async {
    // check sample data first
    try {
      final local = SampleData.articles.firstWhere((a) => a.id == id);
      return local;
    } catch (_) {}

    try {
      final res = await ApiService.get('${ApiConstants.articles}/$id', auth: false);
      if (res['success'] == true) return ArticleModel.fromJson(res['article']);
    } catch (_) {}
    return null;
  }

  Future<void> recordView(String id) async {
    if (_usingSampleData) return;
    try { await ApiService.post('${ApiConstants.articles}/$id/view', {}); } catch (_) {}
  }

  Future<Map<String, dynamic>> toggleLike(String id) async {
    try { return await ApiService.post('${ApiConstants.articles}/$id/like', {}); } catch (_) {}
    return {'success': false};
  }

  Future<Map<String, dynamic>> toggleBookmark(String id) async {
    try { return await ApiService.post('${ApiConstants.articles}/$id/bookmark', {}); } catch (_) {}
    return {'success': false};
  }

  Future<List<Map<String, dynamic>>> getComments(String id) async {
    if (_usingSampleData) return [];
    try {
      final res = await ApiService.get('${ApiConstants.articles}/$id/comments', auth: false);
      if (res['success'] == true) return List<Map<String, dynamic>>.from(res['comments'] ?? []);
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>> addComment(String id, String content) async {
    try { return await ApiService.post('${ApiConstants.articles}/$id/comments', {'content': content}); } catch (_) {}
    return {'success': false, 'message': 'Offline — comments unavailable'};
  }
}
