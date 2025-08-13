import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/theme.dart';
import '../widgets/logo_widget.dart';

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
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoWidget(size: 24, show_text: false),
            const SizedBox(width: 12),
            const Text('Settings'),
          ],
        ),
        backgroundColor: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        foregroundColor: is_dark ? AppTheme.dark_text : AppTheme.light_text,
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
                    leading: Icon(
                      Icons.person,
                      color: AppTheme.gold_primary,
                    ),
                    title: const Text('Profile'),
                    subtitle: const Text('Manage your profile'),
                    onTap: () {
                      // TODO: Implement profile management
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.security,
                      color: AppTheme.gold_primary,
                    ),
                    title: const Text('Security'),
                    subtitle: const Text('Change password and security settings'),
                    onTap: () {
                      // TODO: Implement security settings
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.storage,
                      color: AppTheme.gold_primary,
                    ),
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
                    leading: Icon(
                      Icons.info,
                      color: AppTheme.gold_primary,
                    ),
                    title: const Text('Version'),
                    subtitle: const Text('1.0.0'),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.description,
                      color: AppTheme.gold_primary,
                    ),
                    title: const Text('Terms of Service'),
                    onTap: () {
                      // TODO: Show terms of service
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.privacy_tip,
                      color: AppTheme.gold_primary,
                    ),
                    title: const Text('Privacy Policy'),
                    onTap: () {
                      // TODO: Show privacy policy
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.logout,
                      color: AppTheme.error_color,
                    ),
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
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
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
                    ? Icon(
                        Icons.check,
                        color: AppTheme.gold_primary,
                      )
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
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
                  selectedColor: AppTheme.gold_primary,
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
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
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
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.error_color,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
} 