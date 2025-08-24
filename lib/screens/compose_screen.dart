import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/email_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/contacts_provider.dart';
import '../models/email_message.dart';
import '../models/contact.dart';
import '../utils/file_picker_helper.dart';
import '../utils/theme.dart';
import '../widgets/email_editor.dart';
import '../widgets/contact_suggestion_field.dart';
import 'contacts_screen.dart';
import 'package:enough_mail/enough_mail.dart';

class ComposeScreen extends StatefulWidget {
  final EmailMessage? reply_to;
  final EmailMessage? forward_from;

  const ComposeScreen({
    super.key,
    this.reply_to,
    this.forward_from,
  });

  @override
  State<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends State<ComposeScreen> {
  final _subject_controller = TextEditingController();
  final _to_controller = TextEditingController();
  final _cc_controller = TextEditingController();
  final _bcc_controller = TextEditingController();
  
  List<String> _attachments = [];
  String _html_content = '';
  bool _is_loading = false;
  bool _show_cc = false;
  bool _show_bcc = false;

  @override
  void initState() {
    super.initState();
    _initialize_message();
    _load_contacts();
  }

  void _initialize_message() {
    if (widget.reply_to != null) {
      _subject_controller.text = 'Re: ${widget.reply_to!.subject}';
      _to_controller.text = widget.reply_to!.from;
    } else if (widget.forward_from != null) {
      _subject_controller.text = 'Fwd: ${widget.forward_from!.subject}';
      _to_controller.text = '';
    }
  }

  Future<void> _load_contacts() async {
    final contacts_provider = Provider.of<ContactsProvider>(context, listen: false);
    await contacts_provider.load_contacts();
  }

  @override
  void dispose() {
    _subject_controller.dispose();
    _to_controller.dispose();
    _cc_controller.dispose();
    _bcc_controller.dispose();
    super.dispose();
  }

  Future<void> _send_message() async {
    if (_to_controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter recipient email')),
      );
      return;
    }

    if (_subject_controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter subject')),
      );
      return;
    }

    setState(() {
      _is_loading = true;
    });

    try {
      final auth_provider = Provider.of<AuthProvider>(context, listen: false);
      final email_provider = Provider.of<EmailProvider>(context, listen: false);

      final message = EmailMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        subject: _subject_controller.text.trim(),
        body: _html_content,
        from: auth_provider.user_email ?? '',
        to: _to_controller.text.isNotEmpty 
            ? _to_controller.text.split(',').map((e) => e.trim()).toList() 
            : [],
        cc: _cc_controller.text.isNotEmpty 
            ? _cc_controller.text.split(',').map((e) => e.trim()).toList() 
            : [],
        bcc: _bcc_controller.text.isNotEmpty 
            ? _bcc_controller.text.split(',').map((e) => e.trim()).toList() 
            : [],
        date: DateTime.now(),
        folder: 'Drafts',
        uid: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now().millisecondsSinceEpoch,
        attachments: _attachments.map((path) => {
            'name': path.split('/').last,
            'size': 0,
            'type': 'application/octet-stream',
          }).toList(),
        message_id: '',
        encoding: '',
      );

