import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/email_message.dart';
import '../services/email_service.dart';
import '../utils/mail_config.dart';
import '../utils/mail_server_config.dart';

class EmailProvider extends ChangeNotifier {
  final EmailService _email_service = EmailService();
  
  bool _is_connected = false;
  bool _is_loading = false;
  bool _is_searching = false; // Added for search
  bool _is_sending = false; // Added for send
  String? _error_message;
  List<EmailMessage> _messages = [];
  List<EmailMessage> _filtered_messages = [];
  List<List<EmailMessage>> _threaded_messages = []; // Added for threading
  List<String> _available_mailboxes = [];
  String _current_folder = 'INBOX';
  String _search_query = '';
  String _sort_by = 'date';
  bool _sort_ascending = false;
  List<String> _selected_messages = [];
  Map<String, dynamic> _cache_stats = {}; // Added for cache statistics
  Map<String, int> _mailbox_message_counts = {}; // Added for mailbox message counts

  // Getters
  bool get is_connected => _is_connected;
  bool get is_loading => _is_loading;
  bool get is_searching => _is_searching; // Added for search
  bool get is_sending => _is_sending; // Added for send
  String? get error_message => _error_message;
  List<EmailMessage> get messages => _messages;
  List<EmailMessage> get filtered_messages => _filtered_messages;
  List<List<EmailMessage>> get threaded_messages => _threaded_messages; // Added for threading
  List<String> get available_mailboxes => _available_mailboxes;
  String get current_folder => _current_folder;
  String get search_query => _search_query;
  String get sort_by => _sort_by;
  bool get sort_ascending => _sort_ascending;
  List<String> get selected_messages => _selected_messages;
  Map<String, dynamic> get cache_stats => _cache_stats; // Added for cache statistics
  Map<String, int> get mailbox_message_counts => _mailbox_message_counts; // Added for mailbox message counts

