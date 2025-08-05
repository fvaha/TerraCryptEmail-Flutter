import 'package:enough_mail/enough_mail.dart';

class EmailMessage {
  final String id;
  final String subject;
  final String from;
  final List<String> to;
  final List<String> cc;
  final List<String> bcc;
  final String body;
  final String html_body;
  final DateTime date;
  final bool is_read;
  final bool is_flagged;
  final List<String> labels;
  final List<EmailAttachment> attachments;
  final String? message_id;
  final String? uid;
  final String folder;

  EmailMessage({
    required this.id,
    required this.subject,
    required this.from,
    required this.to,
    required this.cc,
    required this.bcc,
    required this.body,
    required this.html_body,
    required this.date,
    required this.is_read,
    required this.is_flagged,
    required this.labels,
    required this.attachments,
    this.message_id,
    this.uid,
    required this.folder,
  });

  factory EmailMessage.from_mime_message(MimeMessage message, String folder) {
    // Generate a unique ID based on message content and date
    final unique_id = '${message.decodeSubject()}_${message.decodeDate()?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch}';
    
    return EmailMessage(
      id: unique_id,
      subject: message.decodeSubject() ?? '',
      from: message.from?.first.email ?? '',
      to: message.to?.map((e) => e.email).toList() ?? [],
      cc: message.cc?.map((e) => e.email).toList() ?? [],
      bcc: message.bcc?.map((e) => e.email).toList() ?? [],
      body: message.decodeTextPlainPart() ?? '',
      html_body: message.decodeTextHtmlPart() ?? '',
      date: message.decodeDate() ?? DateTime.now(),
      is_read: message.isSeen ?? false,
      is_flagged: message.isFlagged ?? false,
      labels: message.flags?.map((f) => f.toString()).toList() ?? [],
      attachments: message.parts
          ?.where((part) => part.decodeFileName() != null)
          .map((a) => EmailAttachment.from_mime_part(a))
          .toList() ?? [],
      message_id: '',
      uid: message.uid?.toString(),
      folder: folder,
    );
  }

  EmailMessage copy_with({
    String? id,
    String? subject,
    String? from,
    List<String>? to,
    List<String>? cc,
    List<String>? bcc,
    String? body,
    String? html_body,
    DateTime? date,
    bool? is_read,
    bool? is_flagged,
    List<String>? labels,
    List<EmailAttachment>? attachments,
    String? message_id,
    String? uid,
    String? folder,
  }) {
    return EmailMessage(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      from: from ?? this.from,
      to: to ?? this.to,
      cc: cc ?? this.cc,
      bcc: bcc ?? this.bcc,
      body: body ?? this.body,
      html_body: html_body ?? this.html_body,
      date: date ?? this.date,
      is_read: is_read ?? this.is_read,
      is_flagged: is_flagged ?? this.is_flagged,
      labels: labels ?? this.labels,
      attachments: attachments ?? this.attachments,
      message_id: message_id ?? this.message_id,
      uid: uid ?? this.uid,
      folder: folder ?? this.folder,
    );
  }
}

class EmailAttachment {
  final String name;
  final String content_type;
  final int size;
  final List<int> data;
  final String? content_id;

  EmailAttachment({
    required this.name,
    required this.content_type,
    required this.size,
    required this.data,
    this.content_id,
  });

  factory EmailAttachment.from_mime_part(MimePart part) {
    String? contentId;
    final header = part.headers?.firstWhere(
      (h) => h.name.toLowerCase() == 'content-id',
      orElse: () => Header('content-id', ''),
    );
    if (header != null && header.value?.isNotEmpty == true) {
      contentId = header.value;
    }
    return EmailAttachment(
      name: part.decodeFileName() ?? 'attachment',
      content_type: part.mediaType.toString(),
      size: 0,
      data: part.decodeContentBinary() ?? [],
      content_id: contentId,
    );
  }
} 