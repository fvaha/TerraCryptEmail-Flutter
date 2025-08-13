import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../providers/email_provider.dart';
import '../providers/auth_provider.dart';
import '../models/email_message.dart';
import '../utils/theme.dart';
import '../widgets/logo_widget.dart';
import 'compose_screen.dart';
import 'message_detail_screen.dart';
import 'settings_screen.dart';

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final email_provider = Provider.of<EmailProvider>(context, listen: false);
      email_provider.fetch_messages();
    });
  }

  @override
  void dispose() {
    _search_controller.dispose();
    super.dispose();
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
      appBar: AppBar(
        elevation: 0,
        backgroundColor: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        foregroundColor: is_dark ? AppTheme.dark_text : AppTheme.light_text,
        leading: is_mobile ? IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            setState(() {
              _is_sidebar_open = !_is_sidebar_open;
            });
          },
        ) : null,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoWidget(size: 32, show_text: false),
            const SizedBox(width: 12),
            Text(
              'TerraCrypt Mail',
              style: TextStyle(
                fontSize: is_desktop ? 28 : 24,
                fontWeight: FontWeight.w600,
                color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: EmailSearchDelegate(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final email_provider = Provider.of<EmailProvider>(context, listen: false);
              email_provider.fetch_messages();
            },
          ),
          if (is_mobile) IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
          if (is_mobile) PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'logout') {
                final auth_provider = Provider.of<AuthProvider>(context, listen: false);
                auth_provider.logout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          // Main content area (always visible)
          _build_main_content(is_dark, theme, is_desktop, is_tablet, is_mobile),
          
          // Sidebar for desktop/tablet
          if (is_desktop || is_tablet) _build_sidebar(is_dark, theme),
          
          // Mobile drawer overlay
          if (is_mobile && _is_sidebar_open) ...[
            // Semi-transparent overlay
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _is_sidebar_open = false;
                  });
                },
                child: Container(
                  color: Colors.black.withOpacity(0.2),
                ),
              ),
            ),
            // Drawer
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: _build_mobile_drawer(is_dark, theme),
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showComposeModal(context);
        },
        backgroundColor: AppTheme.gold_primary,
        foregroundColor: Colors.black,
        elevation: 4,
        child: const Icon(Icons.edit),
      ),
    );
  }

  Widget _build_sidebar(bool is_dark, ThemeData theme) {
    final auth_provider = Provider.of<AuthProvider>(context, listen: false);
    final user_email = auth_provider.user_email ?? 'Unknown User';
    final user_name = auth_provider.user_name ?? 'U';
    final user_initial = user_name.isNotEmpty ? user_name[0].toUpperCase() : 'U';
    
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        border: Border(
          right: BorderSide(
            color: Colors.grey.withOpacity(0.3),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // User profile section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.gold_primary.withOpacity(0.2),
                  child: Text(
                    user_initial,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.gold_primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user_email,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                        ),
                      ),
                      Text(
                        'Online',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.success_color,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings, size: 20),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Folder navigation
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _build_sidebar_item('Inbox', Icons.inbox, 0, is_dark, theme),
                _build_sidebar_item('Sent', Icons.send, 1, is_dark, theme),
                _build_sidebar_item('Drafts', Icons.edit, 2, is_dark, theme),
                _build_sidebar_item('Trash', Icons.delete, 3, is_dark, theme),
                _build_sidebar_item('Junk', Icons.report, 4, is_dark, theme),
                const Divider(height: 32),
                _build_sidebar_item('Logout', Icons.logout, -1, is_dark, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_mobile_drawer(bool is_dark, ThemeData theme) {
    final auth_provider = Provider.of<AuthProvider>(context, listen: false);
    final user_email = auth_provider.user_email ?? 'Unknown User';
    final user_name = auth_provider.user_name ?? 'U';
    final user_initial = user_name.isNotEmpty ? user_name[0].toUpperCase() : 'U';
    
    return Container(
      width: 250,
      height: double.infinity,
      decoration: BoxDecoration(
        color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // User profile section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.gold_primary.withOpacity(0.2),
                  child: Text(
                    user_initial,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.gold_primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user_email,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                        ),
                      ),
                      Text(
                        'Online',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.success_color,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () {
                    setState(() {
                      _is_sidebar_open = false;
                    });
                  },
                ),
              ],
            ),
          ),
          
          // Folder navigation
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _build_sidebar_item('Inbox', Icons.inbox, 0, is_dark, theme),
                _build_sidebar_item('Sent', Icons.send, 1, is_dark, theme),
                _build_sidebar_item('Drafts', Icons.edit, 2, is_dark, theme),
                _build_sidebar_item('Trash', Icons.delete, 3, is_dark, theme),
                _build_sidebar_item('Junk', Icons.report, 4, is_dark, theme),
                const Divider(height: 32),
                _build_sidebar_item('Logout', Icons.logout, -1, is_dark, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_sidebar_item(String title, IconData icon, int index, bool is_dark, ThemeData theme) {
    final is_selected = _current_index == index;
    final is_logout = index == -1;
    
    return ListTile(
      leading: Icon(
        icon,
        color: is_selected ? AppTheme.gold_primary : (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary),
        size: 20,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: is_selected ? AppTheme.gold_primary : (is_dark ? AppTheme.dark_text : AppTheme.light_text),
          fontWeight: is_selected ? FontWeight.w600 : FontWeight.w500,
          fontSize: 14,
        ),
      ),
      selected: is_selected,
      selectedTileColor: AppTheme.gold_primary.withOpacity(0.1),
      onTap: () {
        if (is_logout) {
          final auth_provider = Provider.of<AuthProvider>(context, listen: false);
          auth_provider.logout();
        } else {
          setState(() {
            _current_index = index;
            _is_sidebar_open = false; // Close mobile drawer
            _selected_message = null; // Clear selection when switching folders
          });
          final email_provider = Provider.of<EmailProvider>(context, listen: false);
          email_provider.set_current_folder(title.toUpperCase());
          email_provider.fetch_messages();
        }
      },
    );
  }

  Widget _build_main_content(bool is_dark, ThemeData theme, bool is_desktop, bool is_tablet, bool is_mobile) {
    return Row(
      children: [
        // Sidebar space for desktop/tablet
        if (is_desktop || is_tablet) SizedBox(width: 280),
        
        // Message list
        Expanded(
          flex: is_desktop ? 2 : 1,
          child: _build_message_list(is_dark, theme, is_desktop, is_tablet, is_mobile),
        ),
        
        // Message detail (only on desktop/tablet)
        if (is_desktop || is_tablet) Expanded(
          flex: is_desktop ? 3 : 2,
          child: _selected_message != null
              ? MessageDetailScreen(message: _selected_message!)
              : _build_empty_detail_view(is_dark, theme),
        ),
      ],
    );
  }

  Widget _build_message_list(bool is_dark, ThemeData theme, bool is_desktop, bool is_tablet, bool is_mobile) {
    return Container(
      decoration: BoxDecoration(
        color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        border: Border(
          right: (is_desktop || is_tablet) ? BorderSide(
            color: Colors.grey.withOpacity(0.3),
            width: 1,
          ) : BorderSide.none,
        ),
      ),
      child: Column(
        children: [
          // Folder header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.withOpacity(0.3),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  _get_folder_name(_current_index),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          
          // Messages list
          Expanded(
            child: Consumer<EmailProvider>(
              builder: (context, email_provider, child) {
                if (email_provider.is_loading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: AppTheme.gold_primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading messages...',
                          style: TextStyle(
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (email_provider.error_message != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppTheme.error_color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.error_outline,
                            size: 48,
                            color: AppTheme.error_color,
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
                            email_provider.error_message!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            email_provider.clear_error();
                            email_provider.fetch_messages();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.gold_primary,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.refresh),
                              SizedBox(width: 8),
                              Text('Retry'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (email_provider.messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.inbox_outlined,
                            size: 48,
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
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
    );
  }

  Widget _build_empty_detail_view(bool is_dark, ThemeData theme) {
    return Container(
      color: is_dark ? AppTheme.dark_background : AppTheme.light_background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.email_outlined,
              size: 64,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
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
    );
  }

  Widget _build_message_tile(EmailMessage message, EmailProvider email_provider, bool is_desktop, bool is_tablet, bool is_mobile) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    final is_selected = _selected_message?.id == message.id;
    
    return Slidable(
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) {
              email_provider.delete_message(message.id);
            },
            backgroundColor: AppTheme.error_color,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
          ),
          SlidableAction(
            onPressed: (context) {
              email_provider.move_to_folder(message.id, 'JUNK');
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
              if (message.is_read) {
                email_provider.mark_as_unread(message.id);
              } else {
                email_provider.mark_as_read(message.id);
              }
            },
            backgroundColor: AppTheme.gold_primary,
            foregroundColor: Colors.black,
            icon: message.is_read ? Icons.mark_email_unread : Icons.mark_email_read,
            label: message.is_read ? 'Unread' : 'Read',
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: is_selected 
              ? AppTheme.gold_primary.withOpacity(0.1)
              : (is_dark ? AppTheme.dark_surface : AppTheme.light_surface),
          borderRadius: BorderRadius.circular(8),
          border: is_selected ? Border.all(
            color: AppTheme.gold_primary,
            width: 2,
          ) : null,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          leading: SizedBox(
            width: 36,
            height: 36,
            child: CircleAvatar(
              radius: 16,
              backgroundColor: message.is_read 
                  ? Colors.grey.withOpacity(0.3) 
                  : AppTheme.gold_primary.withOpacity(0.2),
              child: Text(
                message.from.isNotEmpty ? message.from[0].toUpperCase() : '?',
                style: TextStyle(
                  color: message.is_read 
                      ? (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary)
                      : AppTheme.gold_primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          title: Text(
            message.subject.isNotEmpty ? message.subject : '(No Subject)',
            style: TextStyle(
              fontWeight: message.is_read ? FontWeight.w500 : FontWeight.w600,
              color: message.is_read 
                  ? (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary)
                  : (is_dark ? AppTheme.dark_text : AppTheme.light_text),
              fontSize: 14,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                message.from,
                style: TextStyle(
                  color: message.is_read 
                      ? (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary)
                      : (is_dark ? AppTheme.dark_text : AppTheme.light_text),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _get_message_preview(message),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          trailing: SizedBox(
            width: 60,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (message.is_flagged)
                  Icon(
                    Icons.star,
                    color: AppTheme.gold_primary,
                    size: 12,
                  ),
                Text(
                  _format_message_date(message.date),
                  style: TextStyle(
                    color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (!message.is_read)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.gold_primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
          onTap: () {
            if (is_mobile) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MessageDetailScreen(message: message),
                ),
              );
            } else {
              setState(() {
                // Always select this message, deselect others
                _selected_message = message;
              });
            }
          },
        ),
      ),
    );
  }

  String _get_folder_name(int index) {
    switch (index) {
      case 0: return 'Inbox';
      case 1: return 'Sent';
      case 2: return 'Drafts';
      case 3: return 'Trash';
      case 4: return 'Junk';
      default: return 'Inbox';
    }
  }

  String _get_message_preview(EmailMessage message) {
    if (message.body.isNotEmpty) {
      // Remove HTML tags and get plain text
      String preview = message.body.replaceAll(RegExp(r'<[^>]*>'), '');
      if (preview.length > 50) {
        return '${preview.substring(0, 50)}...';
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

class EmailSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final email_provider = Provider.of<EmailProvider>(context, listen: false);
    email_provider.set_search_query(query);
    
    return Consumer<EmailProvider>(
      builder: (context, email_provider, child) {
        final messages = email_provider.messages;
        
        if (messages.isEmpty) {
          return const Center(child: Text('No messages found'));
        }

        return ListView.builder(
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            return ListTile(
              title: Text(message.subject),
              subtitle: Text(message.from),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MessageDetailScreen(message: message),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(child: Text('Search for messages...'));
  }
} 