  // Connect using manual server settings
  Future<void> connect_manual(String email, String password, String imap_server, int imap_port, String smtp_server, int smtp_port) async {
    try {
      print('EmailProvider: Starting manual connection...');
      _is_loading = true;
      _error_message = null;
      _is_connected = false;
      notifyListeners();

      print('EmailProvider: Connecting to email service...');
      final success = await _email_service.connect_manual(email, password);
      
      if (!success) {
        throw Exception('Failed to connect to email service');
      }
      
      // Verify connection by establishing basic functionality
      try {
        print('EmailProvider: Verifying connection...');
        
        // Mark as connected since connection was successful
        _is_connected = true;
        print('EmailProvider: Email service connected successfully');
        
        // Now fetch mailboxes and other details
        print('EmailProvider: Fetching available mailboxes...');
        await _fetch_available_mailboxes();
        
        print('EmailProvider: Fetching message counts for all mailboxes...');
        await _fetch_mailbox_message_counts();
        
        print('EmailProvider: Fetching messages...');
        await fetch_messages();
        print('EmailProvider: Messages fetched successfully');
        
        // Ensure INBOX is selected and fetch messages
        await ensure_inbox_selected();
        
        // Update cache statistics
        _update_cache_stats();
        
        print('=== EMAIL PROVIDER: CONNECTION SUCCESSFUL ===');
        
      } catch (e) {
        print('=== EMAIL PROVIDER: CONNECTION VERIFICATION FAILED ===');
        print('EmailProvider: Connection verification failed: $e');
        print('Error type: ${e.runtimeType}');
        print('Error toString: ${e.toString()}');
        _is_connected = false;
        _error_message = 'Connection verification failed: $e';
        throw Exception('Connection verification failed: $e');
      }
      
    } catch (e) {
      print('EmailProvider: Manual connection error: $e');
      _error_message = 'Connection failed: $e';
      _is_connected = false;
      rethrow;
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Connect using default environment configuration
  Future<void> connect_with_default_config(String email, String password) async {
    try {
      print('=== EMAIL PROVIDER: DEFAULT CONFIG CONNECTION STARTED ===');
      print('Timestamp: ${DateTime.now()}');
      print('EmailProvider: Starting connection with default environment configuration...');
      print('Email: $email');
      print('Password length: ${password.length}');
      print('Password empty: ${password.isEmpty}');
      
      _is_loading = true;
      _error_message = null;
      _is_connected = false;
      notifyListeners();

      print('=== EMAIL PROVIDER: CONNECTING TO EMAIL SERVICE ===');
      print('EmailProvider: Connecting to email service with default config...');
      await _email_service.connect_with_default_config(email, password);
      
      print('=== EMAIL PROVIDER: CONNECTION VERIFICATION ===');
      // Verify connection by establishing basic functionality
      try {
        print('EmailProvider: Verifying connection...');
        
        // Mark as connected since IMAP login was successful
        _is_connected = true;
        print('EmailProvider: Email service connected successfully');
        
        // Now fetch mailboxes and other details
        print('EmailProvider: Fetching available mailboxes...');
        await _fetch_available_mailboxes();
        
        print('EmailProvider: Fetching message counts for all mailboxes...');
        await _fetch_mailbox_message_counts();
        
        print('EmailProvider: Fetching messages...');
        await fetch_messages();
        print('EmailProvider: Messages fetched successfully');
        
        // Ensure INBOX is selected and fetch messages
        await ensure_inbox_selected();
        
        // Update cache statistics
        _update_cache_stats();
        
        print('=== EMAIL PROVIDER: CONNECTION SUCCESSFUL ===');
        
      } catch (e) {
        print('=== EMAIL PROVIDER: CONNECTION VERIFICATION FAILED ===');
        print('EmailProvider: Connection verification failed: $e');
        print('Error type: ${e.runtimeType}');
        print('Error toString: ${e.toString()}');
        _is_connected = false;
        _error_message = 'Connection verification failed: $e';
        throw Exception('Connection verification failed: $e');
      }
      
    } catch (e) {
      print('=== EMAIL PROVIDER: DEFAULT CONFIG CONNECTION ERROR ===');
      print('EmailProvider: Default config connection error: $e');
      print('Error type: ${e.runtimeType}');
      print('Error toString: ${e.toString()}');
      _error_message = 'Connection failed: $e';
      _is_connected = false;
      rethrow;
    } finally {
      print('=== EMAIL PROVIDER: CONNECTION PROCESS ENDED ===');
      print('Final loading state: $_is_loading');
      print('Final connected state: $_is_connected');
      print('Final error message: $_error_message');
      _is_loading = false;
      notifyListeners();
    }
  }

  Future<void> _fetch_available_mailboxes() async {
    try {
      print('EmailProvider: Fetching available mailboxes...');
      _available_mailboxes = await _email_service.get_mailboxes();
      print('Available mailboxes from server: $_available_mailboxes');
      
      // If no mailboxes found, use the standard ones from config
      if (_available_mailboxes.isEmpty) {
        print('No mailboxes found, using standard ones from config');
        _available_mailboxes = EnvConfig.standard_mailboxes;
      }
      
      // Check if INBOX exists
      final has_inbox = _available_mailboxes.any((mb) => mb.toUpperCase().contains('INBOX'));
      
      if (has_inbox) {
        print('INBOX folder found, ensuring it is selected');
        // Find the actual INBOX folder name from the server
        final inbox_folder = _available_mailboxes.firstWhere(
          (mb) => mb.toUpperCase().contains('INBOX')
        );
        print('Setting current folder to: $inbox_folder');
        _current_folder = inbox_folder;
      } else {
        print('No INBOX folder found, using first available folder');
        if (_available_mailboxes.isNotEmpty) {
          _current_folder = _available_mailboxes.first;
          print('Set current folder to first available: $_current_folder');
        }
      }
      
      print('Final current folder: $_current_folder');
      
    } catch (e) {
      print('Error fetching mailboxes: $e');
      print('Using standard mailboxes from config as fallback');
      _available_mailboxes = EnvConfig.standard_mailboxes;
      
      // Set default folder
      _current_folder = EnvConfig.default_mailbox;
      print('Set current folder to default: $_current_folder');
    }
  }

  // Update cache statistics
  void _update_cache_stats() {
    try {
      _cache_stats = _email_service.get_cache_statistics();
      print('Cache statistics updated: $_cache_stats');
    } catch (e) {
      print('Error updating cache statistics: $e');
    }
  }

  // Fetch message counts for all available mailboxes
  Future<void> _fetch_mailbox_message_counts() async {
    try {
      _mailbox_message_counts.clear();
      
      for (final mailbox in _available_mailboxes) {
        try {
          final count = await _email_service.get_mailbox_message_count(mailbox);
          _mailbox_message_counts[mailbox] = count;
          print('Mailbox $mailbox: $count messages');
        } catch (e) {
          print('Error getting count for $mailbox: $e');
          _mailbox_message_counts[mailbox] = 0;
        }
      }
      
      notifyListeners();
    } catch (e) {
      print('Error fetching mailbox message counts: $e');
    }
  }

  // Fetch available mailboxes from the server
  void _add_new_message(dynamic mime_message) {
    try {
      final new_message = EmailMessage.from_mime_message(mime_message, _current_folder);
      _messages.insert(0, new_message);
      _apply_filters();
      notifyListeners();
    } catch (e) {
      print('Error adding new message: $e');
    }
  }

  // Get mailbox status
  Future<Map<String, dynamic>> get_mailbox_status(String folder) async {
    if (!_is_connected) {
      return {
        'messagesExists': 0,
        'messagesUnseen': 0,
        'messagesRecent': 0,
      };
    }
    
    try {
      return await _email_service.get_mailbox_status(folder);
    } catch (e) {
      print('Error getting mailbox status: $e');
      return {
        'messagesExists': 0,
        'messagesUnseen': 0,
        'messagesRecent': 0,
      };
    }
  }

  // Search messages
  Future<void> search_messages(String query) async {
    if (!_is_connected || _current_folder.isEmpty) {
      return;
    }
    
    try {
      _is_searching = true;
      _search_query = query;
      notifyListeners();
      
      if (query.isEmpty) {
        await fetch_messages();
      } else {
        _messages = await _email_service.search_messages(_current_folder, query);
      }
      
      _is_searching = false;
      notifyListeners();
    } catch (e) {
      print('Error searching messages: $e');
      _is_searching = false;
      _error_message = 'Search failed: $e';
      notifyListeners();
    }
  }

  // Fetch messages from current folder
  Future<void> fetch_messages() async {
    if (!_is_connected || _current_folder.isEmpty) {
      return;
    }
    
    try {
      _is_loading = true;
      notifyListeners();
      
      _messages = await _email_service.get_messages(_current_folder);
      
      _is_loading = false;
      notifyListeners();
    } catch (e) {
      print('Error fetching messages: $e');
      _is_loading = false;
      _error_message = 'Failed to fetch messages: $e';
      notifyListeners();
    }
  }

  // Fetch threaded messages
  Future<void> fetch_threaded_messages() async {
    if (!_is_connected || _current_folder.isEmpty) {
      return;
    }
    
    try {
      _is_loading = true;
      notifyListeners();
      
      _threaded_messages = await _email_service.get_threaded_messages(_current_folder);
      
      _is_loading = false;
      notifyListeners();
    } catch (e) {
      print('Error fetching threaded messages: $e');
      _is_loading = false;
      _error_message = 'Failed to fetch threaded messages: $e';
      notifyListeners();
    }
  }

  // Prefetch messages for better performance
  Future<void> _prefetch_messages() async {
    try {
      await _email_service.prefetch_messages(_current_folder, count: 100);
    } catch (e) {
      print('Error prefetching messages: $e');
    }
  }

  // Update message count for current folder
  Future<void> _update_current_folder_message_count() async {
    try {
      final count = await _email_service.get_mailbox_message_count(_current_folder);
      _mailbox_message_counts[_current_folder] = count;
      notifyListeners();
    } catch (e) {
      print('Error updating message count for $_current_folder: $e');
    }
  }

  // Normalize folder name for consistent comparison
  String _normalize_folder_name(String folder_name) {
    // Keep original case for folder names to avoid breaking server communication
    return folder_name;
  }

  // Send email
  Future<bool> send_email(EmailMessage message) async {
    if (!_is_connected) {
      return false;
    }
    
    try {
      _is_sending = true;
      notifyListeners();
      
      final success = await _email_service.send_message(message);
      
      _is_sending = false;
      notifyListeners();
      
      return success;
    } catch (e) {
      print('Error sending email: $e');
      _is_sending = false;
      _error_message = 'Failed to send email: $e';
      notifyListeners();
      return false;
    }
  }

  // Mark message as read
  Future<void> mark_as_read(String uid, String folder) async {
    if (!_is_connected) {
      return;
    }
    
    try {
      final success = await _email_service.mark_as_read(folder, uid);
      
      if (success) {
        // Update local message state
        final message_index = _messages.indexWhere((m) => m.uid == uid);
        if (message_index != -1) {
          // Since EmailMessage is immutable, we can't modify is_read
          // This will be handled when we implement proper message state management
        }
      }
    } catch (e) {
      print('Error marking message as read: $e');
    }
  }

  // Mark message as unread
  Future<void> mark_as_unread(String uid, String folder) async {
    if (!_is_connected) {
      return;
    }
    
    try {
      final success = await _email_service.mark_as_unread(uid, folder);
      
      if (success) {
        // Update local message state
        final message_index = _messages.indexWhere((m) => m.uid == uid);
        if (message_index != -1) {
          // Since EmailMessage is immutable, we can't modify is_read
          // This will be handled when we implement proper message state management
        }
      }
    } catch (e) {
      print('Error marking message as unread: $e');
    }
  }

  // Fetch message counts for all available mailboxes
  Future<void> mark_multiple_as_read(List<String> uids) async {
    if (!_is_connected || uids.isEmpty) {
      return;
    }
    
    try {
      final success = await _email_service.mark_multiple_as_read(_current_folder, uids);
      
      if (success) {
        // Refresh messages to reflect changes
        await fetch_messages();
        _update_cache_stats();
      }
    } catch (e) {
      print('Error marking multiple messages as read: $e');
    }
  }

  Future<void> mark_multiple_as_unread(List<String> uids) async {
    if (!_is_connected || uids.isEmpty) {
      return;
    }
    
    try {
      final success = await _email_service.mark_multiple_as_unread(_current_folder, uids);
      
      if (success) {
        // Refresh messages to reflect changes
        await fetch_messages();
        _update_cache_stats();
      }
    } catch (e) {
      print('Error marking multiple messages as unread: $e');
    }
  }

  Future<void> delete_multiple_messages(List<String> uids) async {
    if (!_is_connected || uids.isEmpty) {
      return;
    }
    
    try {
      final success = await _email_service.delete_multiple_messages(_current_folder, uids);
      
      if (success) {
        // Remove messages from local list
        _messages.removeWhere((m) => uids.contains(m.uid));
        _selected_messages.clear();
        _apply_filters();
        _update_cache_stats();
        notifyListeners();
      }
    } catch (e) {
      print('Error deleting multiple messages: $e');
    }
  }

  Future<void> move_multiple_messages(List<String> uids, String target_folder) async {
    if (!_is_connected || uids.isEmpty) {
      return;
    }
    
    try {
      final success = await _email_service.move_multiple_messages(_current_folder, uids, target_folder);
      
      if (success) {
        // Remove messages from current folder
        _messages.removeWhere((m) => uids.contains(m.uid));
        _selected_messages.clear();
        _apply_filters();
        _update_cache_stats();
        notifyListeners();
      }
    } catch (e) {
      print('Error moving multiple messages: $e');
    }
  }

  // Delete message
  Future<void> delete_message(String uid, String folder) async {
    if (!_is_connected) {
      return;
    }
    
    try {
      final success = await _email_service.delete_message(uid, folder);
      
      if (success) {
        // Remove message from local list
        _messages.removeWhere((m) => m.uid == uid);
        notifyListeners();
      }
    } catch (e) {
      print('Error deleting message: $e');
    }
  }

  // Move message to another folder
  Future<void> move_message(String uid, String from_folder, String to_folder) async {
    if (!_is_connected) {
      return;
    }
    
    try {
      final success = await _email_service.move_message(uid, from_folder, to_folder);
      
      if (success) {
        // Remove message from current folder
        _messages.removeWhere((m) => m.uid == uid);
        notifyListeners();
      }
    } catch (e) {
      print('Error moving message: $e');
    }
  }

  // Get message details
  Future<EmailMessage?> get_message_details(String uid, String folder) async {
    if (!_is_connected) {
      return null;
    }
    
    try {
      return await _email_service.get_message_details(uid, folder);
    } catch (e) {
      print('Error getting message details: $e');
      return null;
    }
  }

  // Create mailbox
  Future<bool> create_mailbox(String name) async {
    if (!_is_connected) {
      return false;
    }
    
    try {
      final success = await _email_service.create_mailbox(name);
      
      if (success) {
        // Refresh mailbox list
        await _fetch_available_mailboxes();
      }
      
      return success;
    } catch (e) {
      print('Error creating mailbox: $e');
      return false;
    }
  }

  // Delete mailbox
  Future<bool> delete_mailbox(String name) async {
    if (!_is_connected) {
      return false;
    }
    
    try {
      final success = await _email_service.delete_mailbox(name);
      
      if (success) {
        // Refresh mailbox list
        await _fetch_available_mailboxes();
      }
      
      return success;
    } catch (e) {
      print('Error deleting mailbox: $e');
      return false;
    }
  }

  // Rename mailbox
  Future<bool> rename_mailbox(String old_name, String new_name) async {
    if (!_is_connected) {
      return false;
    }
    
    try {
      final success = await _email_service.rename_mailbox(old_name, new_name);
      
      if (success) {
        // Refresh mailbox list
        await _fetch_available_mailboxes();
      }
      
      return success;
    } catch (e) {
      print('Error renaming mailbox: $e');
      return false;
    }
  }

  // Check connection health
  Future<bool> check_connection_health() async {
    if (!_is_connected) {
      return false;
    }
    
    try {
      return await _email_service.check_connection_health();
    } catch (e) {
      print('Error checking connection health: $e');
      return false;
    }
  }

  // Keep connection alive
  Future<void> keep_alive() async {
    if (!_is_connected) {
      return;
    }
    
    try {
      await _email_service.keep_alive();
    } catch (e) {
      print('Error keeping connection alive: $e');
    }
  }

  // Get message statistics
  Future<Map<String, dynamic>> get_message_statistics(String folder) async {
    if (!_is_connected) {
      return {
        'total': 0,
        'unread': 0,
        'recent': 0,
        'size_bytes': 0,
      };
    }
    
    try {
      return await _email_service.get_message_statistics(folder);
    } catch (e) {
      print('Error getting message statistics: $e');
      return {
        'total': 0,
        'unread': 0,
        'recent': 0,
        'size_bytes': 0,
      };
    }
  }

  // Clear mailbox cache
  Future<void> clear_mailbox_cache(String mailbox_name) async {
    if (!_is_connected) {
      return;
    }
    
    try {
      await _email_service.clear_mailbox_cache(mailbox_name);
      _update_cache_stats();
    } catch (e) {
      print('Error clearing mailbox cache: $e');
    }
  }

  // Sort messages by various criteria
  void sort_messages(String sort_by) {
    if (_messages.isEmpty) return;
    
    switch (sort_by.toLowerCase()) {
      case 'date':
        _messages.sort((a, b) => b.date.compareTo(a.date));
        break;
      case 'subject':
        _messages.sort((a, b) => a.subject.toLowerCase().compareTo(b.subject.toLowerCase()));
        break;
      case 'from':
        _messages.sort((a, b) => a.from.toLowerCase().compareTo(b.from.toLowerCase()));
        break;
      default:
        // Default to date sorting
        _messages.sort((a, b) => b.date.compareTo(a.date));
    }
    
    notifyListeners();
  }

  // Cleanup resources
  @override
  void dispose() {
    try {
      _email_service.stop_message_listening();
      _email_service.stop_polling();
    } catch (e) {
      print('Error during disposal: $e');
    }
    super.dispose();
  }

  // Set current folder and fetch messages
  Future<void> set_current_folder(String folder_name) async {
    try {
      print('=== set_current_folder called with: $folder_name ===');
      
      // Normalize folder name
      final normalized_folder = _normalize_folder_name(folder_name);
      print('Normalized folder name: $normalized_folder');
      
      if (_current_folder == normalized_folder) {
        print('Already in folder: $normalized_folder');
        return;
      }
      
      print('Current folder before change: $_current_folder');
      _current_folder = normalized_folder;
      print('Current folder changed to: $_current_folder (normalized from: $folder_name)');
      
      // Clear current messages
      _messages.clear();
      _filtered_messages.clear();
      _selected_messages.clear();
      
      notifyListeners();
      
      // Fetch messages from new folder
      print('EmailProvider: Fetching messages from new folder: $_current_folder');
      await fetch_messages();
      
      // Prefetch messages for better performance
      print('EmailProvider: Prefetching messages for folder: $_current_folder');
      await _prefetch_messages();
      
      // Update message counts for the current folder
      await _update_current_folder_message_count();
      
      print('EmailProvider: Message prefetch completed');
      
      print('=== set_current_folder completed ===');
      
    } catch (e) {
      print('Error setting current folder: $e');
      _error_message = 'Failed to switch folder: $e';
      notifyListeners();
    }
  }

  Future<void> ensure_inbox_selected() async {
    try {
      print('EmailProvider: Ensuring INBOX is selected...');
      
      // Check if we're already in INBOX
      if (_current_folder.toUpperCase().contains('INBOX')) {
        print('EmailProvider: Already in INBOX folder');
        return;
      }
      
      // Find INBOX folder
      final inbox_folder = _available_mailboxes.firstWhere(
        (mb) => mb.toUpperCase().contains('INBOX'),
        orElse: () => 'INBOX',
      );
      
      // Change to INBOX
      await set_current_folder(inbox_folder);
      
    } catch (e) {
      print('Error ensuring INBOX is selected: $e');
    }
  }

  void set_search_query(String query) {
    _search_query = query;
    _apply_filters();
    notifyListeners();
  }

  void set_sort_by(String field) {
    if (_sort_by != field) {
      _sort_by = field;
      _apply_filters();
      notifyListeners();
    }
  }

  void toggle_sort_order() {
    _sort_ascending = !_sort_ascending;
    _apply_filters();
    notifyListeners();
  }

  // Select a single message for viewing (clears other selections)
  void select_single_message_for_viewing(String message_id) {
    print('=== SELECTING SINGLE MESSAGE FOR VIEWING ===');
    print('Message ID: $message_id');
    print('Previous selections: $_selected_messages');
    _selected_messages.clear();
    _selected_messages.add(message_id);
    print('New selections: $_selected_messages');
    notifyListeners();
  }

  // Toggle message selection (for multiple selection mode)
  void toggle_message_selection(String uid) {
    print('=== TOGGLING MESSAGE SELECTION ===');
    print('Message ID: $uid');
    print('Current selections: $_selected_messages');
    if (_selected_messages.contains(uid)) {
      _selected_messages.remove(uid);
      print('Removed from selection');
    } else {
      _selected_messages.add(uid);
      print('Added to selection');
    }
    print('Final selections: $_selected_messages');
    notifyListeners();
  }

  void clear_selected_messages() {
    _selected_messages.clear();
    notifyListeners();
  }

  void _apply_filters() {
    List<EmailMessage> filtered = List.from(_messages);
    
    // Apply search filter
    if (_search_query.isNotEmpty) {
      final query = _search_query.toLowerCase();
      filtered = filtered.where((msg) {
        return msg.subject.toLowerCase().contains(query) ||
               msg.from.toLowerCase().contains(query) ||
               msg.body.toLowerCase().contains(query);
      }).toList();
    }
    
    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;
      switch (_sort_by) {
        case 'date':
          comparison = a.date.compareTo(b.date);
          break;
        case 'subject':
          comparison = a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
          break;
        case 'from':
          comparison = a.from.toLowerCase().compareTo(b.from.toLowerCase());
          break;
        case 'size':
          // Since EmailMessage doesn't have size, skip this sort
          comparison = 0;
          break;
        default:
          comparison = a.date.compareTo(b.date);
      }
      
      return _sort_ascending ? comparison : -comparison;
    });
    
    _filtered_messages = filtered;
  }

