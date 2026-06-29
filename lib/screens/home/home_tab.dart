import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/article_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/article_model.dart';
import '../../models/category_model.dart';
import '../../data/sample_data.dart';
import '../../widgets/article_card.dart';
import '../article/article_detail_screen.dart';
import '../article/category_articles_screen.dart';
import '../user/notifications_screen.dart';
import '../user/search_screen.dart';

void _openArticle(BuildContext context, ArticleModel article) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => ArticleDetailScreen(articleId: article.id)),
  );
}

// ── Colors ──────────────────────────────────────────────────────────────
const _kPrimary = Color(0xFF4F46E5);
const _kAccent = Color(0xFF7C3AED);
const _kGold = Color(0xFFF59E0B);
const _kRed = Color(0xFFEF4444);

Color _categoryColor(String slug) {
  switch (slug.toLowerCase()) {
    case 'technology': return const Color(0xFFF59E0B);
    case 'business': return const Color(0xFF14B8A6);
    case 'health': return const Color(0xFFEC4899);
    case 'travel': return const Color(0xFF3B82F6);
    case 'lifestyle': return const Color(0xFF8B5CF6);
    case 'sports': return const Color(0xFF10B981);
    case 'entertainment': return const Color(0xFFF97316);
    case 'fashion': return const Color(0xFFEF4444);
    case 'food': return const Color(0xFFD97706);
    case 'education': return const Color(0xFF06B6D4);
    case 'politics': return const Color(0xFFDC2626);
    case 'crime': return const Color(0xFF7C3AED);
    default: return _kPrimary;
  }
}

IconData _categoryIcon(String slug) {
  switch (slug.toLowerCase()) {
    case 'technology': return Icons.computer_rounded;
    case 'business': return Icons.trending_up_rounded;
    case 'health': return Icons.favorite_rounded;
    case 'travel': return Icons.flight_rounded;
    case 'lifestyle': return Icons.spa_rounded;
    case 'sports': return Icons.sports_soccer_rounded;
    case 'entertainment': return Icons.movie_rounded;
    case 'fashion': return Icons.checkroom_rounded;
    case 'food': return Icons.restaurant_rounded;
    case 'education': return Icons.school_rounded;
    case 'politics': return Icons.gavel_rounded;
    case 'crime': return Icons.security_rounded;
    default: return Icons.article_rounded;
  }
}

