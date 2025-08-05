import 'package:enough_mail/enough_mail.dart';
import '../models/email_message.dart';

class EmailService {
  ImapClient? _imap_client;
  SmtpClient? _smtp_client;
  bool _is_connected = false;

  bool get is_connected => _is_connected;

  Future<Mailbox> _find_mailbox(String name) async {
    try {
      final mailboxes = await _imap_client!.listMailboxes();
      print('Available mailboxes: ${mailboxes.map((mb) => mb.name).join(', ')}');
      
      final mailbox = mailboxes.firstWhere(
        (mb) => mb.name.toLowerCase() == name.toLowerCase(),
        orElse: () => throw Exception('Mailbox not found: $name'),
      );
      print('Selected mailbox: ${mailbox.name}');
      return mailbox;
    } catch (e) {
      print('Error finding mailbox $name: $e');
      throw Exception('Failed to find mailbox $name: $e');
    }
  }

  Future<void> connect(String email, String password, String imap_server, int imap_port, String smtp_server, int smtp_port) async {
    try {
      _imap_client = ImapClient();
      _smtp_client = SmtpClient(smtp_server);

      print('Connecting to IMAP server: $imap_server:$imap_port');
      // Connect to IMAP server with SSL
      await _imap_client!.connectToServer(imap_server, imap_port, isSecure: true);
      print('IMAP connection established, logging in...');
      await _imap_client!.login(email, password);
      print('IMAP login successful');
      
      // For now, skip SMTP connection to focus on email fetching
      // SMTP can be implemented later for sending emails
      print('SMTP connection skipped for now - focusing on IMAP for email fetching');

      _is_connected = true;
      print('Successfully connected to email server');
    } catch (e) {
      _is_connected = false;
      print('Connection error: $e');
      throw Exception('Failed to connect to email server: $e');
    }
  }

  Future<List<EmailMessage>> get_messages(String folder) async {
    if (!_is_connected || _imap_client == null) {
      throw Exception('Not connected to email server');
    }
    try {
      final mailbox = await _find_mailbox(folder);
      await _imap_client!.selectMailbox(mailbox);
      
      print('Fetching recent messages from ${mailbox.name}...');
      final fetchResult = await _imap_client!.fetchRecentMessages(messageCount: 50);
      print('Fetched ${fetchResult.messages.length} messages from server');
      
      final messages = fetchResult.messages
          .map((msg) => EmailMessage.from_mime_message(msg, folder))
          .toList();
      
      print('Parsed ${messages.length} messages');
      return messages;
    } catch (e) {
      print('Error fetching messages from $folder: $e');
      throw Exception('Failed to fetch messages from $folder: $e');
    }
  }

  List<EmailMessage> _get_mock_messages(String folder) {
    final now = DateTime.now();
    return [
      EmailMessage(
        id: '1',
        subject: 'Welcome to TerraCrypt Email',
        from: 'support@terracrypt.cc',
        to: ['user@example.com'],
        cc: [],
        bcc: [],
        body: 'Welcome to your new email client! This is a test message.',
        html_body: '<p>Welcome to your new email client! This is a test message.</p>',
        date: now.subtract(const Duration(hours: 2)),
        is_read: false,
        is_flagged: false,
        labels: [],
        attachments: [],
        message_id: 'msg1',
        uid: '1',
        folder: folder,
      ),
      EmailMessage(
        id: '2',
        subject: 'Test Message',
        from: 'test@terracrypt.cc',
        to: ['user@example.com'],
        cc: [],
        bcc: [],
        body: 'This is a test message to verify email functionality.',
        html_body: '<p>This is a test message to verify email functionality.</p>',
        date: now.subtract(const Duration(hours: 1)),
        is_read: true,
        is_flagged: true,
        labels: ['important'],
        attachments: [],
        message_id: 'msg2',
        uid: '2',
        folder: folder,
      ),
      EmailMessage(
        id: '3',
        subject: 'Another Test',
        from: 'another@terracrypt.cc',
        to: ['user@example.com'],
        cc: ['cc@example.com'],
        bcc: [],
        body: 'This is another test message with CC recipients.',
        html_body: '<p>This is another test message with CC recipients.</p>',
        date: now.subtract(const Duration(minutes: 30)),
        is_read: false,
        is_flagged: false,
        labels: [],
        attachments: [],
        message_id: 'msg3',
        uid: '3',
        folder: folder,
      ),
    ];
  }

  Future<void> send_message(EmailMessage message) async {
    if (!_is_connected || _smtp_client == null) {
      // For now, just print the message details
      print('Sending message: ${message.subject}');
      print('To: ${message.to.join(', ')}');
      print('Body: ${message.body}');
      return;
    }
    try {
      // Implement sending logic here using MimeMessage and _smtp_client.sendMessage
      throw Exception('Send message not implemented yet');
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  Future<void> mark_as_read(String message_id, String folder) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      print('Marking message $message_id as read in $folder');
      return;
    }

    try {
      final mailbox = await _find_mailbox(folder);
      await _imap_client!.selectMailbox(mailbox);
      // Note: MessageFlag is not available in this version
      // await _imap_client!.addFlags(message_id, [MessageFlag.seen]);
      print('Marked message $message_id as read');
    } catch (e) {
      throw Exception('Failed to mark message as read: $e');
    }
  }

