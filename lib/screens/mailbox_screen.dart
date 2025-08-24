import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/email_provider.dart';
import '../utils/theme.dart';
import '../utils/mail_config.dart';
import '../widgets/sidebar_widget.dart';
import '../widgets/mail_list_widget.dart';
import '../widgets/mail_detail_widget.dart';
import '../widgets/mobile_drawer_widget.dart';
import '../models/email_message.dart';
import 'compose_screen.dart';

class MailboxScreen extends StatefulWidget {
  const MailboxScreen({super.key});

  @override
  State<MailboxScreen> createState() => _MailboxScreenState();
}

class _MailboxScreenState extends State<MailboxScreen> {
  final _search_controller = TextEditingController();
  int _current_index = 0;
  bool _is_sidebar_open = false;
  EmailMessage? _selected_message;

  @override
  void initState() {
    super.initState();
    print('MailboxScreen: Initializing...');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('MailboxScreen: Post frame callback, checking email provider...');
      final email_provider = Provider.of<EmailProvider>(context, listen: false);
      print('MailboxScreen: EmailProvider is_connected: ${email_provider.is_connected}');
      
      // Check if we have stored credentials and try to reconnect
      if (!email_provider.is_connected) {
        print('MailboxScreen: Email provider not connected, attempting to reconnect...');
        _reconnect_if_needed();
      } else {
        print('MailboxScreen: Email provider connected, fetching messages...');
        email_provider.fetch_messages();
      }
    });
  }

  Future<void> _reconnect_if_needed() async {
    try {
      final auth_provider = Provider.of<AuthProvider>(context, listen: false);
      final email_provider = Provider.of<EmailProvider>(context, listen: false);
      
      if (auth_provider.user_email != null && auth_provider.user_password != null) {
        print('MailboxScreen: Attempting to reconnect with stored credentials...');
        await email_provider.connect_with_default_config(
          auth_provider.user_email!,
          auth_provider.user_password!,
        );
      } else {
        print('MailboxScreen: No stored credentials found');
      }
    } catch (e) {
      print('MailboxScreen: Reconnection failed: $e');
    }
  }

  @override
  void dispose() {
    _search_controller.dispose();
    super.dispose();
  }

  void _on_folder_selected(String folder_name) {
    final email_provider = Provider.of<EmailProvider>(context, listen: false);
    print('MailboxScreen: Folder selected: $folder_name');
    
    // Update the current folder index for UI state (optional, since sidebar now uses folder names)
    final mailboxes = email_provider.available_mailboxes;
    final folder_index = mailboxes.indexOf(folder_name);
    if (folder_index != -1) {
      setState(() {
        _current_index = folder_index;
      });
    }
    
    // The set_current_folder method will automatically fetch messages
    email_provider.set_current_folder(folder_name);
  }

  void _on_message_selected(EmailMessage message) {
    setState(() {
      _selected_message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    final screen_width = MediaQuery.of(context).size.width;
    final is_desktop = screen_width > 1024;
    final is_tablet = screen_width > 768 && screen_width <= 1024;
    final is_mobile = screen_width <= 768;
    
    return Scaffold(
      backgroundColor: is_dark ? AppTheme.dark_background : AppTheme.light_background,
      body: Stack(
        children: [
          Row(
            children: [
              // Left Sidebar
              if (is_desktop || is_tablet) SidebarWidget(
                is_dark: is_dark,
                theme: theme,
                is_mobile: is_mobile,
                on_folder_selected: _on_folder_selected,
                current_folder_index: _current_index,
                on_create_mail: () => showComposeModal(context), // Add create mail callback
              ),
              
              // Main Content Area
              Expanded(
                child: _build_main_content(is_dark, theme, is_desktop, is_tablet, is_mobile),
              ),
            ],
          ),
          
          // Mobile Drawer Overlay - positioned on the left
          if (is_mobile && _is_sidebar_open) ...[
            // Backdrop
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _is_sidebar_open = false;
                  });
                },
                child: Container(
                  color: Colors.black.withValues(alpha: 0.3),
                ),
              ),
            ),
            // Drawer on the left
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: MobileDrawerWidget(
                is_dark: is_dark,
                theme: theme,
                on_folder_selected: _on_folder_selected,
                current_folder_index: _current_index,
                on_close: () {
                  setState(() {
                    _is_sidebar_open = false;
                  });
                },
              ),
            ),
          ],
        ],
      ),
      floatingActionButton: is_mobile ? ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: FloatingActionButton(
            onPressed: () {
              showComposeModal(context);
            },
            backgroundColor: AppTheme.gold_primary.withValues(alpha: 0.9),
            foregroundColor: Colors.black,
            elevation: 0,
            child: const Icon(Icons.edit, size: 24),
          ),
        ),
      ) : null,
    );
  }

  Widget _build_main_content(bool is_dark, ThemeData theme, bool is_desktop, bool is_tablet, bool is_mobile) {
    return Column(
      children: [
        // Compact mobile header
        if (is_mobile) _build_mobile_header(is_dark, theme),
        
        // Main content area
        Expanded(
          child: Row(
            children: [
              // Message list
              Expanded(
                flex: is_desktop ? 2 : 1,
                child: Consumer<EmailProvider>(
                  builder: (context, email_provider, child) {
                    return MailListWidget(
                      is_dark: is_dark,
                      theme: theme,
                      is_desktop: is_desktop,
                      is_tablet: is_tablet,
                      is_mobile: is_mobile,
                      selected_message_ids: email_provider.selected_messages, // Use EmailProvider's selected_messages
                      on_message_selected: _on_message_selected,
                      search_controller: _search_controller,
                    );
                  },
                ),
              ),
              
              // Message detail (only on desktop/tablet)
              if (is_desktop || is_tablet) Expanded(
                flex: is_desktop ? 3 : 2,
                child: Consumer<EmailProvider>(
                  builder: (context, email_provider, child) {
                    return MailDetailWidget(
                      is_dark: is_dark,
                      theme: theme,
                      selected_message_ids: email_provider.selected_messages, // Use EmailProvider's selected_messages
                      available_messages: email_provider.messages, // Pass available messages
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _build_mobile_header(bool is_dark, ThemeData theme) {
    return Container(
      height: 50,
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
          // Menu button
          IconButton(
            icon: Icon(
              Icons.menu,
              color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
            ),
            onPressed: () {
              setState(() {
                _is_sidebar_open = !_is_sidebar_open;
              });
            },
          ),
          
          // App title
          Expanded(
            child: Text(
              'TerraCrypt Mail',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 