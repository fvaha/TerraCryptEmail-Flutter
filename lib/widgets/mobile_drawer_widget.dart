import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/email_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../utils/mail_server_config.dart';
import 'logo_widget.dart';
import '../screens/settings_screen.dart';
import '../utils/mail_config.dart';

class MobileDrawerWidget extends StatelessWidget {
  final bool is_dark;
  final ThemeData theme;
  final Function(String) on_folder_selected;
  final int current_folder_index;
  final VoidCallback on_close;

  const MobileDrawerWidget({
    super.key,
    required this.is_dark,
    required this.theme,
    required this.on_folder_selected,
    required this.current_folder_index,
    required this.on_close,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      height: double.infinity,
      decoration: BoxDecoration(
        color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top section with close button and logo
          _build_top_section(),
          
          // Email folders - take remaining space
          Expanded(
            child: _build_folders_section(),
          ),
          
          // Settings and logout at bottom
          _build_bottom_section(),
        ],
      ),
    );
  }

  Widget _build_top_section() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Close button and logo in same row
          Row(
            children: [
              // Logo and branding
              Expanded(
                child: Row(
                  children: [
                    const LogoWidget(size: 28, show_text: false),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TerraCrypt Mail',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Consumer<AuthProvider>(
                            builder: (context, auth_provider, child) {
                              final user_email = auth_provider.user_email ?? 'user@example.com';
                              return Text(
                                user_email,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Close button - smaller and positioned to the right
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                  size: 20,
                ),
                onPressed: on_close,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _build_folders_section() {
    return Consumer<EmailProvider>(
      builder: (context, email_provider, child) {
        // Use actual mailboxes from server, fallback to config if needed
        final mailboxes = email_provider.is_connected 
            ? email_provider.available_mailboxes 
            : EnvConfig.standard_mailboxes;
        
        // Sort mailboxes with priority order for common folders
        final sorted_mailboxes = _sort_mailboxes_by_priority(mailboxes);
        
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            ...sorted_mailboxes.map((mailbox) => _build_folder_item(
              mailbox,
              _get_mailbox_icon(mailbox),
              sorted_mailboxes.indexOf(mailbox),
              is_dark,
              email_provider,
            )),
          ],
        );
      },
    );
  }

  Widget _build_folder_item(String title, IconData icon, int index, bool is_dark, EmailProvider email_provider) {
    final is_selected = current_folder_index == index;
    final unread_count = title == 'INBOX' ? email_provider.messages.length : 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: is_selected ? AppTheme.gold_primary.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        leading: Icon(
          icon,
          color: is_selected ? AppTheme.gold_primary : (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary),
          size: 18,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: is_selected ? AppTheme.gold_primary : (is_dark ? AppTheme.dark_text : AppTheme.light_text),
            fontWeight: is_selected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 13,
          ),
        ),
        trailing: unread_count > 0 ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppTheme.gold_primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            unread_count.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ) : null,
        onTap: () {
          on_folder_selected(title);
          on_close(); // Close drawer after selection
        },
      ),
    );
  }

  Widget _build_bottom_section() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Settings option
          Builder(
            builder: (context) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.settings,
                color: AppTheme.gold_primary,
                size: 18,
              ),
              title: Text(
                'Settings',
                style: TextStyle(
                  color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                on_close(); // Close drawer before navigation
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Logout button
          Builder(
            builder: (context) => SizedBox(
              width: double.infinity,
              height: 40,
              child: ElevatedButton.icon(
                onPressed: () {
                  final auth_provider = Provider.of<AuthProvider>(context, listen: false);
                  auth_provider.logout();
                },
                icon: const Icon(Icons.logout, size: 16),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.error_color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _sort_mailboxes_by_priority(List<String> mailboxes) {
    final priority_order = EnvConfig.get_folder_priority_order();
    final sorted_list = <String>[];

    // First add priority folders in order
    for (final priority in priority_order) {
      final found_mailbox = mailboxes.where(
        (m) => EnvConfig.normalize_folder_name(m) == priority,
      ).firstOrNull;
      if (found_mailbox != null) {
        sorted_list.add(found_mailbox);
      }
    }

    // Add any other mailboxes that might exist but are not in the priority order
    final remaining_mailboxes = mailboxes.where((m) => 
      !priority_order.contains(EnvConfig.normalize_folder_name(m))
    );
    sorted_list.addAll(remaining_mailboxes);

    return sorted_list;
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
}
