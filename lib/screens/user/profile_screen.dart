import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';
import '../auth/welcome_screen.dart';
import 'settings_screen.dart';
import 'contact_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _uploadingAvatar = false;

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512, imageQuality: 85);
    if (picked == null || !mounted) return;

    setState(() => _uploadingAvatar = true);
    try {
      final token = await ApiService.getToken();
      if (token == null) return;

      final request = http.MultipartRequest('POST', Uri.parse(ApiConstants.uploadAvatar));
      request.headers['Authorization'] = 'Bearer $token';

      final bytes = await picked.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes('avatar', bytes, filename: picked.name));

      final response = await request.send();
      final body = await response.stream.bytesToString();
      final data = jsonDecode(body) as Map<String, dynamic>;

      if (response.statusCode == 200 && mounted) {
        final avatarUrl = data['avatar'] ?? '';
        if (avatarUrl.isNotEmpty) {
          context.read<AuthProvider>().updateUserAvatar(avatarUrl);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile picture updated!')));
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Upload failed')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();

    if (!auth.isAuthenticated) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_outline_rounded, size: 80, color: cs.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text('Sign in to view your profile', style: TextStyle(fontSize: 16, color: cs.onSurface.withOpacity(0.6))),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WelcomeScreen())),
                child: const Text('Sign In'),
              ),
            ],
          ),
        ),
      );
    }

    final user = auth.user!;

    return Scaffold(
      backgroundColor: cs.surfaceContainerHighest,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: const Text('My Profile'),
            actions: [
              IconButton(
                icon: Icon(theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
                onPressed: () => context.read<ThemeProvider>().toggleTheme(),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UserSettingsScreen())),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Header card
                Container(
                  color: cs.surface,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Avatar
                      Stack(
                        children: [
                          GestureDetector(
                            onTap: _uploadingAvatar ? null : _pickAvatar,
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: cs.primary.withOpacity(0.15),
                              backgroundImage: user.avatarUrl.isNotEmpty ? NetworkImage(user.avatarUrl) : null,
                              child: user.avatarUrl.isEmpty
                                  ? Text(user.username[0].toUpperCase(), style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: cs.primary))
                                  : null,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle, border: Border.all(color: cs.surface, width: 2)),
                              child: _uploadingAvatar
                                  ? const Padding(padding: EdgeInsets.all(6), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(user.username, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
                      const SizedBox(height: 4),
                      Text(user.email, style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.5))),
                      if (user.bio.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(user.bio, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.7), height: 1.5)),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: user.isAdmin ? Colors.orange.withOpacity(0.15) : cs.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: user.isAdmin ? Colors.orange.withOpacity(0.3) : cs.primary.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(user.isAdmin ? Icons.admin_panel_settings_rounded : Icons.person_rounded, size: 14, color: user.isAdmin ? Colors.orange : cs.primary),
                            const SizedBox(width: 6),
                            Text(user.isAdmin ? 'Administrator' : 'Member', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: user.isAdmin ? Colors.orange : cs.primary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                _SectionCard(title: 'Account', children: [
                  _MenuItem(icon: Icons.edit_rounded, label: 'Edit Profile', onTap: () => _showEditProfile(context, auth)),
                  _MenuItem(icon: Icons.lock_outline_rounded, label: 'Change Password', onTap: () => _showChangePassword(context, auth)),
                  _MenuItem(icon: Icons.email_outlined, label: 'Newsletter', subtitle: user.isNewsletterSubscribed ? 'Subscribed' : 'Not subscribed', onTap: () => _toggleNewsletter(context, auth, user.isNewsletterSubscribed)),
                ]),
                const SizedBox(height: 12),

                _SectionCard(title: 'Content', children: [
                  _MenuItem(icon: Icons.bookmark_border_rounded, label: 'Saved Articles', onTap: () {}),
                  _MenuItem(icon: Icons.history_rounded, label: 'Reading History', onTap: () {}),
                  _MenuItem(icon: Icons.create_rounded, label: 'My Posts', onTap: () {}),
                ]),
                const SizedBox(height: 12),

                _SectionCard(title: 'Support', children: [
                  _MenuItem(icon: Icons.contact_mail_outlined, label: 'Contact Us', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactScreen()))),
                  _MenuItem(icon: Icons.info_outline_rounded, label: 'About', onTap: () {}),
                  _MenuItem(icon: Icons.privacy_tip_outlined, label: 'Privacy Policy', onTap: () {}),
                ]),
                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w700)),
                      onPressed: () => _confirmLogout(context, auth),
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleNewsletter(BuildContext context, AuthProvider auth, bool current) async {
    final res = await ApiService.post(ApiConstants.newsletter, {'subscribe': !current});
    if (res['success'] == true) {
      await auth.fetchMe();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(current ? 'Unsubscribed from newsletter' : 'Subscribed to newsletter!')));
    }
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              auth.logout().then((_) {
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false);
                }
              });
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showEditProfile(BuildContext context, AuthProvider auth) {
    final user = auth.user!;
    final nameCtrl = TextEditingController(text: user.username);
    final bioCtrl = TextEditingController(text: user.bio);
    final phoneCtrl = TextEditingController(text: user.phone);
    final locationCtrl = TextEditingController(text: user.location);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Edit Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Display Name', prefixIcon: Icon(Icons.person_outline))),
              const SizedBox(height: 12),
              TextField(controller: bioCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Bio', prefixIcon: Icon(Icons.info_outline))),
              const SizedBox(height: 12),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone_outlined))),
              const SizedBox(height: 12),
              TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location', prefixIcon: Icon(Icons.location_on_outlined))),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    final res = await auth.updateProfile({'username': nameCtrl.text, 'bio': bioCtrl.text, 'phone': phoneCtrl.text, 'location': locationCtrl.text});
                    if (mounted) Navigator.pop(context);
                    if (res['success'] == true && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated!')));
                  },
                  child: const Text('Save Changes'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showChangePassword(BuildContext context, AuthProvider auth) {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          String? error;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Change Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(controller: oldCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Current Password')),
                const SizedBox(height: 12),
                TextField(controller: newCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'New Password')),
                const SizedBox(height: 12),
                TextField(controller: confirmCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Confirm New Password')),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (newCtrl.text != confirmCtrl.text) {
                        setS(() {});
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
                        return;
                      }
                      final res = await auth.changePassword(oldCtrl.text, newCtrl.text);
                      if (res['success'] == true) {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed successfully!')));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'] ?? 'Failed')));
                      }
                    },
                    child: const Text('Update Password'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline.withOpacity(0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: cs.onSurface.withOpacity(0.5), letterSpacing: 0.8)),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  const _MenuItem({required this.icon, required this.label, this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      leading: Container(width: 36, height: 36, decoration: BoxDecoration(color: cs.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: cs.primary, size: 18)),
      title: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: subtitle != null ? Text(subtitle!, style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5))) : null,
      trailing: Icon(Icons.chevron_right_rounded, size: 20, color: cs.onSurface.withOpacity(0.4)),
      onTap: onTap,
    );
  }
}