// ════════════════════════════════════════════════════════════════════════
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});
  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final _heroCtrl = PageController();
  final _scrollCtrl = ScrollController();
  bool _heroTimerActive = true;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _scheduleHeroAdvance();
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    _scrollCtrl.dispose();
    _heroTimerActive = false;
    super.dispose();
  }

  void _scheduleHeroAdvance() {
    Future.delayed(const Duration(seconds: 5), () {
      if (!_heroTimerActive || !mounted) return;
      final provider = context.read<ArticleProvider>();
      if (_heroCtrl.hasClients && provider.featured.isNotEmpty) {
        final next = (_heroCtrl.page!.round() + 1) % provider.featured.length;
        _heroCtrl.animateToPage(next, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
      }
      _scheduleHeroAdvance();
    });
  }

  void _onScroll() {
    final provider = context.read<ArticleProvider>();
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200 &&
        !provider.loading &&
        provider.hasMore) {
      provider.loadArticles();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<ArticleProvider>();

    return Scaffold(
      backgroundColor: cs.surfaceContainerHighest,
      body: RefreshIndicator(
        color: _kPrimary,
        onRefresh: () => context.read<ArticleProvider>().loadHomeData(),
        child: CustomScrollView(
          controller: _scrollCtrl,
          slivers: [
            _buildAppBar(context),
            if (provider.breaking.isNotEmpty)
              SliverToBoxAdapter(child: _BreakingTicker(articles: provider.breaking)),
            SliverToBoxAdapter(child: _HeroBanner(ctrl: _heroCtrl, articles: provider.featured)),
            SliverToBoxAdapter(child: _CategoryFilter(categories: provider.categories)),
            if (provider.trending.isNotEmpty)
              SliverToBoxAdapter(child: _TrendingSection(articles: provider.trending)),
            if (provider.editorsPicks.isNotEmpty)
              SliverToBoxAdapter(child: _EditorsPicksSection(articles: provider.editorsPicks)),
            SliverToBoxAdapter(child: _PopularCategoriesSection(categories: provider.categories)),
            if (provider.mostRead.isNotEmpty)
              SliverToBoxAdapter(child: _MostReadSection(articles: provider.mostRead)),
            SliverToBoxAdapter(child: _FeaturedAuthorsSection()),
            SliverToBoxAdapter(child: _LatestArticlesHeader()),
            _LatestArticlesGrid(articles: provider.articles, loading: provider.loading),
            SliverToBoxAdapter(child: _NewsletterSection()),
            SliverToBoxAdapter(child: _TestimonialsSection()),
            SliverToBoxAdapter(child: _FooterSection()),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = context.watch<ThemeProvider>();
    return SliverAppBar(
      floating: true,
      snap: true,
      pinned: false,
      backgroundColor: cs.surface,
      elevation: 0,
      toolbarHeight: 64,
      title: Row(
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_kPrimary, _kAccent]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.newspaper_rounded, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Text('THE MAGAZINE',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2, color: cs.onSurface)),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded, size: 22),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
        ),
        IconButton(
          icon: Icon(theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 22),
          onPressed: () => context.read<ThemeProvider>().toggleTheme(),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined, size: 22),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

// ── Breaking News Ticker ─────────────────────────────────────────────────
class _BreakingTicker extends StatefulWidget {
  final List<ArticleModel> articles;
  const _BreakingTicker({required this.articles});
  @override
  State<_BreakingTicker> createState() => _BreakingTickerState();
}

class _BreakingTickerState extends State<_BreakingTicker> with TickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  int _idx = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    _ctrl.forward();
    _cycle();
  }

  void _cycle() {
    Future.delayed(const Duration(seconds: 4), () {
      if (!mounted) return;
      _ctrl.reverse().then((_) {
        if (!mounted) return;
        setState(() => _idx = (_idx + 1) % widget.articles.length);
        _ctrl.forward();
        _cycle();
      });
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openArticle(context, widget.articles[_idx]),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFDC2626), Color(0xFF991B1B)]),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: const Text('BREAKING', style: TextStyle(color: _kRed, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.circle, size: 6, color: Colors.white54),
            const SizedBox(width: 10),
            Expanded(
              child: FadeTransition(
                opacity: _fade,
                child: Text(
                  widget.articles[_idx].title,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 18),
          ],
        ),
      ),
    );
  }
}

// ── Hero Banner ──────────────────────────────────────────────────────────
class _HeroBanner extends StatelessWidget {
  final PageController ctrl;
  final List<ArticleModel> articles;
  const _HeroBanner({required this.ctrl, required this.articles});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (articles.isEmpty) return _buildSkeleton(cs);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Featured Stories', icon: Icons.star_rounded, color: _kGold),
          const SizedBox(height: 14),
          SizedBox(
            height: 360,
            child: PageView.builder(
              controller: ctrl,
              itemCount: articles.length,
              itemBuilder: (_, i) => _HeroCard(article: articles[i]),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: SmoothPageIndicator(
              controller: ctrl,
              count: articles.length,
              effect: WormEffect(
                dotHeight: 7, dotWidth: 7,
                activeDotColor: _kPrimary,
                dotColor: cs.onSurface.withOpacity(0.2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton(ColorScheme cs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: _SkeletonBox(height: 360, radius: 20),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final ArticleModel article;
  const _HeroCard({required this.article});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openArticle(context, article),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            article.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: article.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [_categoryColor(article.categorySlug).withOpacity(0.3), const Color(0xFF1E293B)],
                        ),
                      ),
                    ),
                    errorWidget: (_, __, ___) => _HeroPlaceholder(slug: article.categorySlug),
                  )
                : _HeroPlaceholder(slug: article.categorySlug),

            // Gradient overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                  stops: const [0.25, 1.0],
                ),
              ),
            ),

            // Category & Breaking tags — top left
            Positioned(
              top: 16, left: 16,
              child: Row(
                children: [
                  _GlassBadge(label: article.categoryName, color: _categoryColor(article.categorySlug)),
                  if (article.isBreaking) ...[
                    const SizedBox(width: 8),
                    _GlassBadge(label: 'BREAKING', color: _kRed),
                  ],
                  if (article.isTrending) ...[
                    const SizedBox(width: 8),
                    _GlassBadge(label: '🔥 HOT', color: Colors.orange.shade700),
                  ],
                ],
              ),
            ),

            // Content — bottom
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      article.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.3),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 12,
                          backgroundColor: _categoryColor(article.categorySlug),
                          child: Text(article.authorName[0], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 8),
                        Text(article.authorName, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 12),
                        const Icon(Icons.access_time_rounded, size: 12, color: Colors.white54),
                        const SizedBox(width: 4),
                        Text('${article.readTime} min read', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                        const Spacer(),
                        const Icon(Icons.remove_red_eye_outlined, size: 12, color: Colors.white54),
                        const SizedBox(width: 4),
                        Text(_fmt(article.views), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toString();
  }
}

