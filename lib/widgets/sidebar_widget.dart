import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../providers/email_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/contacts_provider.dart';
import '../utils/theme.dart';
import '../utils/mail_config.dart';
import '../utils/mail_server_config.dart';
import 'logo_widget.dart';
import '../screens/settings_screen.dart';
import '../screens/contacts_screen.dart';

class SidebarWidget extends StatelessWidget {
  final bool is_dark;
  final ThemeData theme;
  final bool is_mobile;
  final Function(String) on_folder_selected;
  final int current_folder_index;
  final VoidCallback? on_create_mail; // Add callback for create mail

  const SidebarWidget({
    super.key,
    required this.is_dark,
    required this.theme,
    required this.is_mobile,
    required this.on_folder_selected,
    required this.current_folder_index,
    this.on_create_mail, // Add callback parameter
  });

  @override
  Widget build(BuildContext context) {
    final sidebar_width = is_mobile ? 260.0 : 280.0;
    
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: sidebar_width,
          decoration: BoxDecoration(
            color: (is_dark ? AppTheme.dark_surface : AppTheme.light_surface).withValues(alpha: 0.8),
            border: Border(
              right: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(5, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // Logo and branding
              _build_logo_section(),
              
              // Create new mail button (only for web/desktop)
              if (!is_mobile) _build_create_mail_button(context),
              
              // Email folders
              Expanded(
                child: _build_folders_section(),
              ),
              
              // Settings option below mail folders
              _build_settings_section(),
              
              // Logout option below settings
              _build_logout_section(),
              
              // Contacts section
              _build_contacts_section(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build_logo_section() {
    return Container(
      padding: EdgeInsets.all(is_mobile ? 20 : 24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          LogoWidget(size: is_mobile ? 32 : 40, show_text: false),
          SizedBox(width: is_mobile ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TerraCrypt Mail',
                  style: TextStyle(
                    fontSize: is_mobile ? 16 : 18,
                    fontWeight: FontWeight.w600,
                    color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                  ),
                ),
                SizedBox(height: is_mobile ? 4 : 6),
                // User's email below title
                Consumer<AuthProvider>(
                  builder: (context, auth_provider, child) {
                    final user_email = auth_provider.user_email ?? 'user@example.com';
                    return Text(
                      user_email,
                      style: TextStyle(
                        fontSize: is_mobile ? 11 : 13,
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
    );
  }

  Widget _build_create_mail_button(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextButton(
        onPressed: on_create_mail ?? () {
          // Fallback: show a message if no callback is provided
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Create new mail is not available'),
              duration: Duration(seconds: 2),
            ),
          );
        },
        style: TextButton.styleFrom(
          foregroundColor: is_dark ? AppTheme.dark_text : Colors.black,
          backgroundColor: is_dark 
              ? AppTheme.gold_primary.withValues(alpha: 0.15)
              : AppTheme.gold_primary.withValues(alpha: 0.1),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.edit_outlined,
              size: 18,
              color: is_dark ? AppTheme.dark_text : Colors.black,
            ),
            const SizedBox(width: 8),
            Text(
              'New Mail',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: is_dark ? AppTheme.dark_text : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_folders_section() {
    return Consumer<EmailProvider>(
      builder: (context, email_provider, child) {
        // Use actual mailboxes from server, fallback to config if needed
        final mailboxes = email_provider.available_mailboxes.isNotEmpty 
            ? email_provider.available_mailboxes 
            : EnvConfig.standard_mailboxes;
        
        // Sort mailboxes with priority order for common folders
        final sorted_mailboxes = _sort_mailboxes_by_priority(mailboxes);
        
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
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
    // Use the actual current folder name for selection (case-sensitive)
    final is_selected = email_provider.current_folder == title;
    final unread_count = email_provider.mailbox_message_counts[title] ?? 0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: is_selected 
            ? AppTheme.gold_primary.withValues(alpha: 0.2) 
            : (is_dark ? AppTheme.dark_card.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.1)),
        borderRadius: BorderRadius.circular(12),
        border: is_dark && !is_selected 
            ? Border.all(color: Colors.white.withValues(alpha: 0.1), width: 0.5)
            : null,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: is_selected 
              ? Colors.black 
              : (is_dark ? AppTheme.dark_text : AppTheme.light_text_secondary),
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: is_selected 
                ? Colors.black 
                : (is_dark ? AppTheme.dark_text : AppTheme.light_text),
            fontWeight: is_selected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        trailing: unread_count > 0 ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.gold_primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            unread_count.toString(),
            style: const TextStyle(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ) : null,
        onTap: () {
          on_folder_selected(title);
        },
      ),
    );
  }

  Widget _build_settings_section() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Builder(
        builder: (context) => Container(
          decoration: BoxDecoration(
            color: is_dark ? AppTheme.dark_card.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: is_dark 
                ? Border.all(color: Colors.white.withValues(alpha: 0.1), width: 0.5)
                : null,
          ),
          child: ListTile(
            leading: Icon(
              Icons.settings,
              color: AppTheme.gold_primary,
              size: 20,
            ),
            title: Text(
              'Settings',
              style: TextStyle(
                color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _build_logout_section() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Builder(
        builder: (context) => Container(
          decoration: BoxDecoration(
            color: is_dark ? AppTheme.dark_card.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: is_dark 
                ? Border.all(color: Colors.white.withValues(alpha: 0.1), width: 0.5)
                : null,
          ),
          child: ListTile(
            leading: Icon(
              Icons.logout,
              color: AppTheme.error_color,
              size: 20,
            ),
            title: Text(
              'Logout',
              style: TextStyle(
                color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            onTap: () {
              final auth_provider = Provider.of<AuthProvider>(context, listen: false);
              auth_provider.logout();
            },
          ),
        ),
      ),
    );
  }

  Widget _build_contacts_section() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.grey.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        color: is_dark ? AppTheme.dark_card.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.02),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.people,
                color: AppTheme.gold_primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Contacts',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Consumer<ContactsProvider>(
            builder: (context, contacts_provider, child) {
              final contacts = contacts_provider.contacts.take(3).toList();
              if (contacts.isNotEmpty) {
                return Column(
                  children: contacts.map((contact) => _build_contact_item(contact, is_dark)).toList(),
                );
              } else {
                return Text(
                  'No contacts yet',
                  style: TextStyle(
                    color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          Builder(
            builder: (context) => Container(
              decoration: BoxDecoration(
                color: is_dark ? AppTheme.dark_card.withValues(alpha: 0.3) : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: is_dark 
                    ? Border.all(color: Colors.white.withValues(alpha: 0.1), width: 0.5)
                    : null,
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ContactsScreen(),
                    ),
                  );
                },
                child: Text(
                  'View all contacts',
                  style: TextStyle(
                    color: is_dark ? AppTheme.dark_text : AppTheme.gold_primary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_contact_item(dynamic contact, bool is_dark) {
    final name = contact.name ?? 'Unknown';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppTheme.gold_primary.withValues(alpha: 0.2),
            child: Text(
              initial,
              style: TextStyle(
                color: AppTheme.gold_primary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Online',
                  style: TextStyle(
                    color: AppTheme.success_color,
                    fontSize: 12,
                  ),
                ),
              ],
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
