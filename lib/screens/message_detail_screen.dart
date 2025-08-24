import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart';
import '../models/email_message.dart';
import '../utils/theme.dart';
import 'compose_screen.dart';

class MessageDetailScreen extends StatefulWidget {
  final EmailMessage message;

  const MessageDetailScreen({
    super.key,
    required this.message,
  });

  @override
  State<MessageDetailScreen> createState() => _MessageDetailScreenState();
}

class _MessageDetailScreenState extends State<MessageDetailScreen> {
  final TextEditingController _reply_controller = TextEditingController();

  @override
  void dispose() {
    _reply_controller.dispose();
    super.dispose();
  }

  void _send_fast_reply() {
    if (_reply_controller.text.trim().isNotEmpty) {
      // Here you would implement the actual sending logic
      // For now, just show a success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reply sent: ${_reply_controller.text.trim()}'),
          backgroundColor: Colors.green,
        ),
      );
      _reply_controller.clear();
    }
  }

  Future<void> _print_message(BuildContext context) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Subject: ${widget.message.subject}',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'From: ${widget.message.from}',
                style: pw.TextStyle(fontSize: 12),
              ),
              pw.Text(
                'To: ${widget.message.to.join(', ')}',
                style: pw.TextStyle(fontSize: 12),
              ),
              if (widget.message.cc.isNotEmpty)
                pw.Text(
                  'CC: ${widget.message.cc.join(', ')}',
                  style: pw.TextStyle(fontSize: 12),
                ),
              pw.Text(
                'Date: ${widget.message.date.toString()}',
                style: pw.TextStyle(fontSize: 12),
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text(
                widget.message.body,
                style: pw.TextStyle(fontSize: 12),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> _share_message(BuildContext context) async {
    // Temporarily disable sharing for web compatibility
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sharing not available on web')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    final screen_width = MediaQuery.of(context).size.width;
    final is_desktop = screen_width > 1024;
    final is_mobile = screen_width <= 768;
    
    return Scaffold(
      backgroundColor: is_dark ? AppTheme.dark_background : AppTheme.light_background,
      appBar: is_mobile ? AppBar(
        backgroundColor: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        foregroundColor: is_dark ? AppTheme.dark_text : AppTheme.light_text,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.message.subject.isNotEmpty ? widget.message.subject : 'No Subject',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            onPressed: () => _print_message(context),
            icon: Icon(
              Icons.print,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
            tooltip: 'Print',
          ),
          IconButton(
            onPressed: () => _share_message(context),
            icon: Icon(
              Icons.share,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
            tooltip: 'Share',
          ),
          IconButton(
            onPressed: () {
              showComposeModal(
                context,
                reply_to: widget.message,
              );
            },
            icon: Icon(
              Icons.reply,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
            tooltip: 'Reply',
          ),
          IconButton(
            onPressed: () {
              showComposeModal(
                context,
                forward_from: widget.message,
              );
            },
            icon: Icon(
              Icons.forward,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
            ),
            tooltip: 'Forward',
          ),
        ],
      ) : null,
      body: Column(
        children: [
          // Message header (only for desktop/tablet)
          if (!is_mobile) Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subject and actions
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.message.subject.isNotEmpty ? widget.message.subject : 'No Subject',
                        style: TextStyle(
                          fontSize: is_desktop ? 24 : 20,
                          fontWeight: FontWeight.bold,
                          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Action buttons
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _print_message(context),
                          icon: Icon(
                            Icons.print,
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                          ),
                          tooltip: 'Print',
                        ),
                        IconButton(
                          onPressed: () => _share_message(context),
                          icon: Icon(
                            Icons.share,
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                          ),
                          tooltip: 'Share',
                        ),
                        IconButton(
                          onPressed: () {
                            showComposeModal(
                              context,
                              reply_to: widget.message,
                            );
                          },
                          icon: Icon(
                            Icons.reply,
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                          ),
                          tooltip: 'Reply',
                        ),
                        IconButton(
                          onPressed: () {
                            showComposeModal(
                              context,
                              forward_from: widget.message,
                            );
                          },
                          icon: Icon(
                            Icons.forward,
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                          ),
                          tooltip: 'Forward',
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Sender info
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppTheme.gold_primary.withValues(alpha: 0.2),
                      child: Text(
                        widget.message.from.isNotEmpty ? widget.message.from[0].toUpperCase() : '?',
                        style: TextStyle(
                          color: AppTheme.gold_primary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.message.from,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                            ),
                          ),
                          const SizedBox(height: 4),
                                                     Text(
                             'To: ${widget.message.to.join(', ')}',
                             style: TextStyle(
                               fontSize: 14,
                               color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                             ),
                           ),
                           if (widget.message.cc.isNotEmpty) ...[
                             const SizedBox(height: 2),
                             Text(
                               'CC: ${widget.message.cc.join(', ')}',
                               style: TextStyle(
                                 fontSize: 14,
                                 color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                               ),
                             ),
                           ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                                                 Text(
                           _format_date(widget.message.date),
                           style: TextStyle(
                             fontSize: 14,
                             fontWeight: FontWeight.w500,
                             color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                           ),
                         ),
                         const SizedBox(height: 4),
                         Text(
                           _format_time(widget.message.date),
                           style: TextStyle(
                             fontSize: 12,
                             color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                           ),
                         ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Message content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                                     // Message body
                   if (widget.message.body.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                                             child: Html(
                         data: widget.message.body,
                        style: {
                          "body": Style(
                            color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                            fontSize: FontSize(16),
                            lineHeight: LineHeight(1.6),
                          ),
                          "p": Style(
                            margin: Margins.only(bottom: 16),
                          ),
                          "h1, h2, h3, h4, h5, h6": Style(
                            color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                            fontWeight: FontWeight.bold,
                            margin: Margins.only(bottom: 16, top: 24),
                          ),
                          "a": Style(
                            color: AppTheme.gold_primary,
                            textDecoration: TextDecoration.underline,
                          ),
                          "blockquote": Style(
                            padding: HtmlPaddings.only(left: 16),
                            margin: Margins.only(left: 16, top: 16, bottom: 16),
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                          ),
                        },
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.email_outlined,
                            size: 48,
                            color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No message content',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'This message has no body content',
                            style: TextStyle(
                              fontSize: 14,
                              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 24),
                  
                  // Reply section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.reply,
                              color: AppTheme.gold_primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                                                         Text(
                               'Reply to ${widget.message.from}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Fast reply input field
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: is_dark ? Colors.grey.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: TextField(
                                  controller: _reply_controller,
                                  maxLines: 3,
                                  decoration: InputDecoration(
                                    hintText: 'Type your reply here...',
                                    hintStyle: TextStyle(
                                      color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                                      fontSize: 14,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.all(16),
                                  ),
                                  style: TextStyle(
                                    color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _reply_controller,
                              builder: (context, value, child) {
                                final has_text = value.text.trim().isNotEmpty;
                                return ElevatedButton.icon(
                                  onPressed: has_text ? _send_fast_reply : null,
                                  icon: const Icon(Icons.send, size: 18),
                                  label: const Text('Send'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: has_text ? AppTheme.gold_primary : Colors.grey.withValues(alpha: 0.3),
                                    foregroundColor: has_text ? Colors.black : Colors.grey.withValues(alpha: 0.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),

                      ],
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

  String _format_date(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('EEEE').format(date);
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }

  String _format_time(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
} 