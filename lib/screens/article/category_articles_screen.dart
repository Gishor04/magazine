import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/article_model.dart';
import '../../models/category_model.dart';
import '../../data/sample_data.dart';
import 'article_detail_screen.dart';

class CategoryArticlesScreen extends StatefulWidget {
  final CategoryModel category;
  const CategoryArticlesScreen({super.key, required this.category});

  @override
  State<CategoryArticlesScreen> createState() => _CategoryArticlesScreenState();
}

class _CategoryArticlesScreenState extends State<CategoryArticlesScreen> {
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _sort = '-publishedAt';
  bool _searching = false;

  Color get _catColor {
    try {
      final hex = widget.category.color.replaceFirst('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF4F46E5);
    }
  }

  List<ArticleModel> get _filtered {
    var list = SampleData.byCategory(widget.category.slug);
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((a) =>
        a.title.toLowerCase().contains(q) ||
        a.description.toLowerCase().contains(q) ||
        a.authorName.toLowerCase().contains(q) ||
        a.tags.any((t) => t.toLowerCase().contains(q))).toList();
    }
    switch (_sort) {
      case '-views': list.sort((a, b) => b.views.compareTo(a.views)); break;
      case '-likesCount': list.sort((a, b) => b.likesCount.compareTo(a.likesCount)); break;
      default: list.sort((a, b) => b.displayDate.compareTo(a.displayDate)); break;
    }
    return list;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final articles = _filtered;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _catColor;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          // ─── Header ───────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: color,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _searching = !_searching;
                    if (!_searching) {
                      _searchCtrl.clear();
                      _search = '';
                    }
                  });
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort_rounded, color: Colors.white),
                onSelected: (v) => setState(() => _sort = v),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: '-publishedAt', child: Text('Newest First')),
                  const PopupMenuItem(value: '-views', child: Text('Most Viewed')),
                  const PopupMenuItem(value: '-likesCount', child: Text('Most Liked')),
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  // Pattern overlay
                  Opacity(
                    opacity: 0.08,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 8, mainAxisSpacing: 0, crossAxisSpacing: 0),
                      itemBuilder: (_, __) => Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white, width: 0.5),
                        ),
                      ),
                      itemCount: 80,
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(_categoryIcon(widget.category.slug), color: Colors.white, size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.category.name,
                                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      '${articles.length} article${articles.length == 1 ? '' : 's'}',
                                      style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (widget.category.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              widget.category.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12, height: 1.5),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ─── Search bar ──────────────────────────────────────────────
          if (_searching)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search in ${widget.category.name}...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); },
                          )
                        : null,
                    filled: true,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),

          // ─── Sort chips ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _SortChip(label: 'Newest', value: '-publishedAt', current: _sort, color: color, onTap: (v) => setState(() => _sort = v)),
                    const SizedBox(width: 8),
                    _SortChip(label: 'Most Viewed', value: '-views', current: _sort, color: color, onTap: (v) => setState(() => _sort = v)),
                    const SizedBox(width: 8),
                    _SortChip(label: 'Most Liked', value: '-likesCount', current: _sort, color: color, onTap: (v) => setState(() => _sort = v)),
                  ],
                ),
              ),
            ),
          ),

          // ─── Empty state ─────────────────────────────────────────────
          if (articles.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.article_outlined, size: 64, color: color.withOpacity(0.3)),
                    const SizedBox(height: 16),
                    Text(
                      _search.isNotEmpty ? 'No articles match "$_search"' : 'No articles yet',
                      style: TextStyle(fontSize: 15, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                    ),
                    if (_search.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); },
                        child: const Text('Clear search'),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            // ─── Articles grid ────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _ArticleListCard(
                    article: articles[index],
                    accentColor: color,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ArticleDetailScreen(articleId: articles[index].id)),
                    ),
                  ),
                  childCount: articles.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _categoryIcon(String slug) {
    const map = {
      'technology': Icons.computer_rounded,
      'business': Icons.business_center_rounded,
      'health': Icons.favorite_rounded,
      'travel': Icons.flight_rounded,
      'lifestyle': Icons.spa_rounded,
      'sports': Icons.sports_soccer_rounded,
      'entertainment': Icons.movie_rounded,
      'fashion': Icons.checkroom_rounded,
      'food': Icons.restaurant_rounded,
      'education': Icons.school_rounded,
      'science': Icons.science_rounded,
    };
    return map[slug] ?? Icons.article_rounded;
  }
}

// ─── Sort Chip ──────────────────────────────────────────────────────────────
class _SortChip extends StatelessWidget {
  final String label, value, current;
  final Color color;
  final ValueChanged<String> onTap;

  const _SortChip({
    required this.label,
    required this.value,
    required this.current,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == current;
    return GestureDetector(
      onTap: () => onTap(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey.shade600,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ─── Article List Card ───────────────────────────────────────────────────────
class _ArticleListCard extends StatelessWidget {
  final ArticleModel article;
  final Color accentColor;
  final VoidCallback onTap;

  const _ArticleListCard({required this.article, required this.accentColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: article.imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 180,
                  color: accentColor.withOpacity(0.15),
                  child: Center(child: CircularProgressIndicator(color: accentColor, strokeWidth: 2)),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: 180,
                  color: accentColor.withOpacity(0.15),
                  child: Icon(Icons.image_outlined, size: 40, color: accentColor.withOpacity(0.5)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tags row
                  if (article.tags.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      children: article.tags.take(3).map((t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(t, style: TextStyle(fontSize: 10, color: accentColor, fontWeight: FontWeight.w600)),
                      )).toList(),
                    ),
                  const SizedBox(height: 10),
                  // Title
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Description
                  Text(
                    article.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: isDark ? Colors.white60 : Colors.grey.shade600, height: 1.5),
                  ),
                  const SizedBox(height: 14),
                  // Footer
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: accentColor.withOpacity(0.2),
                        child: Text(
                          article.authorName.isNotEmpty ? article.authorName[0] : '?',
                          style: TextStyle(fontSize: 10, color: accentColor, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          article.authorName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : const Color(0xFF374151)),
                        ),
                      ),
                      Icon(Icons.access_time_rounded, size: 12, color: Colors.grey.shade400),
                      const SizedBox(width: 4),
                      Text('${article.readTime} min', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                      const SizedBox(width: 12),
                      Icon(Icons.favorite_outline_rounded, size: 12, color: Colors.grey.shade400),
                      const SizedBox(width: 4),
                      Text('${article.likesCount}', style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
