import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminMessagesScreen extends StatefulWidget {
  const AdminMessagesScreen({super.key});

  @override
  State<AdminMessagesScreen> createState() => _AdminMessagesScreenState();
}

class _AdminMessagesScreenState extends State<AdminMessagesScreen> {
  List<Map<String, dynamic>> _msgs = [];
  bool _loading = true;
  String _filter = 'new';
  Map<String, dynamic>? _selected;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    String url = '${ApiConstants.adminMessages}?limit=50';
    if (_filter.isNotEmpty) url += '&status=$_filter';
    final res = await ApiService.get(url);
    if (mounted) setState(() {
      _loading = false;
      if (res['success'] == true) {
        _msgs = List<Map<String, dynamic>>.from(res['messages'] ?? []);
        _total = res['total'] ?? 0;
      }
    });
  }

  Future<void> _markRead(String id) async {
    await ApiService.put('${ApiConstants.adminMessages}/$id/read', {});
    _load();
  }

  Future<void> _reply(String id, String recipientEmail) async {
    final ctrl = TextEditingController();
    await showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('Reply to $recipientEmail'),
      content: SizedBox(
        width: 400,
        child: TextField(controller: ctrl, maxLines: 5, decoration: const InputDecoration(hintText: 'Type your reply...', border: OutlineInputBorder())),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () async {
          if (ctrl.text.trim().isEmpty) return;
          final res = await ApiService.put('${ApiConstants.adminMessages}/$id/reply', {'reply': ctrl.text});
          if (mounted) {
            Navigator.pop(context);
            if (res['success'] == true) { _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reply sent'))); }
          }
        }, child: const Text('Send Reply')),
      ],
    ));
  }

  Future<void> _archive(String id) async {
    await ApiService.put('${ApiConstants.adminMessages}/$id/archive', {});
    setState(() => _selected = null);
    _load();
  }

  Future<void> _delete(String id) async {
    final res = await ApiService.delete('${ApiConstants.adminMessages}/$id');
    if (res['success'] == true && mounted) { setState(() => _selected = null); _load(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message deleted'))); }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWide = MediaQuery.of(context).size.width > 800;

    Widget list = Column(
      children: [
        Container(
          color: cs.surface,
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final s in ['new', 'read', 'replied', 'archived', '']) ...[
                  if (s != '') const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () { setState(() { _filter = s; _selected = null; }); _load(); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _filter == s ? cs.primary.withOpacity(0.12) : cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _filter == s ? cs.primary : cs.outline.withOpacity(0.3)),
                      ),
                      child: Text(s.isEmpty ? 'All' : s[0].toUpperCase() + s.substring(1), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _filter == s ? cs.primary : cs.onSurface.withOpacity(0.6))),
                    ),
                  ),
                ],
                const SizedBox(width: 12),
                Text('$_total total', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
              ],
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _msgs.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.mail_outline_rounded, size: 60, color: cs.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No messages', style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                    ]))
                  : ListView.separated(
                      itemCount: _msgs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final m = _msgs[i];
                        final isUnread = m['status'] == 'new';
                        final isSelected = _selected?['_id'] == m['_id'];
                        return ListTile(
                          selected: isSelected,
                          selectedTileColor: cs.primary.withOpacity(0.06),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: isUnread ? cs.primary.withOpacity(0.15) : cs.surfaceContainerHighest,
                            child: Text((m['name'] ?? 'U')[0].toUpperCase(), style: TextStyle(color: isUnread ? cs.primary : cs.onSurface.withOpacity(0.5), fontWeight: FontWeight.w700, fontSize: 12)),
                          ),
                          title: Row(
                            children: [
                              if (isUnread) Container(width: 7, height: 7, margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle)),
                              Expanded(child: Text(m['name'] ?? '', style: TextStyle(fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600, fontSize: 13), overflow: TextOverflow.ellipsis)),
                              if (m['createdAt'] != null) Text(timeago.format(DateTime.parse(m['createdAt'])), style: TextStyle(fontSize: 10, color: cs.onSurface.withOpacity(0.4))),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m['subject'] ?? '', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurface.withOpacity(0.8)), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text(m['message'] ?? '', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5)), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                          onTap: () {
                            setState(() => _selected = m);
                            if (isUnread) _markRead(m['_id']);
                          },
                        );
                      },
                    ),
        ),
      ],
    );

    Widget? detail;
    if (_selected != null) {
      final m = _selected!;
      detail = Container(
        color: cs.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outline.withOpacity(0.1)))),
              child: Row(
                children: [
                  Expanded(child: Text(m['subject'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
                  IconButton(icon: const Icon(Icons.reply_rounded, size: 20), tooltip: 'Reply', onPressed: () => _reply(m['_id'], m['email'])),
                  IconButton(icon: const Icon(Icons.archive_outlined, size: 20), tooltip: 'Archive', onPressed: () => _archive(m['_id'])),
                  IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red), tooltip: 'Delete', onPressed: () => _delete(m['_id'])),
                  if (!isWide) IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: () => setState(() => _selected = null)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: cs.primary.withOpacity(0.12),
                          child: Text((m['name'] ?? 'U')[0].toUpperCase(), style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(m['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          Text(m['email'] ?? '', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
                          if ((m['phone'] ?? '').isNotEmpty) Text(m['phone'], style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
                        ])),
                        if (m['createdAt'] != null) Text(DateTime.parse(m['createdAt']).toString().substring(0, 16), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text('Message', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurface.withOpacity(0.4), letterSpacing: 1)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                      child: Text(m['message'] ?? '', style: TextStyle(fontSize: 14, color: cs.onSurface, height: 1.6)),
                    ),
                    if ((m['adminReply'] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text('Your Reply', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.onSurface.withOpacity(0.4), letterSpacing: 1)),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: cs.primary.withOpacity(0.06), borderRadius: BorderRadius.circular(12), border: Border.all(color: cs.primary.withOpacity(0.15))),
                        child: Text(m['adminReply'], style: TextStyle(fontSize: 14, color: cs.onSurface, height: 1.6)),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.reply_rounded, size: 16),
                        label: const Text('Reply to this message'),
                        onPressed: () => _reply(m['_id'], m['email']),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (isWide) {
      return Row(
        children: [
          SizedBox(width: 340, child: list),
          VerticalDivider(width: 1, color: cs.outline.withOpacity(0.15)),
          Expanded(child: detail ?? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.mail_outlined, size: 60, color: cs.onSurface.withOpacity(0.15)),
            const SizedBox(height: 12),
            Text('Select a message to view', style: TextStyle(color: cs.onSurface.withOpacity(0.4))),
          ]))),
        ],
      );
    }

    if (_selected != null) return detail!;
    return list;
  }
}
