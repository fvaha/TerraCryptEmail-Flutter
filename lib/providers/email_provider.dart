import 'package:flutter/foundation.dart';
import '../models/email_message.dart';
import '../services/email_service.dart';

class EmailProvider extends ChangeNotifier {
  final EmailService _email_service = EmailService();
  
  List<EmailMessage> _messages = [];
  List<EmailMessage> _filtered_messages = [];
  bool _is_loading = false;
  String _current_folder = 'INBOX';
  String _search_query = '';
  String? _error_message;

  List<EmailMessage> get messages => _filtered_messages;
  List<EmailMessage> get all_messages => _messages;
  bool get is_loading => _is_loading;
  String get current_folder => _current_folder;
  String get search_query => _search_query;
  String? get error_message => _error_message;

  Future<void> connect_to_server(String email, String password, String imap_server, int imap_port, String smtp_server, int smtp_port) async {
    try {
      _is_loading = true;
      _error_message = null;
      notifyListeners();

      print('Connecting to email server...');
      await _email_service.connect(email, password, imap_server, imap_port, smtp_server, smtp_port);
      print('Connected successfully, fetching messages...');
      await fetch_messages();
      print('Messages fetched successfully');
    } catch (e) {
      print('Connection error: $e');
      _error_message = e.toString();
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  Future<void> fetch_messages() async {
    try {
      _is_loading = true;
      notifyListeners();

      print('Fetching messages from folder: $_current_folder');
      _messages = await _email_service.get_messages(_current_folder);
      print('Fetched ${_messages.length} messages');
      _apply_filters();
    } catch (e) {
      print('Error fetching messages: $e');
      _error_message = e.toString();
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  Future<void> send_message(EmailMessage message) async {
    try {
      _is_loading = true;
      notifyListeners();

      await _email_service.send_message(message);
    } catch (e) {
      _error_message = e.toString();
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  Future<void> mark_as_read(String message_id) async {
    try {
      await _email_service.mark_as_read(message_id, _current_folder);
      _update_message_read_status(message_id, true);
    } catch (e) {
      _error_message = e.toString();
      notifyListeners();
    }
  }

  Future<void> mark_as_unread(String message_id) async {
    try {
      await _email_service.mark_as_unread(message_id, _current_folder);
      _update_message_read_status(message_id, false);
    } catch (e) {
      _error_message = e.toString();
      notifyListeners();
    }
  }

  Future<void> delete_message(String message_id) async {
    try {
      await _email_service.delete_message(message_id, _current_folder);
      _remove_message(message_id);
    } catch (e) {
      _error_message = e.toString();
      notifyListeners();
    }
  }

  Future<void> move_to_folder(String message_id, String target_folder) async {
    try {
      await _email_service.move_message(message_id, _current_folder, target_folder);
      _remove_message(message_id);
    } catch (e) {
      _error_message = e.toString();
      notifyListeners();
    }
  }

  Future<void> flag_message(String message_id) async {
    try {
      await _email_service.flag_message(message_id, _current_folder);
      _update_message_flag_status(message_id, true);
    } catch (e) {
      _error_message = e.toString();
      notifyListeners();
    }
  }

  Future<void> unflag_message(String message_id) async {
    try {
      await _email_service.unflag_message(message_id, _current_folder);
      _update_message_flag_status(message_id, false);
    } catch (e) {
      _error_message = e.toString();
      notifyListeners();
    }
  }

  void set_current_folder(String folder) {
    _current_folder = folder;
    _apply_filters();
    notifyListeners();
  }

  void set_search_query(String query) {
    _search_query = query;
    _apply_filters();
    notifyListeners();
  }

  void _apply_filters() {
    _filtered_messages = _messages.where((message) {
      if (_search_query.isNotEmpty) {
        return message.subject.toLowerCase().contains(_search_query.toLowerCase()) ||
               message.from.toLowerCase().contains(_search_query.toLowerCase()) ||
               message.body.toLowerCase().contains(_search_query.toLowerCase());
      }
      return true;
    }).toList();
  }

  void _update_message_read_status(String message_id, bool is_read) {
    final index = _messages.indexWhere((m) => m.id == message_id);
    if (index != -1) {
      _messages[index] = _messages[index].copy_with(is_read: is_read);
      _apply_filters();
      notifyListeners();
    }
  }

  void _update_message_flag_status(String message_id, bool is_flagged) {
    final index = _messages.indexWhere((m) => m.id == message_id);
    if (index != -1) {
      _messages[index] = _messages[index].copy_with(is_flagged: is_flagged);
      _apply_filters();
      notifyListeners();
    }
  }

  void _remove_message(String message_id) {
    _messages.removeWhere((m) => m.id == message_id);
    _apply_filters();
    notifyListeners();
  }

  void clear_error() {
    _error_message = null;
    notifyListeners();
  }
} 