class _HeroPlaceholder extends StatelessWidget {
  final String slug;
  const _HeroPlaceholder({required this.slug});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [_categoryColor(slug).withOpacity(0.7), const Color(0xFF0F172A)],
        ),
      ),
      child: Center(child: Icon(_categoryIcon(slug), size: 80, color: Colors.white24)),
    );
  }
}

class _GlassBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _GlassBadge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withOpacity(0.9), borderRadius: BorderRadius.circular(6)),
      child: Text(label.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
    );
  }
}

// ── Category Filter ──────────────────────────────────────────────────────
class _CategoryFilter extends StatefulWidget {
  final List<CategoryModel> categories;
  const _CategoryFilter({required this.categories});
  @override
  State<_CategoryFilter> createState() => _CategoryFilterState();
}

class _CategoryFilterState extends State<_CategoryFilter> {
  String _selected = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.read<ArticleProvider>();
    final all = [
      const CategoryModel(id: '', name: 'All', slug: '', description: '', color: '#4F46E5'),
      ...widget.categories,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Browse by Category', icon: Icons.apps_rounded, color: _kPrimary),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: all.length,
              padding: const EdgeInsets.only(right: 16),
              itemBuilder: (_, i) {
                final cat = all[i];
                final sel = _selected == cat.slug;
                final color = _categoryColor(cat.slug.isEmpty ? '' : cat.slug);
                return GestureDetector(
                  onTap: () {
                    if (cat.slug.isEmpty) {
                      // "All" chip — just reset filter in home page
                      setState(() => _selected = '');
                      provider.setCategory('');
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CategoryArticlesScreen(category: cat)),
                      );
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? color : cs.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: sel ? color : cs.outline.withOpacity(0.3), width: sel ? 0 : 1),
                      boxShadow: sel ? [BoxShadow(color: color.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 3))] : [],
                    ),
                    child: Text(
                      cat.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                        color: sel ? Colors.white : cs.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Trending Section ─────────────────────────────────────────────────────
class _TrendingSection extends StatelessWidget {
  final List<ArticleModel> articles;
  const _TrendingSection({required this.articles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SectionHeader(title: 'Trending Now', icon: Icons.local_fire_department_rounded, color: Colors.orange),
                Icon(Icons.trending_up_rounded, color: Colors.orange, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 250,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
              itemCount: articles.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(right: 14),
                child: SizedBox(
                  width: 200,
                  child: _TrendingCard(article: articles[i], rank: i + 1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendingCard extends StatelessWidget {
  final ArticleModel article;
  final int rank;
  const _TrendingCard({required this.article, required this.rank});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _categoryColor(article.categorySlug);
    return GestureDetector(
      onTap: () => _openArticle(context, article),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: article.imageUrl.isNotEmpty
                      ? CachedNetworkImage(imageUrl: article.imageUrl, fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => _HeroPlaceholder(slug: article.categorySlug))
                      : _HeroPlaceholder(slug: article.categorySlug),
                ),
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                    alignment: Alignment.center,
                    child: Text('$rank', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GlassBadge(label: article.categoryName, color: color),
                  const SizedBox(height: 8),
                  Text(article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface, height: 1.3)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 3),
                      Text('${article.readTime}m', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
                      const Spacer(),
                      Icon(Icons.favorite_rounded, size: 11, color: Colors.red.withOpacity(0.7)),
                      const SizedBox(width: 3),
                      Text('${article.likesCount}', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5))),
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

// ── Editor's Picks ───────────────────────────────────────────────────────
class _EditorsPicksSection extends StatelessWidget {
  final List<ArticleModel> articles;
  const _EditorsPicksSection({required this.articles});

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: "Editor's Picks", icon: Icons.workspace_premium_rounded, color: _kGold),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFFF8F7FF), const Color(0xFFEEF2FF)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _kPrimary.withOpacity(0.15)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: articles.take(4).toList().asMap().entries.map((e) {
                final i = e.key;
                final a = e.value;
                return Padding(
                  padding: EdgeInsets.only(bottom: i < 3 ? 12 : 0),
                  child: _EditorsPickRow(article: a, rank: i + 1),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorsPickRow extends StatelessWidget {
  final ArticleModel article;
  final int rank;
  const _EditorsPickRow({required this.article, required this.rank});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = _categoryColor(article.categorySlug);
    return GestureDetector(
      onTap: () => _openArticle(context, article),
      child: Row(
        children: [
          Container(
            width: 80, height: 70,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child: article.imageUrl.isNotEmpty
                ? CachedNetworkImage(imageUrl: article.imageUrl, fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _HeroPlaceholder(slug: article.categorySlug))
                : _HeroPlaceholder(slug: article.categorySlug),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: _kGold.withOpacity(0.15), borderRadius: BorderRadius.circular(4)),
                      child: Text('PICK #$rank', style: const TextStyle(color: _kGold, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text(article.categoryName.toUpperCase(), style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface, height: 1.3)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(article.authorName, style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5))),
                    const SizedBox(width: 8),
                    Icon(Icons.access_time_rounded, size: 10, color: cs.onSurface.withOpacity(0.4)),
                    const SizedBox(width: 2),
                    Text('${article.readTime}m', style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.4))),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: cs.onSurface.withOpacity(0.3), size: 18),
        ],
      ),
    );
  }
}

// ── Popular Categories ───────────────────────────────────────────────────
class _PopularCategoriesSection extends StatelessWidget {
  final List<CategoryModel> categories;
  const _PopularCategoriesSection({required this.categories});

  @override
  Widget build(BuildContext context) {
    final all = categories.isNotEmpty ? categories : SampleData.categories;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Popular Categories', icon: Icons.grid_view_rounded, color: _kAccent),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: all.length > 10 ? 10 : all.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.6,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (_, i) => _CategoryCard(category: all[i]),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  const _CategoryCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(category.slug);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CategoryArticlesScreen(category: category)),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [color.withOpacity(0.85), color.withOpacity(0.6)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -8, bottom: -8,
              child: Icon(_categoryIcon(category.slug), size: 52, color: Colors.white.withOpacity(0.15)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(10)),
                    child: Icon(_categoryIcon(category.slug), size: 18, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(category.name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                        Text('${category.articleCount} articles', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 11)),
                      ],
                    ),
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

// ── Most Read ────────────────────────────────────────────────────────────
class _MostReadSection extends StatelessWidget {
  final List<ArticleModel> articles;
  const _MostReadSection({required this.articles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Most Read', icon: Icons.leaderboard_rounded, color: Colors.orange),
          const SizedBox(height: 14),
          ...articles.take(5).toList().asMap().entries.map((e) {
            final a = e.value;
            final rank = e.key + 1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MostReadRow(article: a, rank: rank),
            );
          }),
        ],
      ),
    );
  }
}

class _MostReadRow extends StatelessWidget {
  final ArticleModel article;
  final int rank;
  const _MostReadRow({required this.article, required this.rank});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = _categoryColor(article.categorySlug);
    return GestureDetector(
      onTap: () => _openArticle(context, article),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            // Rank badge
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: rank <= 3 ? _kGold : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Text('$rank', style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w900,
                color: rank <= 3 ? Colors.white : cs.onSurface.withOpacity(0.4),
              )),
            ),
            const SizedBox(width: 12),
            // Thumbnail
            Container(
              width: 60, height: 50,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
              child: article.imageUrl.isNotEmpty
                  ? CachedNetworkImage(imageUrl: article.imageUrl, fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _HeroPlaceholder(slug: article.categorySlug))
                  : _HeroPlaceholder(slug: article.categorySlug),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.categoryName.toUpperCase(),
                      style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                  const SizedBox(height: 3),
                  Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface, height: 1.3)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.remove_red_eye_outlined, size: 11, color: cs.onSurface.withOpacity(0.45)),
                      const SizedBox(width: 3),
                      Text(_fmt(article.views), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.45))),
                      const SizedBox(width: 8),
                      Icon(Icons.access_time_rounded, size: 11, color: cs.onSurface.withOpacity(0.45)),
                      const SizedBox(width: 3),
                      Text('${article.readTime}m', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.45))),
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

  String _fmt(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toString();
  }
}

