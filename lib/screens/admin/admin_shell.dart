import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../auth/welcome_screen.dart';
import 'dashboard_screen.dart';
import 'users_screen.dart';
import 'articles_screen.dart';
import 'posts_screen.dart';
import 'comments_screen.dart';
import 'categories_screen.dart';
import 'messages_screen.dart';
import 'analytics_screen.dart';
import 'admin_settings_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.dashboard_rounded, label: 'Dashboard', activeColor: Color(0xFF4F46E5)),
    _NavItem(icon: Icons.people_rounded, label: 'Users', activeColor: Color(0xFF0891B2)),
    _NavItem(icon: Icons.article_rounded, label: 'Articles', activeColor: Color(0xFF059669)),
    _NavItem(icon: Icons.post_add_rounded, label: 'Posts', activeColor: Color(0xFFF59E0B)),
    _NavItem(icon: Icons.comment_rounded, label: 'Comments', activeColor: Color(0xFF8B5CF6)),
    _NavItem(icon: Icons.category_rounded, label: 'Categories', activeColor: Color(0xFFEC4899)),
    _NavItem(icon: Icons.mail_rounded, label: 'Messages', activeColor: Color(0xFF14B8A6)),
    _NavItem(icon: Icons.bar_chart_rounded, label: 'Analytics', activeColor: Color(0xFFF97316)),
    _NavItem(icon: Icons.settings_rounded, label: 'Settings', activeColor: Color(0xFF6B7280)),
  ];

  Widget get _currentPage {
    switch (_selectedIndex) {
      case 0: return const DashboardScreen();
      case 1: return const AdminUsersScreen();
      case 2: return const AdminArticlesScreen();
      case 3: return const AdminPostsScreen();
      case 4: return const AdminCommentsScreen();
      case 5: return const AdminCategoriesScreen();
      case 6: return const AdminMessagesScreen();
      case 7: return const AdminAnalyticsScreen();
      case 8: return const AdminSettingsScreen();
      default: return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final isWide = MediaQuery.of(context).size.width >= 900;

    if (!auth.isAdmin) {
      return Scaffold(body: Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.block_rounded, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text('Access Denied', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('You do not have permission to access the admin panel.'),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const WelcomeScreen())), child: const Text('Go Back')),
        ],
      )));
    }

    return Scaffold(
      key: _scaffoldKey,
      drawer: isWide ? null : _buildSideDrawer(context, cs, auth),
      body: Row(
        children: [
          // Permanent sidebar on wide screens
          if (isWide) _buildSidebar(context, cs, isDark, auth),
          // Main content
          Expanded(
            child: Column(
              children: [
                _buildTopBar(context, cs, isDark, auth, isWide),
                Expanded(child: _currentPage),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, ColorScheme cs, bool isDark, AuthProvider auth, bool isWide) {
    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(bottom: BorderSide(color: cs.outline.withOpacity(0.15))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (!isWide)
            IconButton(
              icon: const Icon(Icons.menu_rounded),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          if (!isWide) const SizedBox(width: 8),
          Text(
            _navItems[_selectedIndex].label,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.onSurface),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 22),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _showAdminMenu(context, auth),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: cs.primary.withOpacity(0.15),
                  backgroundImage: auth.user?.avatarUrl.isNotEmpty == true ? NetworkImage(auth.user!.avatarUrl) : null,
                  child: auth.user?.avatarUrl.isEmpty != false
                      ? Text(auth.user?.username[0].toUpperCase() ?? 'A', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w700))
                      : null,
                ),
                const SizedBox(width: 8),
                if (isWide) ...[
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(auth.user?.username ?? 'Admin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurface)),
                      Text('Administrator', style: TextStyle(fontSize: 11, color: cs.onSurface.withOpacity(0.5))),
                    ],
                  ),
                  const Icon(Icons.expand_more_rounded, size: 18),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, ColorScheme cs, bool isDark, AuthProvider auth) {
    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFF0F172A),
        border: Border(right: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.newspaper_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                const Text('ADMIN', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 2)),
              ],
            ),
          ),
          const Divider(color: Colors.white12),
          // Nav items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              itemCount: _navItems.length,
              itemBuilder: (_, i) => _SidebarItem(
                item: _navItems[i],
                isSelected: _selectedIndex == i,
                onTap: () => setState(() => _selectedIndex = i),
              ),
            ),
          ),
          // Logout
          Padding(
            padding: const EdgeInsets.all(12),
            child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
              title: const Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600, fontSize: 14)),
              onTap: () => _logout(context, auth),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSideDrawer(BuildContext context, ColorScheme cs, AuthProvider auth) {
    return Drawer(
      backgroundColor: const Color(0xFF0F172A),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.newspaper_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('THE MAGAZINE', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 2)),
                      Text('Admin Panel', style: TextStyle(color: Colors.white38, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                itemCount: _navItems.length,
                itemBuilder: (_, i) => _SidebarItem(
                  item: _navItems[i],
                  isSelected: _selectedIndex == i,
                  onTap: () {
                    setState(() => _selectedIndex = i);
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const Text('Sign Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
              onTap: () => _logout(context, auth),
            ),
          ],
        ),
      ),
    );
  }

  void _logout(BuildContext context, AuthProvider auth) {
    auth.logout().then((_) {
      Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomeScreen()), (_) => false);
    });
  }

  void _showAdminMenu(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(width: 36, height: 4, decoration: BoxDecoration(color: Colors.grey.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.red),
            title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
            onTap: () { Navigator.pop(context); _logout(context, auth); },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final Color activeColor;

  const _NavItem({required this.icon, required this.label, required this.activeColor});
}

class _SidebarItem extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({required this.item, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        tileColor: isSelected ? item.activeColor.withOpacity(0.15) : Colors.transparent,
        leading: Icon(item.icon, size: 20, color: isSelected ? item.activeColor : Colors.white54),
        title: Text(
          item.label,
          style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? item.activeColor : Colors.white70),
        ),
        trailing: isSelected ? Container(width: 4, height: 4, decoration: BoxDecoration(color: item.activeColor, shape: BoxShape.circle)) : null,
        onTap: onTap,
      ),
    );
  }
}