      await email_provider.send_email(message);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message sent successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending message: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _is_loading = false;
        });
      }
    }
  }

  Future<void> _add_attachment() async {
    try {
      final files = await FilePickerHelper.pick_multiple_files();
      if (files.isNotEmpty) {
        setState(() {
          _attachments.addAll(files.map((file) => file.path));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file: $e')),
        );
      }
    }
  }

  void _remove_attachment(int index) {
    setState(() {
      _attachments.removeAt(index);
    });
  }

  void _add_contact_from_contacts() async {
    final contact = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (context) => const ContactsScreen(),
      ),
    );
    
    if (contact != null) {
      setState(() {
        if (_to_controller.text.isNotEmpty) {
          _to_controller.text += ', ${contact.email}';
        } else {
          _to_controller.text = contact.email;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    final screen_width = MediaQuery.of(context).size.width;
    final is_desktop = screen_width > 1024;
    
    return Scaffold(
      backgroundColor: is_dark ? AppTheme.dark_background : AppTheme.light_background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        foregroundColor: is_dark ? AppTheme.dark_text : AppTheme.light_text,
        title: Text(
          widget.reply_to != null ? 'Reply' : (widget.forward_from != null ? 'Forward' : 'New Message'),
          style: TextStyle(
            fontSize: is_desktop ? 18 : 16,
            fontWeight: FontWeight.w600,
            color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _is_loading ? null : _send_message,
            icon: _is_loading 
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(
                    Icons.send, 
                    size: 20,
                    color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                  ),
            tooltip: 'Send',
          ),
        ],
      ),
      body: Column(
        children: [
          // Compact header section
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(is_desktop ? 20 : 16),
            decoration: BoxDecoration(
              color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
              border: Border(
                bottom: BorderSide(
                  color: is_dark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              children: [
                // To field
                ContactSuggestionField(
                  controller: _to_controller,
                  label: 'To',
                  icon: Icons.person,
                  is_dark: is_dark,
                  on_contact_pick: _add_contact_from_contacts,
                ),
                
                const SizedBox(height: 12),
                
                // CC and BCC toggle row
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _show_cc = !_show_cc;
                          if (!_show_cc) _cc_controller.clear();
                        });
                      },
                      icon: Icon(
                        _show_cc ? Icons.expand_less : Icons.expand_more,
                        size: 16,
                        color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                      ),
                      label: Text(
                        'CC',
                        style: TextStyle(
                          fontSize: 14,
                          color: _show_cc 
                              ? AppTheme.gold_primary 
                              : (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary),
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                      ),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _show_bcc = !_show_bcc;
                          if (!_show_bcc) _bcc_controller.clear();
                        });
                      },
                      icon: Icon(
                        _show_bcc ? Icons.expand_less : Icons.expand_more,
                        size: 16,
                        color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                      ),
                      label: Text(
                        'BCC',
                        style: TextStyle(
                          fontSize: 14,
                          color: _show_bcc 
                              ? AppTheme.gold_primary 
                              : (is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary),
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                      ),
                    ),
                  ],
                ),
                
                // CC field (expandable)
                if (_show_cc) ...[
                  const SizedBox(height: 8),
                  ContactSuggestionField(
                    controller: _cc_controller,
                    label: '',
                    icon: Icons.people,
                    is_dark: is_dark,
                    on_contact_pick: _add_contact_from_contacts,
                  ),
                ],
                
                // BCC field (expandable)
                if (_show_bcc) ...[
                  const SizedBox(height: 8),
                  ContactSuggestionField(
                    controller: _bcc_controller,
                    label: '',
                    icon: Icons.people_outline,
                    is_dark: is_dark,
                    on_contact_pick: _add_contact_from_contacts,
                  ),
                ],
                
                const SizedBox(height: 12),
                
                // Subject field
                ContactSuggestionField(
                  controller: _subject_controller,
                  label: 'Subject',
                  icon: Icons.subject,
                  is_dark: is_dark,
                ),
              ],
            ),
          ),
          
          // Message content section
          Expanded(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(is_desktop ? 20 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Content header with attachment button
                  Row(
                    children: [
                      Icon(
                        Icons.edit,
                        color: AppTheme.gold_primary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Message',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: _add_attachment,
                        icon: Icon(
                          Icons.attach_file,
                          color: AppTheme.gold_primary,
                          size: 20,
                        ),
                        tooltip: 'Add attachment',
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Email editor
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: is_dark ? Colors.grey.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: is_dark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: EmailEditor(
                        initialValue: _html_content,
                        onChanged: (content) {
                          setState(() {
                            _html_content = content;
                          });
                        },
                        hint: 'Compose your message...',
                      ),
                    ),
                  ),
                  
                  // Attachments list (compact)
                  if (_attachments.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: is_dark ? Colors.grey.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: is_dark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.attach_file,
                                color: AppTheme.gold_primary,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Attachments (${_attachments.length})',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...(_attachments.asMap().entries.map((entry) {
                            final index = entry.key;
                            final attachment = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: is_dark ? Colors.grey.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.insert_drive_file,
                                    color: AppTheme.gold_primary,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      attachment.split('/').last,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _remove_attachment(index),
                                    icon: Icon(
                                      Icons.close,
                                      color: AppTheme.error_color,
                                      size: 16,
                                    ),
                                    tooltip: 'Remove attachment',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            );
                          })),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper function to show compose modal
void showComposeModal(BuildContext context, {EmailMessage? reply_to, EmailMessage? forward_from}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => Material(
      child: ComposeScreen(
        reply_to: reply_to,
        forward_from: forward_from,
      ),
    ),
  );
} 