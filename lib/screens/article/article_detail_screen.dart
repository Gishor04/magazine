import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/article_model.dart';
import '../../models/comment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/article_provider.dart';
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class ArticleDetailScreen extends StatefulWidget {
  final String articleId;
  const ArticleDetailScreen({super.key, required this.articleId});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  ArticleModel? _article;
  bool _loading = true;
  bool _liked = false;
  bool _bookmarked = false;
  int _likesCount = 0;
  List<CommentModel> _comments = [];
  bool _commentsLoading = false;
  final _commentCtrl = TextEditingController();
  bool _submittingComment = false;

  @override
  void initState() {
    super.initState();
    _loadArticle();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadArticle() async {
    final provider = context.read<ArticleProvider>();
    final auth = context.read<AuthProvider>();

    final article = await provider.getArticle(widget.articleId);
    if (article != null) {
      setState(() {
        _article = article;
        _loading = false;
        _likesCount = article.likesCount;
        _bookmarked = auth.isBookmarked(article.id);
      });
      provider.recordView(article.id);
      _loadComments();

      // Add to reading history
      if (auth.isAuthenticated) {
        await ApiService.post(ApiConstants.readingHistory, {'articleId': article.id});
      }
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadComments() async {
    setState(() => _commentsLoading = true);
    final raw = await context.read<ArticleProvider>().getComments(widget.articleId);
    setState(() {
      _comments = raw.map((c) => CommentModel.fromJson(c)).toList();
      _commentsLoading = false;
    });
  }

  Future<void> _toggleLike() async {
    if (!context.read<AuthProvider>().isAuthenticated) {
      _showAuthSnack();
      return;
    }
    setState(() {
      _liked = !_liked;
      _likesCount += _liked ? 1 : -1;
    });
    await context.read<ArticleProvider>().toggleLike(widget.articleId);
  }

  Future<void> _toggleBookmark() async {
    if (!context.read<AuthProvider>().isAuthenticated) {
      _showAuthSnack();
      return;
    }
    setState(() => _bookmarked = !_bookmarked);
    final res = await context.read<ArticleProvider>().toggleBookmark(widget.articleId);
    if (res['success'] != true) setState(() => _bookmarked = !_bookmarked);
  }

  Future<void> _submitComment() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) { _showAuthSnack(); return; }
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;

    setState(() => _submittingComment = true);
    final res = await context.read<ArticleProvider>().addComment(widget.articleId, text);
    setState(() => _submittingComment = false);

    if (res['success'] == true) {
      _commentCtrl.clear();
      _loadComments();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Failed to post comment')));
    }
  }

  void _showAuthSnack() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please sign in to continue'), duration: Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_loading) return Scaffold(body: Center(child: CircularProgressIndicator(color: cs.primary)));
    if (_article == null) return Scaffold(body: Center(child: Text('Article not found', style: TextStyle(color: cs.onSurface))));

    return Scaffold(
      backgroundColor: cs.surfaceContainerHighest,
      body: CustomScrollView(
        slivers: [
          // App bar with image
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: cs.surface,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                child: IconButton(
                  icon: const Icon(Icons.share_rounded, color: Colors.white, size: 20),
                  onPressed: () => Share.share('${_article!.title}\n\nRead more on The Magazine'),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _article!.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: _article!.imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(color: const Color(0xFF1E293B), child: const Icon(Icons.image_not_supported, color: Colors.white30, size: 60)),
                    )
                  : Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
                      ),
                      child: const Icon(Icons.newspaper_rounded, color: Colors.white30, size: 80),
                    ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Container(
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category & Breaking badge
                  Row(
                    children: [
                      if (_article!.categoryName.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: cs.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(_article!.categoryName.toUpperCase(), style: TextStyle(color: cs.primary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                        ),
                      if (_article!.isBreaking) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                          child: const Text('BREAKING', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(_article!.title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: cs.onSurface, height: 1.3)),
                  const SizedBox(height: 12),

                  // Meta
                  Row(
                    children: [
                      CircleAvatar(radius: 16, backgroundColor: cs.primary.withOpacity(0.15), child: Text(_article!.authorName[0].toUpperCase(), style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700))),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_article!.authorName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurface)),
                            Text(timeago.format(_article!.displayDate), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5))),
                          ],
                        ),
                      ),
                      Icon(Icons.access_time_rounded, size: 14, color: cs.onSurface.withOpacity(0.5)),
                      const SizedBox(width: 4),
                      Text('${_article!.readTime} min read', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Stats row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Stat(icon: Icons.remove_red_eye_outlined, value: _formatNum(_article!.views), label: 'Views'),
                        _StatDivider(),
                        _Stat(icon: Icons.favorite_rounded, value: _formatNum(_likesCount), label: 'Likes'),
                        _StatDivider(),
                        _Stat(icon: Icons.comment_outlined, value: _formatNum(_comments.length), label: 'Comments'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Description
                  Text(_article!.description, style: TextStyle(fontSize: 16, color: cs.onSurface.withOpacity(0.8), height: 1.6, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 20),

                  // Content
                  if (_article!.content.isNotEmpty) ...[
                    _buildContent(_article!.content, cs),
                    const SizedBox(height: 24),
                  ],

                  // Tags
                  if (_article!.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _article!.tags.map((t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: cs.outline.withOpacity(0.3)),
                        ),
                        child: Text('#$t', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.7))),
                      )).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: _liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          label: '$_likesCount Likes',
                          color: _liked ? Colors.red : cs.onSurface.withOpacity(0.6),
                          onTap: _toggleLike,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: _bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                          label: _bookmarked ? 'Saved' : 'Save',
                          color: _bookmarked ? cs.primary : cs.onSurface.withOpacity(0.6),
                          onTap: _toggleBookmark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.share_rounded,
                          label: 'Share',
                          color: cs.onSurface.withOpacity(0.6),
                          onTap: () => Share.share(_article!.title),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  const Divider(),
                  const SizedBox(height: 20),

                  // Comments
                  Row(
                    children: [
                      Container(width: 4, height: 20, decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(width: 10),
                      Text('Comments (${_comments.length})', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.onSurface)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Comment input
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: cs.primary.withOpacity(0.15),
                        child: Icon(Icons.person_rounded, color: cs.primary, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          maxLines: null,
                          decoration: InputDecoration(
                            hintText: 'Add a comment...',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: cs.outline.withOpacity(0.3))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: cs.outline.withOpacity(0.3))),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _submittingComment ? null : _submitComment,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                          child: _submittingComment
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Comments list
                  if (_commentsLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_comments.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(Icons.chat_bubble_outline_rounded, size: 48, color: cs.onSurface.withOpacity(0.3)),
                            const SizedBox(height: 12),
                            Text('No comments yet', style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                            const SizedBox(height: 4),
                            Text('Be the first to comment!', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.4))),
                          ],
                        ),
                      ),
                    )
                  else
                    ...(_comments.map((c) => _CommentTile(comment: c)).toList()),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(String content, ColorScheme cs) {
    // Strip HTML tags for display (basic)
    final text = content.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&quot;', '"').replaceAll('&amp;', '&').replaceAll('&lt;', '<').replaceAll('&gt;', '>');
    return Text(text, style: TextStyle(fontSize: 15, color: cs.onSurface.withOpacity(0.85), height: 1.7));
  }

  String _formatNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _Stat({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Icon(icon, size: 20, color: cs.primary),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: cs.onSurface)),
        Text(label, style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5))),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 40, color: Theme.of(context).colorScheme.outline.withOpacity(0.2));
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outline.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final CommentModel comment;
  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          comment.author.avatarUrl.isNotEmpty
              ? CircleAvatar(radius: 18, backgroundImage: NetworkImage(comment.author.avatarUrl))
              : CircleAvatar(
                  radius: 18,
                  backgroundColor: cs.primary.withOpacity(0.15),
                  child: Text(comment.author.username[0].toUpperCase(), style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
                ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(comment.author.username, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
                      if (comment.createdAt != null)
                        Text(timeago.format(comment.createdAt!), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.45))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(comment.content, style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.8), height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
