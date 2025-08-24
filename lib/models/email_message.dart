import 'package:enough_mail/enough_mail.dart';

class EmailMessage {
  // Static counter for ensuring unique IDs
  static int _id_counter = 0;
  
  final String id;
  final String subject;
  final String body;
  final String from;
  final List<String> to;
  final List<String> cc;
  final List<String> bcc;
  final DateTime date;
  final String folder;
  final String uid;
  final int timestamp;
  final List<Map<String, dynamic>> attachments;
  final String message_id;
  final String encoding;
  final bool is_read;
  final bool has_attachments;
  final int size;

  EmailMessage({
    required this.id,
    required this.subject,
    required this.body,
    required this.from,
    required this.to,
    this.cc = const [],
    this.bcc = const [],
    required this.date,
    required this.folder,
    required this.uid,
    required this.timestamp,
    this.attachments = const [],
    this.message_id = '',
    this.encoding = '',
    this.is_read = false,
    this.has_attachments = false,
    this.size = 0,
  });

  // Factory constructor from enough_mail's MimeMessage
  factory EmailMessage.from_mime_message(MimeMessage mime_message, String folder) {
    // Generate a unique ID - use UID if available, otherwise use sequence number and timestamp
    final uid = mime_message.uid;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    
    // Use microsecond precision for better uniqueness
    final micros = DateTime.now().microsecond;
    
    // Increment counter for absolute uniqueness
    _id_counter++;
    final counter = _id_counter.toString().padLeft(6, '0');
    
    String id;
    if (uid != null) {
      id = '${uid}_${timestamp}_${micros}_$counter';
    } else {
      // If UID is null, use a combination of timestamp, microsecond, and counter for uniqueness
      id = 'msg_${timestamp}_${micros}_$counter';
    }
    
    print('Generated message ID: $id (UID: $uid, Micros: $micros, Counter: $counter)');
    
    // Extract subject
    final subject = mime_message.decodeSubject() ?? 'No Subject';
    
    // Extract from address
    final from = mime_message.from?.isNotEmpty == true 
        ? mime_message.from!.first.toString() 
        : 'Unknown Sender';
    
    // Extract recipients
    final to = mime_message.to?.map((addr) => addr.toString()).toList() ?? [];
    final cc = mime_message.cc?.map((addr) => addr.toString()).toList() ?? [];
    final bcc = mime_message.bcc?.map((addr) => addr.toString()).toList() ?? [];
    
    // Extract body content from MimeMessage using the correct enough_mail 2.1.6 API
    String body = '';
    try {
      print('=== DEBUGGING EMAIL BODY EXTRACTION ===');
      print('Message UID: ${mime_message.uid}');
      print('Message subject: ${mime_message.decodeSubject()}');
      print('Message from: ${mime_message.from?.map((addr) => addr.toString()).toList()}');
      
      // Use the correct enough_mail API methods for version 2.1.6
      // First try to find text/plain content using the dedicated method
      final text_plain = mime_message.decodeTextPlainPart();
      print('Text plain content: ${text_plain?.substring(0, text_plain!.length > 100 ? 100 : text_plain.length)}');
      
      if (text_plain != null && text_plain.isNotEmpty) {
        body = text_plain;
        print('Using text/plain content, length: ${body.length}');
      } else {
        // If no text/plain found, try text/html using the dedicated method
        final text_html = mime_message.decodeTextHtmlPart();
        print('Text HTML content: ${text_html?.substring(0, text_html!.length > 100 ? 100 : text_html.length)}');
        
        if (text_html != null && text_html.isNotEmpty) {
          body = text_html;
          print('Using text/html content, length: ${body.length}');
        } else {
          // If still no content found, try any text part using the generic method
          final parts = mime_message.allPartsFlat;
          print('Total parts: ${parts.length}');
          
          for (int i = 0; i < parts.length; i++) {
            final part = parts[i];
            print('Part $i: ${part.mediaType}');
            
            if (part.mediaType?.toString().toLowerCase().contains('text/') == true) {
              try {
                // Use the correct enough_mail API for any text content
                final decoded = part.decodeContentText();
                print('Part $i decoded content: ${decoded?.substring(0, decoded!.length > 100 ? 100 : decoded.length)}');
                
                if (decoded != null && decoded.isNotEmpty) {
                  body = decoded;
                  print('Using part $i content, length: ${body.length}');
                  break;
                }
              } catch (e) {
                print('Error decoding part $i: $e');
              }
            }
          }
        }
      }
      
      if (body.isEmpty) {
        print('No body content found, setting to default message');
        body = 'Content not available';
      } else {
        print('Final body length: ${body.length}');
      }
    } catch (e) {
      print('Error extracting body content: $e');
      body = 'Content not available';
    }
    
    // Extract date
    final date = mime_message.decodeDate() ?? DateTime.now();
    
    // Check for attachments
    final attachments = <Map<String, dynamic>>[];
    try {
      // Extract attachments using the correct enough_mail 2.1.6 API
      // Use the correct enough_mail API for finding attachments
      // Check if the message has attachments using the dedicated method
      if (mime_message.hasAttachments()) {
        // Use findContentInfo to get attachment information
        final attachment_info_list = mime_message.findContentInfo(
          disposition: ContentDisposition.attachment,
          complete: true,
        );
        
        for (final info in attachment_info_list) {
          try {
            // Use the correct ContentInfo API properties from official documentation
            final filename = info.fileName ?? 'Unknown file';
            final content_type = info.mediaType?.toString() ?? 'application/octet-stream';
            final size = info.size ?? 0;
            final part_id = info.fetchId;
            
            attachments.add({
              'filename': filename,
              'content_type': content_type,
              'size': size,
              'part_id': part_id,
            });
          } catch (e) {
            print('Error processing attachment info: $e');
          }
        }
      } else {
        // Fallback: manually check parts for attachments
        final parts = mime_message.allPartsFlat;
        for (final part in parts) {
          try {
            final filename = part.decodeFileName();
            final content_type = part.mediaType?.toString() ?? 'application/octet-stream';
            
            // Consider it an attachment if it has a filename and is not text content
            if (filename != null && filename.isNotEmpty && !content_type.startsWith('text/')) {
              attachments.add({
                'filename': filename,
                'content_type': content_type,
                'size': 0, // Size not available in this fallback method
                'part_id': '', // Part ID not available in this fallback method
              });
            }
          } catch (e) {
            print('Error processing part: $e');
          }
        }
      }
    } catch (e) {
      print('Error extracting attachments: $e');
      // Ignore attachment errors
    }
    
    return EmailMessage(
      id: id,
      subject: subject,
      body: body,
      from: from,
      to: to,
      cc: cc,
      bcc: bcc,
      date: date,
      folder: folder,
      uid: mime_message.uid?.toString() ?? '',
      timestamp: date.millisecondsSinceEpoch,
      attachments: attachments,
      message_id: '', // Message ID not available in this version
      encoding: '', // Encoding not available in this version
      is_read: false, // Default to unread
      has_attachments: attachments.isNotEmpty,
      size: body.length, // Use body length as size
    );
  }

