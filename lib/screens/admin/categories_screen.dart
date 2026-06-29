import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  List<Map<String, dynamic>> _cats = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await ApiService.get('${ApiConstants.categories}/all');
    if (mounted) setState(() {
      _loading = false;
      if (res['success'] == true) _cats = List<Map<String, dynamic>>.from(res['categories'] ?? []);
    });
  }

  Future<void> _delete(String id, String name) async {
    final confirm = await showDialog<bool>(context: context, builder: (_) => AlertDialog(
      title: const Text('Delete Category'),
      content: Text('Delete "$name"? Articles in this category will lose their category.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
      ],
    ));
    if (confirm != true) return;
    final res = await ApiService.delete('${ApiConstants.categories}/$id');
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Category deleted'))); }
    else if (res['success'] != true && mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Cannot delete')));
  }

  void _showForm({Map<String, dynamic>? cat}) {
    final nameCtrl = TextEditingController(text: cat?['name'] ?? '');
    final descCtrl = TextEditingController(text: cat?['description'] ?? '');
    final colorCtrl = TextEditingController(text: cat?['color'] ?? '#4F46E5');
    final iconCtrl = TextEditingController(text: cat?['icon'] ?? 'article');
    final isNew = cat == null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isNew ? 'Create Category' : 'Edit Category'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name *')),
              const SizedBox(height: 12),
              TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 12),
              TextField(controller: colorCtrl, decoration: const InputDecoration(labelText: 'Color (hex)', prefixText: '#', hintText: '4F46E5')),
              const SizedBox(height: 12),
              TextField(controller: iconCtrl, decoration: const InputDecoration(labelText: 'Icon name', hintText: 'e.g. article, sports, science')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty) return;
              final body = {'name': nameCtrl.text.trim(), 'description': descCtrl.text, 'color': colorCtrl.text.startsWith('#') ? colorCtrl.text : '#${colorCtrl.text}', 'icon': iconCtrl.text};
              final res = isNew
                  ? await ApiService.post(ApiConstants.categories, body)
                  : await ApiService.put('${ApiConstants.categories}/${cat!['_id']}', body);
              if (mounted) Navigator.pop(ctx);
              if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isNew ? 'Category created' : 'Category updated'))); }
            },
            child: Text(isNew ? 'Create' : 'Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          color: cs.surface,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('${_cats.length} categories', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const Spacer(),
              ElevatedButton.icon(icon: const Icon(Icons.add_rounded, size: 16), label: const Text('Add Category'), onPressed: () => _showForm()),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _cats.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.category_outlined, size: 60, color: cs.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No categories yet', style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                      const SizedBox(height: 16),
                      ElevatedButton(onPressed: () => _showForm(), child: const Text('Create First Category')),
                    ]))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _cats.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final c = _cats[i];
                        Color catColor = Colors.indigo;
                        try { catColor = Color(int.parse('FF${(c['color'] ?? '#4F46E5').replaceAll('#', '')}', radix: 16)); } catch (_) {}

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outline.withOpacity(0.1))),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(color: catColor.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                                child: Center(child: Icon(Icons.category_rounded, color: catColor, size: 24)),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(c['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                                        const SizedBox(width: 8),
                                        Container(width: 10, height: 10, decoration: BoxDecoration(color: catColor, shape: BoxShape.circle)),
                                      ],
                                    ),
                                    if ((c['description'] ?? '').isNotEmpty)
                                      Text(c['description'], style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5)), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 2),
                                    Row(children: [
                                      Icon(Icons.article_outlined, size: 12, color: cs.onSurface.withOpacity(0.4)),
                                      const SizedBox(width: 4),
                                      Text('${c['articleCount'] ?? 0} articles', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                                      const SizedBox(width: 12),
                                      Container(width: 6, height: 6, decoration: BoxDecoration(color: (c['isActive'] == true ? Colors.green : Colors.grey).withOpacity(0.8), shape: BoxShape.circle)),
                                      const SizedBox(width: 4),
                                      Text(c['isActive'] == true ? 'Active' : 'Inactive', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                                    ]),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: Icon(Icons.more_vert_rounded, size: 18, color: cs.onSurface.withOpacity(0.4)),
                                onSelected: (a) {
                                  if (a == 'edit') _showForm(cat: c);
                                  else if (a == 'delete') _delete(c['_id'], c['name']);
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 16), SizedBox(width: 8), Text('Edit')])),
                                  const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, size: 16, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
