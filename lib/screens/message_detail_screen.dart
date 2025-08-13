import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_html/flutter_html.dart';
import '../models/email_message.dart';
import '../providers/email_provider.dart';
import '../utils/theme.dart';
import 'compose_screen.dart';

class MessageDetailScreen extends StatelessWidget {
  final EmailMessage message;

  const MessageDetailScreen({
    super.key,
    required this.message,
  });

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
                'Subject: ${message.subject}',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                'From: ${message.from}',
                style: pw.TextStyle(fontSize: 12),
              ),
              pw.Text(
                'To: ${message.to.join(', ')}',
                style: pw.TextStyle(fontSize: 12),
              ),
              if (message.cc.isNotEmpty)
                pw.Text(
                  'CC: ${message.cc.join(', ')}',
                  style: pw.TextStyle(fontSize: 12),
                ),
              pw.Text(
                'Date: ${message.date.toString()}',
                style: pw.TextStyle(fontSize: 12),
              ),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text(
                message.body,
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
    final share_text = '''
Subject: ${message.subject}
From: ${message.from}
To: ${message.to.join(', ')}
Date: ${message.date.toString()}

${message.body}
''';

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
    final is_tablet = screen_width > 768 && screen_width <= 1024;
    final is_mobile = screen_width <= 768;
    
    return Scaffold(
      backgroundColor: is_dark ? AppTheme.dark_background : AppTheme.light_background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
        foregroundColor: is_dark ? AppTheme.dark_text : AppTheme.light_text,
        title: Text(
          message.subject.isNotEmpty ? message.subject : 'No Subject',
          style: TextStyle(
            fontSize: is_desktop ? 20 : 18,
            fontWeight: FontWeight.w600,
            color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.reply, color: AppTheme.gold_primary),
            onPressed: () => showComposeModal(context, reply_to: message),
          ),
          IconButton(
            icon: Icon(Icons.forward, color: AppTheme.gold_primary),
            onPressed: () => showComposeModal(context, forward_from: message),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: AppTheme.gold_primary),
            onSelected: (value) {
              switch (value) {
                case 'print':
                  _print_message(context);
                  break;
                case 'share':
                  _share_message(context);
                  break;
                case 'delete':
                  final email_provider = Provider.of<EmailProvider>(context, listen: false);
                  email_provider.delete_message(message.id);
                  Navigator.pop(context);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'print',
                child: Row(
                  children: [
                    Icon(Icons.print, size: 20),
                    SizedBox(width: 8),
                    Text('Print'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 8),
                    Text('Share'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: AppTheme.error_color),
                    const SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: AppTheme.error_color)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header section with sender info
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(is_desktop ? 24 : 20),
              decoration: BoxDecoration(
                color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sender avatar and info
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 25,
                        backgroundColor: AppTheme.gold_primary.withOpacity(0.2),
                        child: Text(
                          message.from.isNotEmpty ? message.from[0].toUpperCase() : '?',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.gold_primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.from,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _format_date(message.date),
                              style: TextStyle(
                                fontSize: 14,
                                color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (message.is_flagged)
                        Icon(
                          Icons.star,
                          color: AppTheme.gold_primary,
                          size: 20,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Recipients info
                  if (message.to.isNotEmpty) ...[
                    _build_recipient_row(context, 'To:', message.to),
                    const SizedBox(height: 8),
                  ],
                  if (message.cc.isNotEmpty) ...[
                    _build_recipient_row(context, 'CC:', message.cc),
                    const SizedBox(height: 8),
                  ],
                  if (message.bcc.isNotEmpty) ...[
                    _build_recipient_row(context, 'BCC:', message.bcc),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Message content
            Container(
              margin: EdgeInsets.symmetric(horizontal: is_desktop ? 24 : 16),
              padding: EdgeInsets.all(is_desktop ? 24 : 20),
              decoration: BoxDecoration(
                color: is_dark ? AppTheme.dark_surface : AppTheme.light_surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Attachments section
                  if (message.attachments.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.gold_primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.attach_file, color: AppTheme.gold_primary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Attachments (${message.attachments.length})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.gold_primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...message.attachments.map((attachment) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(Icons.insert_drive_file, color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary, size: 16),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    attachment.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${attachment.size} bytes',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
                                  ),
                                ),
                              ],
                            ),
                          )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  
                  // Message body
                  if (message.html_body.isNotEmpty)
                    Html(
                      data: message.html_body,
                      style: {
                        "body": Style(
                          fontSize: FontSize(16),
                          lineHeight: LineHeight(1.6),
                          color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                        ),
                        "p": Style(
                          margin: Margins.only(bottom: 16),
                        ),
                        "a": Style(
                          color: AppTheme.gold_primary,
                          textDecoration: TextDecoration.underline,
                        ),
                      },
                    )
                  else
                    Text(
                      message.body.isNotEmpty ? message.body : 'No content available',
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
                      ),
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _build_recipient_row(BuildContext context, String label, List<String> recipients) {
    final theme = Theme.of(context);
    final is_dark = theme.brightness == Brightness.dark;
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 40,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: is_dark ? AppTheme.dark_text_secondary : AppTheme.light_text_secondary,
              fontSize: 14,
            ),
          ),
        ),
        Expanded(
          child: Text(
            recipients.join(', '),
            style: TextStyle(
              fontSize: 14,
              color: is_dark ? AppTheme.dark_text : AppTheme.light_text,
            ),
          ),
        ),
      ],
    );
  }

  String _format_date(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes} minutes ago';
      } else {
        return '${difference.inHours} hours ago';
      }
    } else if (difference.inDays == 1) {
      return 'Yesterday at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
} 