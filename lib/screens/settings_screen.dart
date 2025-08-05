import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selected_language = 'English';
  bool _notifications_enabled = true;
  bool _auto_sync = true;
  int _sync_interval = 15;

  final List<String> _languages = [
    'English',
    'Spanish',
    'French',
    'German',
    'Italian',
    'Portuguese',
    'Russian',
    'Chinese',
    'Japanese',
    'Korean',
  ];

  @override
  void initState() {
    super.initState();
    _load_settings();
  }

  Future<void> _load_settings() async {
    // Load settings from shared preferences
    // This is a placeholder - implement actual loading logic
  }

  Future<void> _save_settings() async {
    // Save settings to shared preferences
    // This is a placeholder - implement actual saving logic
  }

  @override
  Widget build(BuildContext context) {
    final theme_provider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _build_section_header('Appearance'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Dark Mode'),
                    subtitle: const Text('Use dark theme'),
                    value: theme_provider.is_dark_mode,
                    onChanged: (value) {
                      theme_provider.toggle_theme();
                    },
                  ),
                  ListTile(
                    title: const Text('Language'),
                    subtitle: Text(_selected_language),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      _show_language_dialog();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _build_section_header('Email Settings'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Notifications'),
                    subtitle: const Text('Show email notifications'),
                    value: _notifications_enabled,
                    onChanged: (value) {
                      setState(() {
                        _notifications_enabled = value;
                      });
                      _save_settings();
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Auto Sync'),
                    subtitle: const Text('Automatically sync emails'),
                    value: _auto_sync,
                    onChanged: (value) {
                      setState(() {
                        _auto_sync = value;
                      });
                      _save_settings();
                    },
                  ),
                  ListTile(
                    title: const Text('Sync Interval'),
                    subtitle: Text('$_sync_interval minutes'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      _show_sync_interval_dialog();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _build_section_header('Account'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Profile'),
                    subtitle: const Text('Manage your profile'),
                    onTap: () {
                      // TODO: Implement profile management
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.security),
                    title: const Text('Security'),
                    subtitle: const Text('Change password and security settings'),
                    onTap: () {
                      // TODO: Implement security settings
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.storage),
                    title: const Text('Storage'),
                    subtitle: const Text('Manage storage and cache'),
                    onTap: () {
                      // TODO: Implement storage management
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _build_section_header('About'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.info),
                    title: const Text('Version'),
                    subtitle: const Text('1.0.0'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description),
                    title: const Text('Terms of Service'),
                    onTap: () {
                      // TODO: Show terms of service
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip),
                    title: const Text('Privacy Policy'),
                    onTap: () {
                      // TODO: Show privacy policy
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Logout'),
                    onTap: () {
                      _show_logout_dialog();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_section_header(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _show_language_dialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _languages.length,
            itemBuilder: (context, index) {
              final language = _languages[index];
              return ListTile(
                title: Text(language),
                trailing: _selected_language == language
                    ? const Icon(Icons.check)
                    : null,
                onTap: () {
                  setState(() {
                    _selected_language = language;
                  });
                  _save_settings();
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _show_sync_interval_dialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sync Interval'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select sync interval in minutes:'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [5, 10, 15, 30, 60].map((interval) {
                return ChoiceChip(
                  label: Text('$interval min'),
                  selected: _sync_interval == interval,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _sync_interval = interval;
                      });
                      _save_settings();
                      Navigator.pop(context);
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _show_logout_dialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final auth_provider = Provider.of<AuthProvider>(context, listen: false);
              auth_provider.logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
} 