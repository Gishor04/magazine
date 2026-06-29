import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminArticlesScreen extends StatefulWidget {
  const AdminArticlesScreen({super.key});

  @override
  State<AdminArticlesScreen> createState() => _AdminArticlesScreenState();
}

class _AdminArticlesScreenState extends State<AdminArticlesScreen> {
  List<Map<String, dynamic>> _articles = [];
  bool _loading = true;
  String _search = '';
  String _statusFilter = '';
  int _page = 1;
  int _total = 0;
  List<Map<String, dynamic>> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final res = await ApiService.get(ApiConstants.categories, auth: false);
    if (res['success'] == true && mounted) {
      setState(() => _categories = List<Map<String, dynamic>>.from(res['categories'] ?? []));
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    String url = '${ApiConstants.adminArticles}?page=$_page&limit=20';
    if (_search.isNotEmpty) url += '&search=${Uri.encodeComponent(_search)}';
    if (_statusFilter.isNotEmpty) url += '&status=$_statusFilter';

    final res = await ApiService.get(url);
    if (mounted) {
      setState(() {
        _loading = false;
        if (res['success'] == true) {
          _articles = List<Map<String, dynamic>>.from(res['articles'] ?? []);
          _total = res['total'] ?? 0;
        }
      });
    }
  }

  Future<void> _togglePublish(String id, String currentStatus) async {
    final action = currentStatus == 'published' ? 'unpublish' : 'publish';
    final res = await ApiService.put('${ApiConstants.adminArticles}/$id/$action', {});
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Article ${action}ed'))); }
  }

