import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/article_model.dart';
import '../theme/app_theme.dart';

class ArticleCard extends StatelessWidget {
  final ArticleModel article;
  final VoidCallback? onTap;
  final bool compact;

  const ArticleCard({super.key, required this.article, this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: cardDecoration(context),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            AspectRatio(
              aspectRatio: compact ? 16 / 9 : 3 / 2,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  article.imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: article.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: isDark ? AppColors.cardDark : const Color(0xFFF1F5F9),
                            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                          errorWidget: (_, __, ___) => _ImagePlaceholder(category: article.categorySlug),
                        )
                      : _ImagePlaceholder(category: article.categorySlug),
                  // Category badge
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _CategoryBadge(name: article.categoryName),
                  ),
                  if (article.isBreaking)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('BREAKING', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                      ),
                    ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    maxLines: compact ? 2 : 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: compact ? 14 : 16,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                      height: 1.35,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 6),
                    Text(
                      article.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.6), height: 1.4),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 12, color: cs.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 4),
                      Text(
                        '${article.readTime} min read',
                        style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5)),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.remove_red_eye_outlined, size: 12, color: cs.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 4),
                      Text(
                        _formatViews(article.views),
                        style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5)),
                      ),
                      const Spacer(),
                      Text(
                        timeago.format(article.displayDate),
                        style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.45)),
                      ),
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

  String _formatViews(int views) {
    if (views >= 1000000) return '${(views / 1000000).toStringAsFixed(1)}M';
    if (views >= 1000) return '${(views / 1000).toStringAsFixed(1)}K';
    return views.toString();
  }
}

class FeaturedArticleCard extends StatelessWidget {
  final ArticleModel article;
  final VoidCallback? onTap;

  const FeaturedArticleCard({super.key, required this.article, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 320,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            article.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: article.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(color: const Color(0xFF1E293B)),
                    errorWidget: (_, __, ___) => Container(
                      color: const Color(0xFF1E293B),
                      child: const Icon(Icons.newspaper_rounded, size: 60, color: Colors.white30),
                    ),
                  )
                : Container(color: const Color(0xFF1E293B)),
            // Gradient overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
            // Content
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _CategoryBadge(name: article.categoryName),
                        if (article.isBreaking) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('BREAKING', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      article.title,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, height: 1.3),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded, size: 13, color: Colors.white70),
                        const SizedBox(width: 4),
                        Text('${article.readTime} min read', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        const SizedBox(width: 12),
                        const Icon(Icons.remove_red_eye_outlined, size: 13, color: Colors.white70),
                        const SizedBox(width: 4),
                        Text('${_formatViews(article.views)} views', style: const TextStyle(color: Colors.white70, fontSize: 12)),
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

  String _formatViews(int v) {
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toString();
  }
}

class HorizontalArticleCard extends StatelessWidget {
  final ArticleModel article;
  final VoidCallback? onTap;

  const HorizontalArticleCard({super.key, required this.article, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: cardDecoration(context),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 90,
                height: 75,
                child: article.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: article.imageUrl,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _ImagePlaceholder(category: article.categorySlug),
                      )
                    : _ImagePlaceholder(category: article.categorySlug),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CategoryBadge(name: article.categoryName, small: true),
                  const SizedBox(height: 6),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface, height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 11, color: cs.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 3),
                      Text('${article.readTime}m', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5))),
                      const SizedBox(width: 8),
                      Icon(Icons.favorite_border_rounded, size: 11, color: cs.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 3),
                      Text('${article.likesCount}', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5))),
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

class _CategoryBadge extends StatelessWidget {
  final String name;
  final bool small;

  const _CategoryBadge({required this.name, this.small = false});

  @override
  Widget build(BuildContext context) {
    if (name.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 6 : 10, vertical: small ? 3 : 5),
      decoration: BoxDecoration(
        color: _categoryColor(name).withOpacity(0.9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        name.toUpperCase(),
        style: TextStyle(
          color: Colors.white,
          fontSize: small ? 9 : 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Color _categoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'sports': return const Color(0xFF3B82F6);
      case 'education': return const Color(0xFF10B981);
      case 'politics': return const Color(0xFFEF4444);
      case 'crime': return const Color(0xFF8B5CF6);
      case 'technology': return const Color(0xFFF59E0B);
      case 'health': return const Color(0xFFEC4899);
      case 'business': return const Color(0xFF14B8A6);
      case 'entertainment': return const Color(0xFFF97316);
      default: return const Color(0xFF4F46E5);
    }
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final String category;
  const _ImagePlaceholder({this.category = ''});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E293B),
      child: Center(child: Icon(Icons.newspaper_rounded, color: Colors.white30, size: 32)),
    );
  }
}

class SkeletonCard extends StatefulWidget {
  final bool horizontal;
  const SkeletonCard({super.key, this.horizontal = false});

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 0.7).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) {
        final color = base.withOpacity(_anim.value);
        return widget.horizontal ? _buildHorizontal(color) : _buildVertical(color);
      },
    );
  }

  Widget _buildVertical(Color color) {
    return Container(
      decoration: cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 160, color: color),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 14, width: 80, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 8),
                Container(height: 16, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 4),
                Container(height: 16, width: 200, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 8),
                Container(height: 12, width: 120, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontal(Color color) {
    return Container(
      decoration: cardDecoration(context),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(width: 90, height: 75, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 12, width: 60, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 6),
                Container(height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
                const SizedBox(height: 4),
                Container(height: 14, width: 150, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