// ── Featured Authors ──────────────────────────────────────────────────────
class _FeaturedAuthorsSection extends StatelessWidget {
  const _FeaturedAuthorsSection();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'Featured Authors', icon: Icons.people_rounded, color: _kAccent),
          const SizedBox(height: 14),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: SampleData.featuredAuthors.length,
              itemBuilder: (_, i) {
                final author = SampleData.featuredAuthors[i];
                final color = Color(int.parse(author['color']!.replaceFirst('#', '0xFF')));
                return Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 56, height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft, end: Alignment.bottomRight,
                            colors: [color, color.withOpacity(0.6)],
                          ),
                          border: Border.all(color: color.withOpacity(0.4), width: 2),
                        ),
                        alignment: Alignment.center,
                        child: Text(author['avatar']!, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 6),
                      Text(author['name']!.split(' ')[0],
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurface),
                          overflow: TextOverflow.ellipsis),
                      Text(author['role']!.split(' ')[0],
                          style: TextStyle(fontSize: 9, color: cs.onSurface.withOpacity(0.5)),
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Latest Articles Header ───────────────────────────────────────────────
class _LatestArticlesHeader extends StatelessWidget {
  const _LatestArticlesHeader();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _SectionHeader(title: 'Latest Articles', icon: Icons.article_rounded, color: _kPrimary),
          _SortButton(),
        ],
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.sort_rounded, size: 20, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
      onSelected: (v) => context.read<ArticleProvider>().setSort(v),
      itemBuilder: (_) => const [
        PopupMenuItem(value: '-publishedAt', child: Text('Latest')),
        PopupMenuItem(value: '-views', child: Text('Most Viewed')),
        PopupMenuItem(value: '-likesCount', child: Text('Most Liked')),
      ],
    );
  }
}