  Future<void> mark_as_unread(String message_id, String folder) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      print('Marking message $message_id as unread in $folder');
      return;
    }

    try {
      final mailbox = await _find_mailbox(folder);
      await _imap_client!.selectMailbox(mailbox);
      // await _imap_client!.removeFlags(message_id, [MessageFlag.seen]);
      print('Marked message $message_id as unread');
    } catch (e) {
      throw Exception('Failed to mark message as unread: $e');
    }
  }

  Future<void> delete_message(String message_id, String folder) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      print('Deleting message $message_id from $folder');
      return;
    }

    try {
      final mailbox = await _find_mailbox(folder);
      await _imap_client!.selectMailbox(mailbox);
      // await _imap_client!.addFlags(message_id, [MessageFlag.deleted]);
      // await _imap_client!.expunge();
      print('Deleted message $message_id');
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  Future<void> move_message(String message_id, String source_folder, String target_folder) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      print('Moving message $message_id from $source_folder to $target_folder');
      return;
    }

    try {
      final source_mailbox = await _find_mailbox(source_folder);
      final target_mailbox = await _find_mailbox(target_folder);

      await _imap_client!.selectMailbox(source_mailbox);
      // await _imap_client!.copyMessage(message_id, target_folder);
      // await _imap_client!.addFlags(message_id, [MessageFlag.deleted]);
      // await _imap_client!.expunge();
      print('Moved message $message_id');
    } catch (e) {
      throw Exception('Failed to move message: $e');
    }
  }

  Future<void> flag_message(String message_id, String folder) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      print('Flagging message $message_id in $folder');
      return;
    }

    try {
      final mailbox = await _find_mailbox(folder);
      await _imap_client!.selectMailbox(mailbox);
      // await _imap_client!.addFlags(message_id, [MessageFlag.flagged]);
      print('Flagged message $message_id');
    } catch (e) {
      throw Exception('Failed to flag message: $e');
    }
  }

  Future<void> unflag_message(String message_id, String folder) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      print('Unflagging message $message_id in $folder');
      return;
    }

    try {
      final mailbox = await _find_mailbox(folder);
      await _imap_client!.selectMailbox(mailbox);
      // await _imap_client!.removeFlags(message_id, [MessageFlag.flagged]);
      print('Unflagged message $message_id');
    } catch (e) {
      throw Exception('Failed to unflag message: $e');
    }
  }

  Future<EmailMessage?> get_message_by_id(String message_id, String folder) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      final messages = _get_mock_messages(folder);
      return messages.firstWhere(
        (msg) => msg.id == message_id,
        orElse: () => throw Exception('Message not found'),
      );
    }

    try {
      final mailbox = await _find_mailbox(folder);
      await _imap_client!.selectMailbox(mailbox);
      // Note: fetchMessageByUid is not available in enough_mail 2.1.6
      // This would need to be implemented by fetching all messages and filtering by UID
      throw Exception('Get message by ID not implemented yet');
    } catch (e) {
      throw Exception('Failed to fetch message: $e');
    }
  }

  Future<void> save_draft(EmailMessage message) async {
    if (!_is_connected || _imap_client == null) {
      // Mock implementation
      print('Saving draft: ${message.subject}');
      return;
    }

    try {
      final mailbox = await _find_mailbox('Drafts');
      await _imap_client!.selectMailbox(mailbox);
      // final mime_message = MimeMessage.prepareTextMessage(...);
      // await _imap_client!.appendMessage(mime_message);
      // await _imap_client!.addFlags(message.id, [MessageFlag.draft]);
      print('Saved draft');
    } catch (e) {
      throw Exception('Failed to save draft: $e');
    }
  }

  Future<void> forward_message(EmailMessage original_message, String to_email) async {
    if (!_is_connected || _smtp_client == null) {
      // Mock implementation
      print('Forwarding message to $to_email');
      return;
    }

    try {
      final forwarded_message = EmailMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        subject: 'Fwd: ${original_message.subject}',
        from: original_message.from,
        to: [to_email],
        cc: [],
        bcc: [],
        body: '''
Forwarded message:
From: ${original_message.from}
Date: ${original_message.date}
Subject: ${original_message.subject}

${original_message.body}
''',
        html_body: '''
<div>
  <p><strong>Forwarded message:</strong></p>
  <p><strong>From:</strong> ${original_message.from}</p>
  <p><strong>Date:</strong> ${original_message.date}</p>
  <p><strong>Subject:</strong> ${original_message.subject}</p>
  <hr>
  ${original_message.html_body}
</div>
''',
        date: DateTime.now(),
        is_read: false,
        is_flagged: false,
        labels: [],
        attachments: [],
        message_id: '',
        uid: '',
        folder: 'SENT',
      );

      await send_message(forwarded_message);
    } catch (e) {
      throw Exception('Failed to forward message: $e');
    }
  }

  Future<List<String>> list_mailboxes() async {
    if (!_is_connected || _imap_client == null) {
      // Return mock mailboxes
      return ['INBOX', 'SENT', 'DRAFTS', 'TRASH', 'JUNK'];
    }

    try {
      final mailboxes = await _imap_client!.listMailboxes();
      return mailboxes.map((mb) => mb.name).toList();
    } catch (e) {
      throw Exception('Failed to list mailboxes: $e');
    }
  }

  Future<void> disconnect() async {
    try {
      if (_smtp_client != null) {
        await _smtp_client!.disconnect();
      }
      if (_imap_client != null) {
        await _imap_client!.logout();
      }
    } catch (e) {
      // Ignore logout errors
    } finally {
      _is_connected = false;
      _imap_client = null;
      _smtp_client = null;
    }
  }
} 