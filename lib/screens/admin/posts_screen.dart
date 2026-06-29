import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminPostsScreen extends StatefulWidget {
  const AdminPostsScreen({super.key});

  @override
  State<AdminPostsScreen> createState() => _AdminPostsScreenState();
}

class _AdminPostsScreenState extends State<AdminPostsScreen> {
  List<Map<String, dynamic>> _posts = [];
  bool _loading = true;
  String _statusFilter = 'pending';
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    String url = '${ApiConstants.adminPosts}?page=1&limit=50';
    if (_statusFilter.isNotEmpty) url += '&status=$_statusFilter';
    final res = await ApiService.get(url);
    if (mounted) setState(() {
      _loading = false;
      if (res['success'] == true) {
        _posts = List<Map<String, dynamic>>.from(res['posts'] ?? []);
        _total = res['total'] ?? 0;
      }
    });
  }

  Future<void> _approve(String id) async {
    final res = await ApiService.put('${ApiConstants.adminPosts}/$id/approve', {});
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post approved'))); }
  }

  Future<void> _reject(String id) async {
    final reasonCtrl = TextEditingController();
    final reason = await showDialog<String>(context: context, builder: (_) => AlertDialog(
      title: const Text('Reject Post'),
      content: TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason (optional)')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(context, reasonCtrl.text), child: const Text('Reject')),
      ],
    ));
    if (reason == null) return;
    final res = await ApiService.put('${ApiConstants.adminPosts}/$id/reject', {'reason': reason});
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post rejected'))); }
  }

  Future<void> _delete(String id) async {
    final res = await ApiService.delete('${ApiConstants.adminPosts}/$id');
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Post deleted'))); }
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
              for (final s in ['pending', 'approved', 'rejected', '']) ...[
                if (s != '') const SizedBox(width: 8),
                GestureDetector(
                  onTap: () { setState(() { _statusFilter = s; }); _load(); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: _statusFilter == s ? cs.primary.withOpacity(0.12) : cs.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _statusFilter == s ? cs.primary : cs.outline.withOpacity(0.3)),
                    ),
                    child: Text(s.isEmpty ? 'All' : s[0].toUpperCase() + s.substring(1), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusFilter == s ? cs.primary : cs.onSurface.withOpacity(0.6))),
                  ),
                ),
              ],
              const Spacer(),
              Text('$_total posts', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _posts.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.post_add_rounded, size: 60, color: cs.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No posts with status "${_statusFilter.isEmpty ? 'all' : _statusFilter}"', style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                    ]))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _posts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final p = _posts[i];
                        final author = p['author'] as Map? ?? {};
                        final status = p['status'] ?? 'pending';
                        Color statusColor = status == 'approved' ? Colors.green : status == 'rejected' ? Colors.red : Colors.orange;

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outline.withOpacity(0.1))),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(radius: 16, backgroundColor: cs.primary.withOpacity(0.15), child: Text((author['username'] ?? 'U')[0].toUpperCase(), style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 12))),
                                  const SizedBox(width: 8),
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(author['username'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                    if (p['createdAt'] != null) Text(timeago.format(DateTime.parse(p['createdAt'])), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                                  ])),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                    child: Text(status.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: statusColor)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(p['title'] ?? '', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: cs.onSurface)),
                              const SizedBox(height: 6),
                              Text(p['content'] ?? '', maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.7), height: 1.4)),
                              const SizedBox(height: 12),
                              if (status == 'rejected' && (p['rejectionReason'] ?? '').isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.withOpacity(0.2))),
                                  child: Row(children: [const Icon(Icons.info_outline_rounded, color: Colors.red, size: 14), const SizedBox(width: 6), Expanded(child: Text('Reason: ${p['rejectionReason']}', style: const TextStyle(fontSize: 12, color: Colors.red)))]),
                                ),
                                const SizedBox(height: 10),
                              ],
                              Row(
                                children: [
                                  if (status == 'pending') ...[
                                    Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.check_rounded, size: 14), label: const Text('Approve'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 8)), onPressed: () => _approve(p['_id']))),
                                    const SizedBox(width: 8),
                                    Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.close_rounded, size: 14, color: Colors.red), label: const Text('Reject', style: TextStyle(color: Colors.red)), style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red), padding: const EdgeInsets.symmetric(vertical: 8)), onPressed: () => _reject(p['_id']))),
                                  ] else if (status == 'approved') ...[
                                    Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.close_rounded, size: 14, color: Colors.orange), label: const Text('Reject', style: TextStyle(color: Colors.orange)), style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.orange), padding: const EdgeInsets.symmetric(vertical: 8)), onPressed: () => _reject(p['_id']))),
                                  ] else ...[
                                    Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.check_rounded, size: 14), label: const Text('Re-approve'), style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 8)), onPressed: () => _approve(p['_id']))),
                                  ],
                                  const SizedBox(width: 8),
                                  OutlinedButton.icon(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 14, color: Colors.red),
                                    label: const Text('Delete', style: TextStyle(color: Colors.red)),
                                    style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red), padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12)),
                                    onPressed: () => _delete(p['_id']),
                                  ),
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
