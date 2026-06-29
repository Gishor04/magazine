import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<Map<String, dynamic>> _users = [];
  bool _loading = true;
  String _search = '';
  String _roleFilter = '';
  String _statusFilter = '';
  int _page = 1;
  int _total = 0;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    String url = '${ApiConstants.adminUsers}?page=$_page&limit=20';
    if (_search.isNotEmpty) url += '&search=${Uri.encodeComponent(_search)}';
    if (_roleFilter.isNotEmpty) url += '&role=$_roleFilter';
    if (_statusFilter.isNotEmpty) url += '&status=$_statusFilter';

    final res = await ApiService.get(url);
    if (mounted) {
      setState(() {
        _loading = false;
        if (res['success'] == true) {
          _users = List<Map<String, dynamic>>.from(res['users'] ?? []);
          _total = res['total'] ?? 0;
        }
      });
    }
  }

  Future<void> _updateUserStatus(String id, String action) async {
    final res = await ApiService.put('${ApiConstants.adminUsers}/$id/$action', {});
    if (res['success'] == true && mounted) {
      _load();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('User ${action == 'suspend' ? 'suspended' : 'activated'} successfully')));
    }
  }

  Future<void> _deleteUser(String id, String username) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Delete "$username"? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm != true) return;
    final res = await ApiService.delete('${ApiConstants.adminUsers}/$id');
    if (res['success'] == true && mounted) {
      _load();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User deleted')));
    }
  }

  Future<void> _changeRole(String id, String currentRole) async {
    final newRole = currentRole == 'admin' ? 'member' : 'admin';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Change Role'),
        content: Text('Change role to "$newRole"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm')),
        ],
      ),
    );
    if (confirm != true) return;
    final res = await ApiService.put('${ApiConstants.adminUsers}/$id/role', {'role': newRole});
    if (res['success'] == true && mounted) {
      _load();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Role changed to $newRole')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Toolbar
        Container(
          color: cs.surface,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'Search users...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 18),
                        contentPadding: const EdgeInsets.symmetric(vertical: 10),
                        suffixIcon: _search.isNotEmpty ? IconButton(icon: const Icon(Icons.clear_rounded, size: 16), onPressed: () { _searchCtrl.clear(); setState(() => _search = ''); _load(); }) : null,
                      ),
                      onChanged: (v) { setState(() { _search = v; _page = 1; }); Future.delayed(const Duration(milliseconds: 500), _load); },
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.person_add_rounded, size: 16),
                    label: const Text('Add User'),
                    onPressed: () => _showAddUserDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _FilterChip(label: 'All Roles', selected: _roleFilter.isEmpty, onTap: () { setState(() { _roleFilter = ''; _page = 1; }); _load(); }),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Members', selected: _roleFilter == 'member', onTap: () { setState(() { _roleFilter = 'member'; _page = 1; }); _load(); }),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Admins', selected: _roleFilter == 'admin', onTap: () { setState(() { _roleFilter = 'admin'; _page = 1; }); _load(); }),
                  const SizedBox(width: 16),
                  _FilterChip(label: 'Active', selected: _statusFilter == 'active', onTap: () { setState(() { _statusFilter = _statusFilter == 'active' ? '' : 'active'; _page = 1; }); _load(); }, color: Colors.green),
                  const SizedBox(width: 8),
                  _FilterChip(label: 'Suspended', selected: _statusFilter == 'suspended', onTap: () { setState(() { _statusFilter = _statusFilter == 'suspended' ? '' : 'suspended'; _page = 1; }); _load(); }, color: Colors.red),
                ],
              ),
            ],
          ),
        ),
        // Count
        Container(
          color: cs.surfaceContainerHighest,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text('$_total users found', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
            ],
          ),
        ),
        // Table
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _users.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.people_outline_rounded, size: 60, color: cs.onSurface.withOpacity(0.2)),
                      const SizedBox(height: 16),
                      Text('No users found', style: TextStyle(color: cs.onSurface.withOpacity(0.5))),
                    ]))
                  : ListView.separated(
                      itemCount: _users.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) => _UserTile(
                        user: _users[i],
                        onSuspend: () => _updateUserStatus(_users[i]['_id'], _users[i]['status'] == 'suspended' ? 'activate' : 'suspend'),
                        onDelete: () => _deleteUser(_users[i]['_id'], _users[i]['username']),
                        onChangeRole: () => _changeRole(_users[i]['_id'], _users[i]['role']),
                      ),
                    ),
        ),
      ],
    );
  }

  void _showAddUserDialog(BuildContext context) {
    final usernameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    String role = 'member';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add New User'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: usernameCtrl, decoration: const InputDecoration(labelText: 'Username')),
                const SizedBox(height: 12),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 12),
                TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: const [
                    DropdownMenuItem(value: 'member', child: Text('Member')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (v) => setS(() => role = v ?? 'member'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final res = await ApiService.post(ApiConstants.adminUsers, {'username': usernameCtrl.text, 'email': emailCtrl.text, 'password': passCtrl.text, 'role': role});
                if (mounted) Navigator.pop(ctx);
                if (res['success'] == true && mounted) {
                  _load();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('User created successfully')));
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

class _UserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  final VoidCallback onSuspend;
  final VoidCallback onDelete;
  final VoidCallback onChangeRole;

  const _UserTile({required this.user, required this.onSuspend, required this.onDelete, required this.onChangeRole});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isAdmin = user['role'] == 'admin';
    final isSuspended = user['status'] == 'suspended';
    final avatar = user['avatar'] ?? '';
    final avatarUrl = avatar.isNotEmpty ? (avatar.startsWith('http') ? avatar : 'http://localhost:3000$avatar') : '';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: cs.primary.withOpacity(0.15),
        backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
        child: avatarUrl.isEmpty ? Text((user['username'] ?? 'U')[0].toUpperCase(), style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700)) : null,
      ),
      title: Row(
        children: [
          Text(user['username'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: isAdmin ? Colors.orange.withOpacity(0.1) : cs.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(user['role'] ?? 'member', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: isAdmin ? Colors.orange : cs.primary)),
          ),
          if (isSuspended) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
              child: const Text('SUSPENDED', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.red)),
            ),
          ],
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(user['email'] ?? '', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))),
          if (user['createdAt'] != null)
            Text('Joined ${timeago.format(DateTime.parse(user['createdAt']))}', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.4))),
        ],
      ),
      trailing: PopupMenuButton<String>(
        icon: Icon(Icons.more_vert_rounded, size: 18, color: cs.onSurface.withOpacity(0.5)),
        onSelected: (action) {
          if (action == 'suspend') onSuspend();
          else if (action == 'delete') onDelete();
          else if (action == 'role') onChangeRole();
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'suspend', child: Row(children: [
            Icon(isSuspended ? Icons.check_circle_outline_rounded : Icons.block_rounded, size: 16, color: isSuspended ? Colors.green : Colors.orange),
            const SizedBox(width: 8),
            Text(isSuspended ? 'Activate' : 'Suspend'),
          ])),
          PopupMenuItem(value: 'role', child: Row(children: [
            Icon(Icons.admin_panel_settings_rounded, size: 16, color: cs.primary),
            const SizedBox(width: 8),
            Text('Make ${isAdmin ? 'Member' : 'Admin'}'),
          ])),
          const PopupMenuItem(value: 'delete', child: Row(children: [
            Icon(Icons.delete_outline_rounded, size: 16, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete', style: TextStyle(color: Colors.red)),
          ])),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.withOpacity(0.12) : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c : Theme.of(context).colorScheme.outline.withOpacity(0.3)),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: selected ? c : Theme.of(context).colorScheme.onSurface.withOpacity(0.6))),
      ),
    );
  }
}
