import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/email_provider.dart';
import '../providers/theme_provider.dart';
import '../utils/theme.dart';
import '../utils/performance_monitor.dart';
import '../utils/error_handler.dart';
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
            _build_section_header('Connection Status'),
            Consumer<EmailProvider>(
              builder: (context, email_provider, child) {
                return Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          email_provider.is_connected ? Icons.cloud_done : Icons.cloud_off,
                          color: email_provider.is_connected ? AppTheme.success_color : AppTheme.error_color,
                        ),
                        title: Text(email_provider.is_connected ? 'Connected' : 'Disconnected'),
                        subtitle: Text(
                          email_provider.is_connected 
                              ? 'Email server connection active'
                              : 'Not connected to email server'
                        ),
                        trailing: email_provider.is_connected 
                            ? Icon(Icons.check_circle, color: AppTheme.success_color)
                            : Icon(Icons.error, color: AppTheme.error_color),
                      ),
                      if (email_provider.is_connected) ...[
                        ListTile(
                          leading: Icon(Icons.folder, color: AppTheme.gold_primary),
                          title: const Text('Available Mailboxes'),
                          subtitle: Text('${email_provider.available_mailboxes.length} mailboxes'),
                          onTap: () {
                            _show_mailboxes_dialog(email_provider.available_mailboxes);
                          },
                        ),

                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            _build_section_header('Performance & System Health'),
            Card(
              child: Column(
                children: [
                  _build_performance_tile(),
                  _build_memory_tile(),
                  _build_error_tile(),
                  _build_health_score_tile(),
                  ListTile(
                    leading: Icon(Icons.analytics, color: AppTheme.gold_primary),
                    title: const Text('Detailed Performance Report'),
                    subtitle: const Text('View comprehensive performance analytics'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      _show_performance_report_dialog();
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.refresh, color: AppTheme.gold_primary),
                    title: const Text('Refresh Metrics'),
                    subtitle: const Text('Update performance data'),
                    trailing: const Icon(Icons.refresh),
                    onTap: () {
                      setState(() {
                        // Trigger rebuild to refresh metrics
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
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
                  Consumer<AuthProvider>(
                    builder: (context, auth_provider, child) {
                      return ListTile(
                        leading: Icon(
                          Icons.person,
                          color: AppTheme.gold_primary,
                        ),
                        title: const Text('Profile'),
                        subtitle: Text(auth_provider.user_email ?? 'Not logged in'),
                        onTap: () {
                          // TODO: Implement profile management
                        },
                      );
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

  void _show_mailboxes_dialog(List<String> mailboxes) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Available Mailboxes'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: mailboxes.length,
            itemBuilder: (context, index) {
              final mailbox = mailboxes[index];
              return ListTile(
                leading: Icon(
                  _get_mailbox_icon(mailbox),
                  color: AppTheme.gold_primary,
                ),
                title: Text(mailbox),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  IconData _get_mailbox_icon(String mailbox) {
    final mailbox_upper = mailbox.toUpperCase();
    
    switch (mailbox_upper) {
      case 'INBOX':
        return Icons.inbox;
      case 'SENT':
      case 'SENT ITEMS':
      case 'SENT MAIL':
        return Icons.send;
      case 'DRAFTS':
      case 'DRAFT':
        return Icons.edit;
      case 'TRASH':
      case 'DELETED ITEMS':
      case 'DELETED':
        return Icons.delete;
      case 'JUNK':
      case 'SPAM':
      case 'BULK MAIL':
        return Icons.report;
      case 'ARCHIVE':
      case 'ARCHIVED':
        return Icons.archive;
      case 'OUTBOX':
        return Icons.outbox;
      case 'ALL MAIL':
      case 'ALL':
        return Icons.all_inbox;
      default:
        // Check if it contains common words to assign appropriate icons
        if (mailbox_upper.contains('SENT')) return Icons.send;
        if (mailbox_upper.contains('DRAFT')) return Icons.edit;
        if (mailbox_upper.contains('TRASH') || mailbox_upper.contains('DELETED')) return Icons.delete;
        if (mailbox_upper.contains('JUNK') || mailbox_upper.contains('SPAM')) return Icons.report;
        if (mailbox_upper.contains('ARCHIVE')) return Icons.archive;
        if (mailbox_upper.contains('OUTBOX')) return Icons.outbox;
        if (mailbox_upper.contains('ALL')) return Icons.all_inbox;
        
        return Icons.folder;
    }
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
        content: const Text('Are you sure you want to logout? This will disconnect from the email server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              // Disconnect from email service first
              final email_provider = Provider.of<EmailProvider>(context, listen: false);
              if (email_provider.is_connected) {
                await email_provider.disconnect();
              }
              
              // Then logout from auth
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

  Widget _build_performance_tile() {
    final performance_summary = PerformanceMonitor.instance.get_performance_summary();
    final total_operations = performance_summary['total_operations'] as int;
    final error_rate = performance_summary['error_rate_percent'] as double;
    
    return ListTile(
      leading: Icon(
        Icons.speed,
        color: error_rate > 5.0 ? AppTheme.error_color : AppTheme.success_color,
      ),
      title: const Text('Performance Metrics'),
      subtitle: Text(
        '$total_operations operations | ${error_rate.toStringAsFixed(1)}% error rate'
      ),
      trailing: Icon(
        error_rate > 5.0 ? Icons.warning : Icons.check_circle,
        color: error_rate > 5.0 ? AppTheme.error_color : AppTheme.success_color,
      ),
    );
  }

  Widget _build_memory_tile() {
    final performance_summary = PerformanceMonitor.instance.get_performance_summary();
    final memory_usage = performance_summary['memory_usage'] as Map<String, dynamic>;
    final current_mb = memory_usage['current_mb'] as int;
    final peak_mb = memory_usage['peak_mb'] as int;
    
    Color memory_color = AppTheme.success_color;
    IconData memory_icon = Icons.check_circle;
    
    if (current_mb > 80) {
      memory_color = AppTheme.error_color;
      memory_icon = Icons.warning;
    } else if (current_mb > 60) {
      memory_color = AppTheme.gold_primary;
      memory_icon = Icons.info;
    }
    
    return ListTile(
      leading: Icon(Icons.memory, color: memory_color),
      title: const Text('Memory Usage'),
      subtitle: Text(
        '${current_mb}MB current | ${peak_mb}MB peak'
      ),
      trailing: Icon(memory_icon, color: memory_color),
    );
  }

  Widget _build_error_tile() {
    final error_stats = ErrorHandler.instance.get_error_statistics();
    final total_errors = error_stats['total_errors'] as int;
    final errors_by_severity = error_stats['errors_by_severity'] as Map<String, dynamic>;
    final critical_errors = errors_by_severity['critical'] ?? 0;
    final high_errors = errors_by_severity['high'] ?? 0;
    
    Color error_color = AppTheme.success_color;
    IconData error_icon = Icons.check_circle;
    
    if (critical_errors > 0 || high_errors > 5) {
      error_color = AppTheme.error_color;
      error_icon = Icons.warning;
    } else if (total_errors > 10) {
      error_color = AppTheme.gold_primary;
      error_icon = Icons.info;
    }
    
    return ListTile(
      leading: Icon(Icons.error_outline, color: error_color),
      title: const Text('Error Statistics'),
      subtitle: Text(
        '$total_errors total errors | $critical_errors critical'
      ),
      trailing: Icon(error_icon, color: error_color),
    );
  }

  Widget _build_health_score_tile() {
    // This would get the health score from EmailService if available
    // For now, we'll show a placeholder
    return ListTile(
      leading: Icon(Icons.health_and_safety, color: AppTheme.gold_primary),
      title: const Text('System Health'),
      subtitle: const Text('Overall system health status'),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.success_color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'GOOD',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _show_performance_report_dialog() {
    final performance_summary = PerformanceMonitor.instance.get_performance_summary();
    final error_stats = ErrorHandler.instance.get_error_statistics();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Performance Report'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _build_report_section('Performance Summary', performance_summary),
                const SizedBox(height: 16),
                _build_report_section('Error Statistics', error_stats),
                const SizedBox(height: 16),
                _build_memory_trends_section(),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              PerformanceMonitor.instance.reset_metrics();
              ErrorHandler.instance.clear_error_history();
              Navigator.pop(context);
              setState(() {
                // Refresh the UI
              });
            },
            child: const Text('Reset Metrics'),
          ),
        ],
      ),
    );
  }

  Widget _build_report_section(String title, Map<String, dynamic> data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        ...data.entries.map((entry) {
          if (entry.value is Map) {
            return Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.key}:',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  ...(entry.value as Map).entries.map((subEntry) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text('  ${subEntry.key}: ${subEntry.value}'),
                    );
                  }),
                ],
              ),
            );
          } else {
            return Text('${entry.key}: ${entry.value}');
          }
        }),
      ],
    );
  }

  Widget _build_memory_trends_section() {
    final memory_trends = PerformanceMonitor.instance.get_memory_trends();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Memory Trends',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text('Trend: ${memory_trends['trend']}'),
        Text('Change: ${memory_trends['change_percent']}%'),
        Text('Recent Average: ${memory_trends['recent_average_mb']}MB'),
        Text('Older Average: ${memory_trends['older_average_mb']}MB'),
      ],
    );
  }
} 