// ── Latest Articles Grid ─────────────────────────────────────────────────
class _LatestArticlesGrid extends StatelessWidget {
  final List<ArticleModel> articles;
  final bool loading;
  const _LatestArticlesGrid({required this.articles, required this.loading});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w > 900 ? 4 : w > 600 ? 3 : 2;

    if (articles.isEmpty && loading) {
      return SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols, childAspectRatio: 0.72,
            crossAxisSpacing: 14, mainAxisSpacing: 14,
          ),
          delegate: SliverChildBuilderDelegate((_, __) => const SkeletonCard(), childCount: 6),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols, childAspectRatio: 0.72,
          crossAxisSpacing: 14, mainAxisSpacing: 14,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, i) {
            if (i >= articles.length) {
              return loading ? const SkeletonCard() : const SizedBox.shrink();
            }
            return AnimationConfiguration.staggeredGrid(
              position: i, columnCount: cols,
              duration: const Duration(milliseconds: 450),
              child: SlideAnimation(
                verticalOffset: 30,
                child: FadeInAnimation(
                  child: ArticleCard(
                    article: articles[i],
                    onTap: () => _openArticle(context, articles[i]),
                  ),
                ),
              ),
            );
          },
          childCount: articles.length + (loading ? 2 : 0),
        ),
      ),
    );
  }
}