  Future<void> disconnect() async {
    try {
      print('EmailProvider: Disconnecting...');
      
      // Stop listening and polling
      await _email_service.stop_message_listening();
      await _email_service.stop_polling();
      
      // Disconnect from email service
      await _email_service.disconnect();
      
      _is_connected = false;
      _messages.clear();
      _filtered_messages.clear();
      _threaded_messages.clear();
      _selected_messages.clear();
      _error_message = null;
      _cache_stats.clear();
      
      print('EmailProvider: Disconnected successfully');
      
    } catch (e) {
      print('EmailProvider: Error during disconnect: $e');
    } finally {
      notifyListeners();
    }
  }

  void clear_error() {
    _error_message = null;
    notifyListeners();
  }

  // Move message to different folder
  Future<void> move_to_folder(String message_id, String target_folder) async {
    try {
      print('EmailProvider: Moving message $message_id to folder $target_folder');
      
      // Find the message by ID
      final message = _messages.firstWhere(
        (msg) => msg.id == message_id,
        orElse: () => throw Exception('Message not found: $message_id'),
      );
      
      // Use the email service to move the message
      await _email_service.move_message(message.uid, _current_folder, target_folder);
      
      // Remove the message from current list
      _messages.removeWhere((msg) => msg.id == message_id);
      _filtered_messages.removeWhere((msg) => msg.id == message_id);
      
      // Clear selection if this message was selected
      _selected_messages.remove(message_id);
      
      // Apply filters to update the display
      _apply_filters();
      
      print('EmailProvider: Message moved successfully to $target_folder');
      notifyListeners();
      
    } catch (e) {
      print('EmailProvider: Error moving message: $e');
      _error_message = 'Failed to move message: $e';
      notifyListeners();
      throw Exception('Failed to move message: $e');
    }
  }

