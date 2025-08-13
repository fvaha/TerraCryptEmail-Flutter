import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/email_provider.dart';
import '../providers/auth_provider.dart';
import '../models/email_message.dart';
import '../models/contact.dart';
import '../utils/file_picker_helper.dart';
import '../utils/theme.dart';
import '../widgets/email_editor.dart';
import 'contacts_screen.dart';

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

  @override
  void dispose() {
    _subject_controller.dispose();
    _to_controller.dispose();
    _cc_controller.dispose();
    _bcc_controller.dispose();
    super.dispose();
  }

  Future<void> _pick_attachments() async {
    try {
      final file_paths = await FilePickerHelper.pickFiles(
        dialogTitle: 'Select attachments',
        allowMultiple: true,
      );

      if (file_paths != null && file_paths.isNotEmpty) {
        setState(() {
          _attachments.addAll(file_paths);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking files: $e')),
      );
    }
  }

  Future<void> _add_contact() async {
    final contact = await Navigator.push<Contact>(
      context,
      MaterialPageRoute(
        builder: (context) => const ContactsScreen(select_mode: true),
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
        subject: _subject_controller.text,
        from: auth_provider.user_email ?? '',
        to: _to_controller.text.split(',').map((e) => e.trim()).toList(),
        cc: _cc_controller.text.isNotEmpty 
            ? _cc_controller.text.split(',').map((e) => e.trim()).toList() 
            : [],
        bcc: _bcc_controller.text.isNotEmpty 
            ? _bcc_controller.text.split(',').map((e) => e.trim()).toList() 
            : [],
        body: _html_content,
        html_body: _html_content,
        date: DateTime.now(),
        is_read: false,
        is_flagged: false,
        labels: [],
        attachments: _attachments.map((path) => EmailAttachment(
          name: path.split('/').last,
          content_type: 'application/octet-stream',
          size: 0,
          data: [],
        )).toList(),
        message_id: '',
        uid: '',
        folder: 'SENT',
      );

      await email_provider.send_message(message);
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message sent successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send message: $e')),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header with close button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.gold_primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.black),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    'Compose Message',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: _is_loading 
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                          ),
                        )
                      : const Icon(Icons.send, color: Colors.black),
                  onPressed: _is_loading ? null : _send_message,
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _to_controller,
                    decoration: const InputDecoration(
                      labelText: 'To *',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter recipient email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _show_cc = !_show_cc;
                          });
                        },
                        child: Text(_show_cc ? 'Hide CC' : 'Add CC'),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _show_bcc = !_show_bcc;
                          });
                        },
                        child: Text(_show_bcc ? 'Hide BCC' : 'Add BCC'),
                      ),
                    ],
                  ),
                  if (_show_cc) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cc_controller,
                      decoration: const InputDecoration(
                        labelText: 'CC',
                        prefixIcon: Icon(Icons.copy),
                      ),
                    ),
                  ],
                  if (_show_bcc) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _bcc_controller,
                      decoration: const InputDecoration(
                        labelText: 'BCC',
                        prefixIcon: Icon(Icons.copy),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _subject_controller,
                    decoration: const InputDecoration(
                      labelText: 'Subject *',
                      prefixIcon: Icon(Icons.subject),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter subject';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_attachments.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: is_dark ? AppTheme.dark_card : Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Attachments:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...(_attachments.map((path) => Row(
                            children: [
                              Expanded(
                                child: Text(
                                  path.split('/').last,
                                  style: TextStyle(
                                    color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.close,
                                  size: 16,
                                  color: AppTheme.error_color,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _attachments.remove(path);
                                  });
                                },
                              ),
                            ],
                          ))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    height: 300,
                    child: EmailEditor(
                      initialValue: _html_content,
                      onChanged: (html) {
                        setState(() {
                          _html_content = html;
                        });
                      },
                      hint: 'Compose your message...',
                    ),
                  ),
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
    builder: (context) => ComposeScreen(
      reply_to: reply_to,
      forward_from: forward_from,
    ),
  );
} 