  // Copy with method for updating message properties
  EmailMessage copy_with({
    String? id,
    String? subject,
    String? body,
    String? from,
    List<String>? to,
    List<String>? cc,
    List<String>? bcc,
    DateTime? date,
    String? folder,
    String? uid,
    int? timestamp,
    List<Map<String, dynamic>>? attachments,
    String? message_id,
    String? encoding,
    bool? is_read,
    bool? has_attachments,
    int? size,
  }) {
    return EmailMessage(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      from: from ?? this.from,
      to: to ?? this.to,
      cc: cc ?? this.cc,
      bcc: bcc ?? this.bcc,
      date: date ?? this.date,
      folder: folder ?? this.folder,
      uid: uid ?? this.uid,
      timestamp: timestamp ?? this.timestamp,
      attachments: attachments ?? this.attachments,
      message_id: message_id ?? this.message_id,
      encoding: encoding ?? this.encoding,
      is_read: is_read ?? this.is_read,
      has_attachments: has_attachments ?? this.has_attachments,
      size: size ?? this.size,
    );
  }

  // Convert to map for storage or serialization
  Map<String, dynamic> to_map() {
    return {
      'id': id,
      'subject': subject,
      'body': body,
      'from': from,
      'to': to,
      'cc': cc,
      'bcc': bcc,
      'date': date.toIso8601String(),
      'folder': folder,
      'uid': uid,
      'timestamp': timestamp,
      'attachments': attachments,
      'message_id': message_id,
      'encoding': encoding,
      'is_read': is_read,
      'has_attachments': has_attachments,
      'size': size,
    };
  }

  // Factory constructor from map
  factory EmailMessage.from_map(Map<String, dynamic> map) {
    return EmailMessage(
      id: map['id'] ?? '',
      subject: map['subject'] ?? '',
      body: map['body'] ?? '',
      from: map['from'] ?? '',
      to: List<String>.from(map['to'] ?? []),
      cc: List<String>.from(map['cc'] ?? []),
      bcc: List<String>.from(map['bcc'] ?? []),
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      folder: map['folder'] ?? '',
      uid: map['uid'] ?? '',
      timestamp: map['timestamp'] ?? 0,
      attachments: List<Map<String, dynamic>>.from(map['attachments'] ?? []),
      message_id: map['message_id'] ?? '',
      encoding: map['encoding'] ?? '',
      is_read: map['is_read'] ?? false,
      has_attachments: map['has_attachments'] ?? false,
      size: map['size'] ?? 0,
    );
  }

  // Format date for display
  String get formatted_date {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      // Today - show time
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week - show day name
      return _get_day_name(date.weekday);
    } else if (difference.inDays < 365) {
      // This year - show month and day
      return '${_get_month_name(date.month)} ${date.day}';
    } else {
      // Older - show year
      return '${date.year}';
    }
  }

  String _get_day_name(int weekday) {
    switch (weekday) {
      case 1: return 'Mon';
      case 2: return 'Tue';
      case 3: return 'Wed';
      case 4: return 'Thu';
      case 5: return 'Fri';
      case 6: return 'Sat';
      case 7: return 'Sun';
      default: return 'Unknown';
    }
  }

  String _get_month_name(int month) {
    switch (month) {
      case 1: return 'Jan';
      case 2: return 'Feb';
      case 3: return 'Mar';
      case 4: return 'Apr';
      case 5: return 'May';
      case 6: return 'Jun';
      case 7: return 'Jul';
      case 8: return 'Aug';
      case 9: return 'Sep';
      case 10: return 'Oct';
      case 11: return 'Nov';
      case 12: return 'Dec';
      default: return 'Unknown';
    }
  }

  @override
  String toString() {
    return 'EmailMessage(id: $id, subject: $subject, from: $from, date: $date, folder: $folder)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EmailMessage && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
} 