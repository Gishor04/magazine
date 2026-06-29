import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminCommentsScreen extends StatefulWidget {
  const AdminCommentsScreen({super.key});

  @override
  State<AdminCommentsScreen> createState() => _AdminCommentsScreenState();
}

class _AdminCommentsScreenState extends State<AdminCommentsScreen> {
  List<Map<String, dynamic>> _comments = [];
  bool _loading = true;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await ApiService.get('${ApiConstants.adminComments}?limit=50');
    if (mounted) setState(() {
      _loading = false;
      if (res['success'] == true) {
        _comments = List<Map<String, dynamic>>.from(res['comments'] ?? []);
        _total = res['total'] ?? 0;
      }
    });
  }

  Future<void> _delete(String id) async {
    final res = await ApiService.delete('${ApiConstants.adminComments}/$id');
    if (res['success'] == true && mounted) { _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Comment deleted'))); }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          color: cs.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Text('All Comments', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: cs.onSurface)),
              const Spacer(),
              Text('$_total total', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _comments.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.comment_outlined, size: 60, color: cs.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No comments found', style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                    ]))
                  : ListView.separated(
                      itemCount: _comments.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final c = _comments[i];
                        final author = c['author'] as Map? ?? {};
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(radius: 18, backgroundColor: cs.primary.withOpacity(0.15), child: Text((author['username'] ?? 'U')[0].toUpperCase(), style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700, fontSize: 12))),
                          title: Row(
                            children: [
                              Text(author['username'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                              const SizedBox(width: 8),
                              if (c['createdAt'] != null) Text(timeago.format(DateTime.parse(c['createdAt'])), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(c['content'] ?? '', style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.7))),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 20),
                            onPressed: () => _delete(c['_id']),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