// ── Newsletter Section ───────────────────────────────────────────────────
class _NewsletterSection extends StatefulWidget {
  const _NewsletterSection();
  @override
  State<_NewsletterSection> createState() => _NewsletterSectionState();
}

class _NewsletterSectionState extends State<_NewsletterSection> {
  final _ctrl = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [_kPrimary, _kAccent],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: _kPrimary.withOpacity(0.4), blurRadius: 24, offset: const Offset(0, 8))],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.mail_outline_rounded, color: Colors.white, size: 36),
            const SizedBox(height: 12),
            const Text('Stay in the Loop', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              'Get the week\'s most important stories delivered to your inbox every Sunday.',
              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            if (_submitted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('You\'re subscribed!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ],
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'your@email.com',
                        hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.18),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () { if (_ctrl.text.contains('@')) setState(() => _submitted = true); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: const Text('Subscribe', style: TextStyle(color: _kPrimary, fontWeight: FontWeight.w800, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            Text('No spam, ever. Unsubscribe in one click.',
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

// ── Testimonials ─────────────────────────────────────────────────────────
class _TestimonialsSection extends StatelessWidget {
  const _TestimonialsSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(title: 'What Readers Say', icon: Icons.format_quote_rounded, color: _kGold),
          const SizedBox(height: 14),
          ...SampleData.testimonials.map((t) => _TestimonialCard(data: t)).toList(),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final Map<String, String> data;
  const _TestimonialCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kGold.withOpacity(0.25)),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote_rounded, color: _kGold.withOpacity(0.5), size: 28),
          const SizedBox(height: 8),
          Text(data['quote']!, style: TextStyle(fontSize: 14, color: cs.onSurface.withOpacity(0.85), height: 1.6, fontStyle: FontStyle.italic)),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: _kPrimary.withOpacity(0.15),
                child: Text(data['author']![0], style: TextStyle(color: _kPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['author']!, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
                  Text(data['role']!, style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5))),
                ],
              ),
              const Spacer(),
              Row(
                children: List.generate(5, (_) => const Icon(Icons.star_rounded, color: _kGold, size: 14)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Footer ────────────────────────────────────────────────────────────────
class _FooterSection extends StatelessWidget {
  const _FooterSection();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(top: 36),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFF0F172A),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_kPrimary, _kAccent]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.newspaper_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('THE MAGAZINE', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  Text('Your World, Your Stories', style: TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Premium editorial content across technology, business, health, travel, and culture. Written by experts, curated for curious minds.',
            style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.6),
          ),
          const SizedBox(height: 28),
          const Divider(color: Colors.white12),
          const SizedBox(height: 24),

          // Links grid
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _FooterColumn(title: 'Categories', links: const ['Technology', 'Business', 'Health', 'Travel', 'Lifestyle']),
              const SizedBox(width: 40),
              _FooterColumn(title: 'Company', links: const ['About Us', 'Contact', 'Advertise', 'Careers', 'Privacy']),
            ],
          ),
          const SizedBox(height: 28),
          const Divider(color: Colors.white12),
          const SizedBox(height: 20),

          // Social icons
          Row(
            children: [
              const Text('Follow us:', style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(width: 14),
              ...[Icons.facebook, Icons.camera_alt_outlined, Icons.alternate_email, Icons.play_circle_outline_rounded]
                  .map((icon) => Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Icon(icon, color: Colors.white54, size: 18),
                      )),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '© 2026 The Magazine. All rights reserved.',
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<String> links;
  const _FooterColumn({required this.title, required this.links});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
        const SizedBox(height: 12),
        ...links.map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            )),
      ],
    );
  }
}

// ── Shared Utilities ─────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  const _SectionHeader({required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4, height: 20,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
      ],
    );
  }
}

class _SkeletonBox extends StatefulWidget {
  final double height;
  final double radius;
  const _SkeletonBox({required this.height, this.radius = 12});
  @override
  State<_SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<_SkeletonBox> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 0.6).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)).withOpacity(_anim.value),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}