  // Bulk actions for multiple selected messages
  Future<void> bulk_mark_as_read() async {
    if (_selected_messages.isEmpty) return;
    
    try {
      for (final message_id in _selected_messages) {
        await mark_as_read(message_id, _current_folder);
      }
      // Clear selection after bulk action
      _selected_messages.clear();
      notifyListeners();
    } catch (e) {
      print('Error in bulk mark as read: $e');
    }
  }

  Future<void> bulk_delete() async {
    if (_selected_messages.isEmpty) return;
    
    try {
      for (final message_id in _selected_messages) {
        await delete_message(message_id, _current_folder);
      }
      // Clear selection after bulk action
      _selected_messages.clear();
      notifyListeners();
    } catch (e) {
      print('Error in bulk delete: $e');
    }
  }

  Future<void> bulk_move_to_folder(String target_folder) async {
    if (_selected_messages.isEmpty) return;
    
    try {
      for (final message_id in _selected_messages) {
        await move_to_folder(message_id, target_folder);
      }
      // Clear selection after bulk action
      _selected_messages.clear();
      notifyListeners();
    } catch (e) {
      print('Error in bulk move to folder: $e');
    }
  }

  // Select all messages in current folder
  void select_all_messages() {
    _selected_messages.clear();
    for (final message in _messages) {
      _selected_messages.add(message.id);
    }
    notifyListeners();
  }

  // Deselect all messages
  void deselect_all_messages() {
    _selected_messages.clear();
    notifyListeners();
  }
} 