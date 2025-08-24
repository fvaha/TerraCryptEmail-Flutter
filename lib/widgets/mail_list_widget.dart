import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../providers/email_provider.dart';
import '../models/email_message.dart';
import '../utils/theme.dart';
import '../screens/message_detail_screen.dart';

class MailListWidget extends StatelessWidget {
  final bool is_dark;
  final ThemeData theme;
  final bool is_desktop;
  final bool is_tablet;
  final bool is_mobile;
  final List<String> selected_message_ids; // Changed from single selected_message to list of IDs
  final Function(EmailMessage) on_message_selected;
  final TextEditingController? search_controller;

  const MailListWidget({
    super.key,
    required this.is_dark,
    required this.theme,
    required this.is_desktop,
    required this.is_tablet,
    required this.is_mobile,
    required this.selected_message_ids, // Changed parameter name
    required this.on_message_selected,
    this.search_controller,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: (is_dark ? AppTheme.dark_surface : AppTheme.light_surface).withValues(alpha: 0.8),
            border: Border(
              right: (is_desktop || is_tablet) ? BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1.5,
              ) : BorderSide.none,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 15,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // Search bar at the top
              _build_search_bar(context),
              
              // Bulk actions toolbar (only show when messages are selected)
              Consumer<EmailProvider>(
                builder: (context, email_provider, child) {
                  if (selected_message_ids.length > 1) {
                    return _build_bulk_actions_toolbar(context, email_provider, is_dark);
                  }
                  return const SizedBox.shrink();
                },
              ),
              
              // Messages list
              Expanded(
                child: Consumer<EmailProvider>(
                  builder: (context, email_provider, child) {
                    if (!email_provider.is_connected) {
                      return _build_error_view(email_provider, is_dark);
                    }

                    if (email_provider.error_message != null) {
                      return _build_error_view(email_provider, is_dark);
                    }

                    if (email_provider.messages.isEmpty) {
                      return _build_empty_messages_view(is_dark);
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: email_provider.messages.length,
                      itemBuilder: (context, index) {
                        final message = email_provider.messages[index];
                        return _build_message_tile(message, email_provider, is_desktop, is_tablet, is_mobile);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build_search_bar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: TextField(
        controller: search_controller,
        onChanged: (value) {
          // Get the email provider and set search query
          final email_provider = Provider.of<EmailProvider>(context, listen: false);
          email_provider.set_search_query(value);
        },
        decoration: InputDecoration(
          hintText: 'Search emails...',
          hintStyle: TextStyle(
            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
          ),
          filled: true,
          fillColor: (is_dark ? AppTheme.dark_card : AppTheme.light_card).withValues(alpha: 0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        style: TextStyle(
          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _build_bulk_actions_toolbar(BuildContext context, EmailProvider email_provider, bool is_dark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: (is_dark ? AppTheme.dark_surface : AppTheme.light_surface).withValues(alpha: 0.9),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: selected_message_ids.length == email_provider.messages.length,
            onChanged: (value) {
              if (value == true) {
                email_provider.select_all_messages();
              } else {
                email_provider.deselect_all_messages();
              }
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${selected_message_ids.length} selected',
              style: TextStyle(
                color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                fontSize: 14,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              email_provider.bulk_delete();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.error_color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Delete'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              email_provider.bulk_move_to_folder('Junk');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.warning_color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Junk'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              email_provider.deselect_all_messages();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  Widget _build_error_view(EmailProvider email_provider, bool is_dark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.error_color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.error_color.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.error_outline,
                  size: 48,
                  color: AppTheme.error_color,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Connection Error',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Not connected to email server',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_empty_messages_view(bool is_dark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.inbox_outlined,
                  size: 48,
                  color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No messages found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your inbox is empty',
            style: TextStyle(
              fontSize: 14,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_message_tile(EmailMessage message, EmailProvider email_provider, bool is_desktop, bool is_tablet, bool is_mobile) {
    // Fix selection logic to use the selected_message_ids list
    final is_selected = selected_message_ids.contains(message.id);
    
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              // Fix: use message.id instead of message.uid, and pass correct folder
              email_provider.delete_message(message.id, email_provider.current_folder);
            },
            backgroundColor: AppTheme.error_color,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
          SlidableAction(
            onPressed: (context) {
              // Fix: use message.id instead of message.uid
              email_provider.move_to_folder(message.id, 'Junk');
            },
            backgroundColor: AppTheme.warning_color,
            foregroundColor: Colors.white,
            icon: Icons.report,
            label: 'Junk',
          ),
        ],
      ),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              // Fix: use message.id instead of message.uid, and pass correct folder
              email_provider.mark_as_read(message.id, email_provider.current_folder);
            },
            backgroundColor: AppTheme.gold_primary,
            foregroundColor: Colors.black,
            icon: Icons.mark_email_read,
            label: 'Read',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: is_selected 
              ? AppTheme.gold_primary.withValues(alpha: 0.1)
              : (is_dark ? AppTheme.dark_surface : AppTheme.light_surface),
          borderRadius: BorderRadius.circular(12),
          border: is_selected ? Border.all(
            color: AppTheme.gold_primary,
            width: 2,
          ) : Border.all(
            color: Colors.grey.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Builder(
          builder: (context) => ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: SizedBox(
              width: 40,
              height: 40,
              child: CircleAvatar(
                radius: 20,
                backgroundColor: AppTheme.gold_primary.withValues(alpha: 0.2),
                child: Text(
                  message.from.isNotEmpty ? message.from[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: AppTheme.gold_primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            title: Text(
              message.subject.isNotEmpty ? message.subject : 'No Subject',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: is_selected 
                    ? Colors.black
                    : (is_dark ? AppTheme.dark_text : AppTheme.light_text),
                fontSize: 15,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  message.from,
                  style: TextStyle(
                    color: is_selected 
                        ? Colors.black.withValues(alpha: 0.8)
                        : (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _get_message_preview(message),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: is_selected 
                        ? Colors.black.withValues(alpha: 0.7)
                        : (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            trailing: SizedBox(
              width: 80,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _format_message_date(message.date),
                    style: TextStyle(
                      color: is_selected 
                          ? Colors.black.withValues(alpha: 0.8)
                          : (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            onTap: () {
              // For single message viewing, select only this message
              email_provider.select_single_message_for_viewing(message.id);
              
              if (is_mobile) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MessageDetailScreen(message: message),
                  ),
                );
              } else {
                on_message_selected(message);
              }
            },
            onLongPress: () {
              // Long press to toggle multiple selection mode
              email_provider.toggle_message_selection(message.id);
            },
          ),
        ),
      ),
    );
  }

  String _get_message_preview(EmailMessage message) {
    if (message.body.isNotEmpty) {
      String preview = message.body.replaceAll(RegExp(r'<[^>]*>'), '');
      if (preview.length > 80) {
        return '${preview.substring(0, 80)}...';
      }
      return preview;
    }
    return '(No content)';
  }

  String _format_message_date(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('E').format(date);
    } else {
      return DateFormat('MMM dd').format(date);
    }
  }
}