  Future<void> _toggleFeatured(String id, bool current) async {
    final res = await ApiService.put('${ApiConstants.adminArticles}/$id/feature', {'isFeatured': !current});
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(current ? 'Removed from featured' : 'Added to featured'))); }
  }

  Future<void> _delete(String id, String title) async {
    final confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Delete Article'),
      content: Text('Delete "$title"? This cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
      ],
    ));
    if (confirm != true) return;
    final res = await ApiService.delete('${ApiConstants.articles}/$id');
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Article deleted'))); }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          color: cs.surface,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(hintText: 'Search articles...', prefixIcon: Icon(Icons.search_rounded, size: 18), contentPadding: EdgeInsets.symmetric(vertical: 10)),
                      onChanged: (v) { setState(() { _search = v; _page = 1; }); Future.delayed(const Duration(milliseconds: 500), _load); },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('New Article'),
                    onPressed: () => _showArticleForm(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final s in ['', 'published', 'draft', 'archived']) ...[
                    if (s != '') const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () { setState(() { _statusFilter = s; _page = 1; }); _load(); },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _statusFilter == s ? cs.primary.withOpacity(0.12) : cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _statusFilter == s ? cs.primary : cs.outline.withOpacity(0.3)),
                        ),
                        child: Text(s.isEmpty ? 'All' : s[0].toUpperCase() + s.substring(1), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusFilter == s ? cs.primary : cs.onSurface.withOpacity(0.6))),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Container(
          color: cs.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(children: [Text('$_total articles found', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5)))]),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _articles.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.article_outlined, size: 60, color: cs.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No articles found', style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                    ]))
                  : ListView.separated(
                      itemCount: _articles.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final a = _articles[i];
                        final isPublished = a['status'] == 'published';
                        final isFeatured = a['isFeatured'] == true;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: (a['featuredImage'] ?? '').isNotEmpty
                                ? Image.network(
                                    (a['featuredImage'] as String).startsWith('http') ? a['featuredImage'] : 'http://localhost:3000${a['featuredImage']}',
                                    width: 64, height: 56, fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(width: 64, height: 56, color: cs.surfaceContainerHighest, child: const Icon(Icons.image_not_supported_outlined, size: 24)),
                                  )
                                : Container(width: 64, height: 56, color: cs.surfaceContainerHighest, child: Icon(Icons.article_rounded, color: cs.onSurface.withOpacity(0.3))),
                          ),
                          title: Text(a['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13), maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _StatusBadge(status: a['status'] ?? 'draft'),
                                  if (isFeatured) ...[
                                    const SizedBox(width: 6),
                                    Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.amber.withOpacity(0.15), borderRadius: BorderRadius.circular(4)), child: const Text('FEATURED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.amber))),
                                  ],
                                  const SizedBox(width: 8),
                                  if (a['categoryName'] != null && (a['categoryName'] as String).isNotEmpty)
                                    Text(a['categoryName'], style: TextStyle(fontSize: 11, color: cs.primary)),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.remove_red_eye_outlined, size: 11, color: cs.onSurface.withOpacity(0.4)),
                                  const SizedBox(width: 3),
                                  Text('${a['views'] ?? 0}', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                                  const SizedBox(width: 8),
                                  if (a['createdAt'] != null)
                                    Text(timeago.format(DateTime.parse(a['createdAt'])), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                                ],
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            icon: Icon(Icons.more_vert_rounded, size: 18, color: cs.onSurface.withOpacity(0.5)),
                            onSelected: (action) {
                              if (action == 'publish') _togglePublish(a['_id'], a['status']);
                              else if (action == 'feature') _toggleFeatured(a['_id'], isFeatured);
                              else if (action == 'delete') _delete(a['_id'], a['title']);
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(value: 'publish', child: Row(children: [
                                Icon(isPublished ? Icons.unpublished_rounded : Icons.publish_rounded, size: 16, color: isPublished ? Colors.orange : Colors.green),
                                const SizedBox(width: 8),
                                Text(isPublished ? 'Unpublish' : 'Publish'),
                              ])),
                              PopupMenuItem(value: 'feature', child: Row(children: [
                                Icon(isFeatured ? Icons.star_border_rounded : Icons.star_rounded, size: 16, color: Colors.amber),
                                const SizedBox(width: 8),
                                Text(isFeatured ? 'Remove Featured' : 'Set Featured'),
                              ])),
                              const PopupMenuItem(value: 'delete', child: Row(children: [
                                Icon(Icons.delete_outline_rounded, size: 16, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete', style: TextStyle(color: Colors.red)),
                              ])),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  void _showArticleForm(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    final imageCtrl = TextEditingController();
    final tagsCtrl = TextEditingController();
    String selectedCatId = '';
    bool isFeatured = false;
    bool isTrending = false;
    bool isBreaking = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Create Article'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title *')),
                  const SizedBox(height: 10),
                  TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description *')),
                  const SizedBox(height: 10),
                  TextField(controller: contentCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Content')),
                  const SizedBox(height: 10),
                  TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: 'Featured Image URL')),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedCatId.isEmpty ? null : selectedCatId,
                    hint: const Text('Select Category'),
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories.map((c) => DropdownMenuItem(value: c['_id'] as String, child: Text(c['name'] as String))).toList(),
                    onChanged: (v) => setS(() => selectedCatId = v ?? ''),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: tagsCtrl, decoration: const InputDecoration(labelText: 'Tags (comma separated)')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: CheckboxListTile(dense: true, title: const Text('Featured', style: TextStyle(fontSize: 13)), value: isFeatured, onChanged: (v) => setS(() => isFeatured = v ?? false))),
                      Expanded(child: CheckboxListTile(dense: true, title: const Text('Trending', style: TextStyle(fontSize: 13)), value: isTrending, onChanged: (v) => setS(() => isTrending = v ?? false))),
                      Expanded(child: CheckboxListTile(dense: true, title: const Text('Breaking', style: TextStyle(fontSize: 13)), value: isBreaking, onChanged: (v) => setS(() => isBreaking = v ?? false))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || descCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title and description are required')));
                  return;
                }
                final body = {
                  'title': titleCtrl.text,
                  'description': descCtrl.text,
                  'content': contentCtrl.text,
                  'featuredImage': imageCtrl.text,
                  'tags': tagsCtrl.text,
                  'isFeatured': isFeatured,
                  'isTrending': isTrending,
                  'isBreaking': isBreaking,
                  if (selectedCatId.isNotEmpty) 'categoryId': selectedCatId,
                };
                final res = await ApiService.post(ApiConstants.articles, body);
                if (mounted) Navigator.pop(ctx);
                if (res['success'] == true && mounted) {
                  _load();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Article created successfully')));
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'published': color = Colors.green; break;
      case 'draft': color = Colors.orange; break;
      case 'archived': color = Colors.grey; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(status.toUpperCase(), style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: color)),
    );
  }
}
