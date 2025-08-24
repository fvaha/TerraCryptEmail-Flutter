import 'package:flutter/material.dart';
import 'dart:ui';
import '../models/email_message.dart';
import '../utils/theme.dart';
import '../screens/message_detail_screen.dart';

class MailDetailWidget extends StatelessWidget {
  final bool is_dark;
  final ThemeData theme;
  final List<String> selected_message_ids; // Changed to list of IDs
  final List<EmailMessage> available_messages; // Added to get actual message objects

  const MailDetailWidget({
    super.key,
    required this.is_dark,
    required this.theme,
    required this.selected_message_ids, // Changed parameter name
    required this.available_messages, // Added parameter
  });

  @override
  Widget build(BuildContext context) {
    if (selected_message_ids.isEmpty) {
      return _build_empty_detail_view(is_dark, theme);
    }

    if (selected_message_ids.length > 1) {
      return _build_multiple_selection_view(is_dark, theme, selected_message_ids.length);
    }

    // Single message selected - find it in available messages
    final selected_message = available_messages.firstWhere(
      (msg) => msg.id == selected_message_ids.first,
      orElse: () => EmailMessage(
        id: '',
        subject: 'Message not found',
        body: 'The selected message could not be found.',
        from: 'Unknown',
        to: [],
        date: DateTime.now(),
        folder: '',
        uid: '',
        timestamp: 0,
      ),
    );

    return MessageDetailScreen(message: selected_message);
  }

  Widget _build_empty_detail_view(bool is_dark, ThemeData theme) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          color: (is_dark ? AppTheme.dark_background : AppTheme.light_background).withValues(alpha: 0.8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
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
                        Icons.email_outlined,
                        size: 64,
                        color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select a message',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose a message from the list to view its content',
                  style: TextStyle(
                    fontSize: 14,
                    color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _build_multiple_selection_view(bool is_dark, ThemeData theme, int count) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          color: (is_dark ? AppTheme.dark_background : AppTheme.light_background).withValues(alpha: 0.8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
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
                        Icons.select_all,
                        size: 64,
                        color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '$count messages selected',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Use the action buttons to manage selected messages',
                  style: TextStyle(
                    fontSize: 14,
                    color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
