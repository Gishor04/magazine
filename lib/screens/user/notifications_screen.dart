import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/notification_model.dart';
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationModel> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await ApiService.get(ApiConstants.notifications);
    if (mounted) {
      setState(() {
        _loading = false;
        if (res['success'] == true) {
          _notifications = (res['notifications'] as List).map((n) => NotificationModel.fromJson(n)).toList();
        }
      });
    }
  }

  Future<void> _markAllRead() async {
    await ApiService.put(ApiConstants.readAllNotifications, {});
    setState(() {
      _notifications = _notifications.map((n) => NotificationModel(
        id: n.id, type: n.type, title: n.title, message: n.message,
        isRead: true, link: n.link, imageUrl: n.imageUrl, createdAt: n.createdAt,
      )).toList();
    });
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'comment': return Icons.comment_rounded;
      case 'like': return Icons.favorite_rounded;
      case 'article': return Icons.newspaper_rounded;
      case 'announcement': return Icons.campaign_rounded;
      case 'success': return Icons.check_circle_rounded;
      case 'warning': return Icons.warning_rounded;
      case 'error': return Icons.error_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _getColor(String type) {
    switch (type) {
      case 'comment': return Colors.blue;
      case 'like': return Colors.red;
      case 'article': return const Color(0xFF4F46E5);
      case 'announcement': return Colors.orange;
      case 'success': return Colors.green;
      case 'warning': return Colors.orange;
      case 'error': return Colors.red;
      default: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_notifications.any((n) => !n.isRead))
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none_rounded, size: 72, color: cs.onSurface.withOpacity(0.25)),
                      const SizedBox(height: 16),
                      Text('No notifications yet', style: TextStyle(fontSize: 16, color: cs.onSurface.withOpacity(0.5))),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final n = _notifications[i];
                      final color = _getColor(n.type);
                      return Container(
                        color: n.isRead ? null : color.withOpacity(0.05),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_getIcon(n.type), color: color, size: 22),
                          ),
                          title: Text(
                            n.title,
                            style: TextStyle(fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700, fontSize: 14),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 3),
                              Text(n.message, style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.6)), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              if (n.createdAt != null)
                                Text(timeago.format(n.createdAt!), style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
                            ],
                          ),
                          trailing: !n.isRead
                              ? Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle))
                              : null,
                          onTap: () async {
                            if (!n.isRead) {
                              await ApiService.put('${ApiConstants.notifications}/${n.id}/read', {});
                              setState(() {
                                _notifications[i] = NotificationModel(
                                  id: n.id, type: n.type, title: n.title, message: n.message,
                                  isRead: true, link: n.link, imageUrl: n.imageUrl, createdAt: n.createdAt,
                                );
                              });
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
