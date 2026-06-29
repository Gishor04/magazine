import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';

class UserSettingsScreen extends StatelessWidget {
  const UserSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          _Section(title: 'Appearance', children: [
            SwitchListTile(
              secondary: Container(width: 36, height: 36, decoration: BoxDecoration(color: cs.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.dark_mode_rounded, color: cs.primary, size: 18)),
              title: const Text('Dark Mode'),
              subtitle: const Text('Switch between light and dark theme'),
              value: theme.isDark,
              onChanged: (_) => context.read<ThemeProvider>().toggleTheme(),
            ),
          ]),
          _Section(title: 'Reading', children: [
            ListTile(
              leading: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.text_fields_rounded, color: Colors.orange, size: 18)),
              title: const Text('Text Size'),
              subtitle: const Text('Adjust article reading size'),
              trailing: const Icon(Icons.chevron_right_rounded, size: 20),
              onTap: () {},
            ),
          ]),
          _Section(title: 'Privacy', children: [
            ListTile(
              leading: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.privacy_tip_outlined, color: Colors.green, size: 18)),
              title: const Text('Privacy Policy'),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () {},
            ),
            ListTile(
              leading: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.description_outlined, color: Colors.blue, size: 18)),
              title: const Text('Terms of Service'),
              trailing: const Icon(Icons.open_in_new_rounded, size: 18),
              onTap: () {},
            ),
          ]),
          _Section(title: 'About', children: [
            ListTile(
              leading: Container(width: 36, height: 36, decoration: BoxDecoration(color: cs.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(Icons.info_outline_rounded, color: cs.primary, size: 18)),
              title: const Text('App Version'),
              subtitle: const Text('2.0.0'),
              onTap: () {},
            ),
          ]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: cs.onSurface.withOpacity(0.5), letterSpacing: 0.8)),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outline.withOpacity(0.1))),
          child: Column(children: children),
        ),
      ],
    );
  }
}
