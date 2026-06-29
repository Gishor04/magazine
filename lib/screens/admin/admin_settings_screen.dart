import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../constants/api_constants.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = true;
  bool _saving = false;
  final Map<String, TextEditingController> _ctrls = {};
  final Map<String, bool> _bools = {};

  final _fields = [
    _SettingField(key: 'site_name', label: 'Site Name', group: 'branding', icon: Icons.web_rounded),
    _SettingField(key: 'site_tagline', label: 'Tagline', group: 'branding', icon: Icons.format_quote_rounded),
    _SettingField(key: 'site_description', label: 'Site Description', group: 'branding', icon: Icons.description_outlined, multiline: true),
    _SettingField(key: 'contact_email', label: 'Contact Email', group: 'contact', icon: Icons.email_outlined),
    _SettingField(key: 'contact_phone', label: 'Phone Number', group: 'contact', icon: Icons.phone_outlined),
    _SettingField(key: 'contact_address', label: 'Address', group: 'contact', icon: Icons.location_on_outlined, multiline: true),
    _SettingField(key: 'social_facebook', label: 'Facebook URL', group: 'social', icon: Icons.link_rounded),
    _SettingField(key: 'social_twitter', label: 'Twitter/X URL', group: 'social', icon: Icons.link_rounded),
    _SettingField(key: 'social_instagram', label: 'Instagram URL', group: 'social', icon: Icons.link_rounded),
    _SettingField(key: 'social_youtube', label: 'YouTube URL', group: 'social', icon: Icons.link_rounded),
    _SettingField(key: 'social_linkedin', label: 'LinkedIn URL', group: 'social', icon: Icons.link_rounded),
    _SettingField(key: 'seo_title', label: 'SEO Title', group: 'seo', icon: Icons.search_rounded),
    _SettingField(key: 'seo_description', label: 'SEO Description', group: 'seo', icon: Icons.description_outlined, multiline: true),
    _SettingField(key: 'seo_keywords', label: 'SEO Keywords', group: 'seo', icon: Icons.tag_rounded),
    _SettingField(key: 'articles_per_page', label: 'Articles Per Page', group: 'content', icon: Icons.grid_view_rounded),
    _SettingField(key: 'allow_comments', label: 'Allow Comments', group: 'content', icon: Icons.comment_rounded, isBool: true),
    _SettingField(key: 'moderate_comments', label: 'Moderate Comments', group: 'content', icon: Icons.verified_user_outlined, isBool: true),
    _SettingField(key: 'require_post_approval', label: 'Require Post Approval', group: 'content', icon: Icons.fact_check_outlined, isBool: true),
    _SettingField(key: 'allow_registration', label: 'Allow Registration', group: 'security', icon: Icons.person_add_outlined, isBool: true),
    _SettingField(key: 'maintenance_mode', label: 'Maintenance Mode', group: 'security', icon: Icons.build_outlined, isBool: true),
  ];

  @override
  void initState() {
    super.initState();
    for (final f in _fields) {
      if (!f.isBool) _ctrls[f.key] = TextEditingController();
    }
    _load();
  }

  @override
  void dispose() {
    for (final c in _ctrls.values) c.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await ApiService.get(ApiConstants.adminSettings);
    if (mounted && res['success'] == true) {
      final settings = res['settings'] as List? ?? [];
      for (final s in settings) {
        final key = s['key'] as String;
        final value = s['value'];
        if (_ctrls.containsKey(key)) {
          _ctrls[key]!.text = value?.toString() ?? '';
        } else {
          _bools[key] = value == true || value == 'true';
        }
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final payload = <Map<String, dynamic>>[];
    for (final f in _fields) {
      if (f.isBool) {
        payload.add({'key': f.key, 'value': _bools[f.key] ?? false, 'group': f.group});
      } else {
        payload.add({'key': f.key, 'value': _ctrls[f.key]!.text, 'group': f.group});
      }
    }

    final res = await ApiService.put(ApiConstants.adminSettings, {'settings': payload});
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(res['success'] == true ? 'Settings saved successfully' : res['message'] ?? 'Failed to save'),
        backgroundColor: res['success'] == true ? Colors.green : Colors.red,
      ));
    }
  }

  Map<String, List<_SettingField>> get _grouped {
    final map = <String, List<_SettingField>>{};
    for (final f in _fields) {
      map.putIfAbsent(f.group, () => []).add(f);
    }
    return map;
  }

  final _groupLabels = {
    'branding': ('Branding', Icons.palette_outlined),
    'contact': ('Contact Info', Icons.contact_mail_outlined),
    'social': ('Social Links', Icons.share_outlined),
    'seo': ('SEO Settings', Icons.search_rounded),
    'content': ('Content Settings', Icons.article_outlined),
    'security': ('Security', Icons.security_outlined),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_loading) return const Center(child: CircularProgressIndicator());

    return Stack(
      children: [
        Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Site Settings', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: cs.onSurface)),
                const SizedBox(height: 4),
                Text('Configure your magazine website preferences.', style: TextStyle(fontSize: 13, color: cs.onSurface.withOpacity(0.5))),
                const SizedBox(height: 24),

                for (final entry in _grouped.entries) ...[
                  _buildSection(entry.key, entry.value, cs),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ),
        Positioned(
          bottom: 20,
          right: 20,
          left: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outline.withOpacity(0.15)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                Expanded(child: Text('Changes are saved immediately to the database.', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5)))),
                const SizedBox(width: 12),
                SizedBox(
                  width: 120,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    child: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save Settings'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(String group, List<_SettingField> fields, ColorScheme cs) {
    final info = _groupLabels[group] ?? (group, Icons.settings_outlined);
    return Container(
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: cs.outline.withOpacity(0.1))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: cs.outline.withOpacity(0.08)))),
            child: Row(children: [
              Icon(info.$2, size: 18, color: cs.primary),
              const SizedBox(width: 10),
              Text(info.$1, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: cs.onSurface)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: fields.asMap().entries.map((e) {
                final f = e.value;
                if (f.isBool) {
                  return Container(
                    margin: EdgeInsets.only(bottom: e.key < fields.length - 1 ? 8 : 0),
                    decoration: BoxDecoration(color: cs.surfaceContainerHighest.withOpacity(0.4), borderRadius: BorderRadius.circular(10)),
                    child: SwitchListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      title: Text(f.label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      secondary: Icon(f.icon, size: 18, color: cs.onSurface.withOpacity(0.5)),
                      value: _bools[f.key] ?? false,
                      onChanged: (v) => setState(() => _bools[f.key] = v),
                    ),
                  );
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: e.key < fields.length - 1 ? 14 : 0),
                  child: TextFormField(
                    controller: _ctrls[f.key],
                    maxLines: f.multiline ? 3 : 1,
                    decoration: InputDecoration(
                      labelText: f.label,
                      prefixIcon: Icon(f.icon, size: 18),
                      border: const OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: f.multiline ? 12 : 10),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingField {
  final String key;
  final String label;
  final String group;
  final IconData icon;
  final bool multiline;
  final bool isBool;
  const _SettingField({required this.key, required this.label, required this.group, required this.icon, this.multiline = false, this.isBool = false});
}
