import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../services/contacts_service.dart';
import 'package:enough_mail/enough_mail.dart';

class ContactsProvider extends ChangeNotifier {
  final ContactsService _contacts_service = ContactsService();
  
  List<Contact> _contacts = [];
  List<Contact> _filtered_contacts = [];
  bool _is_loading = false;
  String? _error_message;
  String _search_query = '';
  String _sort_by = 'name';
  bool _sort_ascending = true;

  // Getters
  List<Contact> get contacts => _contacts;
  List<Contact> get filtered_contacts => _filtered_contacts;
  bool get is_loading => _is_loading;
  String? get error_message => _error_message;
  String get search_query => _search_query;
  String get sort_by => _sort_by;
  bool get sort_ascending => _sort_ascending;

  // Load contacts from storage
  Future<void> load_contacts() async {
    try {
      _is_loading = true;
      notifyListeners();

      // Load contacts from local storage (implement based on your storage solution)
      // For now, we'll start with an empty list
      _contacts = [];
      _apply_filters();
      
      _error_message = null;
    } catch (e) {
      _error_message = 'Failed to load contacts: $e';
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Add a new contact
  Future<void> add_contact(Contact contact) async {
    try {
      _is_loading = true;
      notifyListeners();

      // Validate email format using enough_mail
      if (!_contacts_service.is_valid_email(contact.email)) {
        throw Exception('Invalid email format');
      }

      // Check for duplicates
      if (_contacts.any((c) => c.email.toLowerCase() == contact.email.toLowerCase())) {
        throw Exception('Contact with this email already exists');
      }

      _contacts.add(contact);
      _apply_filters();
      
      _error_message = null;
    } catch (e) {
      _error_message = 'Failed to add contact: $e';
      rethrow;
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Update an existing contact
  Future<void> update_contact(Contact updated_contact) async {
    try {
      _is_loading = true;
      notifyListeners();

      // Validate email format
      if (!_contacts_service.is_valid_email(updated_contact.email)) {
        throw Exception('Invalid email format');
      }

      // Check for duplicates (excluding the current contact)
      final duplicate_exists = _contacts.any((c) => 
        c.id != updated_contact.id && 
        c.email.toLowerCase() == updated_contact.email.toLowerCase()
      );
      
      if (duplicate_exists) {
        throw Exception('Contact with this email already exists');
      }

      final index = _contacts.indexWhere((c) => c.id == updated_contact.id);
      if (index != -1) {
        _contacts[index] = updated_contact;
        _apply_filters();
        _error_message = null;
      } else {
        throw Exception('Contact not found');
      }
    } catch (e) {
      _error_message = 'Failed to update contact: $e';
      rethrow;
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Delete a contact
  Future<void> delete_contact(String contact_id) async {
    try {
      _is_loading = true;
      notifyListeners();

      _contacts.removeWhere((c) => c.id == contact_id);
      _apply_filters();
      
      _error_message = null;
    } catch (e) {
      _error_message = 'Failed to delete contact: $e';
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Extract contacts from email messages using enough_mail
  Future<void> extract_contacts_from_messages(List<dynamic> mime_messages) async {
    try {
      _is_loading = true;
      notifyListeners();

      // Convert dynamic messages to MimeMessage if needed
      final messages = mime_messages.cast<MimeMessage>();
      
      // Extract contacts using the service
      final extracted_contacts = _contacts_service.extract_contacts_from_messages(messages);
      
      // Merge with existing contacts
      for (final contact in extracted_contacts) {
        if (!_contacts.any((c) => c.email.toLowerCase() == contact.email.toLowerCase())) {
          _contacts.add(contact);
        }
      }
      
      _apply_filters();
      _error_message = null;
      
    } catch (e) {
      _error_message = 'Failed to extract contacts: $e';
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Parse contacts from text
  Future<void> parse_contacts_from_text(String text) async {
    try {
      _is_loading = true;
      notifyListeners();

      final parsed_contacts = _contacts_service.parse_contacts_from_text(text);
      
      // Add new contacts
      for (final contact in parsed_contacts) {
        if (!_contacts.any((c) => c.email.toLowerCase() == contact.email.toLowerCase())) {
          _contacts.add(contact);
        }
      }
      
      _apply_filters();
      _error_message = null;
      
    } catch (e) {
      _error_message = 'Failed to parse contacts: $e';
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Search contacts
  void search_contacts(String query) {
    _search_query = query;
    _apply_filters();
    notifyListeners();
  }

  // Set sort criteria
  void set_sort_by(String field) {
    if (_sort_by != field) {
      _sort_by = field;
      _apply_filters();
      notifyListeners();
    }
  }

  // Toggle sort order
  void toggle_sort_order() {
    _sort_ascending = !_sort_ascending;
    _apply_filters();
    notifyListeners();
  }

  // Get contact suggestions for email input
  List<Contact> get_contact_suggestions(String input) {
    return _contacts_service.get_contact_suggestions(_contacts, input);
  }

  // Merge duplicate contacts
  Future<void> merge_duplicate_contacts() async {
    try {
      _is_loading = true;
      notifyListeners();

      _contacts = _contacts_service.merge_duplicate_contacts(_contacts);
      _apply_filters();
      
      _error_message = null;
    } catch (e) {
      _error_message = 'Failed to merge duplicate contacts: $e';
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  // Export contacts
  String export_contacts_csv() {
    return _contacts_service.export_contacts_csv(_contacts);
  }

  String export_contacts_vcf() {
    return _contacts_service.export_contacts_vcf(_contacts);
  }

  // Validate email format
  bool is_valid_email(String email) {
    return _contacts_service.is_valid_email(email);
  }

  // Parse email address
  Contact? parse_email_address(String email_string) {
    final mail_address = _contacts_service.parse_email_address(email_string);
    if (mail_address != null) {
      return Contact.from_mail_address(mail_address);
    }
    return null;
  }

  // Get contact by email
  Contact? get_contact_by_email(String email) {
    try {
      return _contacts.firstWhere((c) => c.email.toLowerCase() == email.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  // Get contact by ID
  Contact? get_contact_by_id(String id) {
    try {
      return _contacts.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Toggle favorite status
  Future<void> toggle_favorite(String contact_id) async {
    try {
      final index = _contacts.indexWhere((c) => c.id == contact_id);
      if (index != -1) {
        final contact = _contacts[index];
        _contacts[index] = contact.copy_with(is_favorite: !contact.is_favorite);
        _apply_filters();
        notifyListeners();
      }
    } catch (e) {
      _error_message = 'Failed to toggle favorite: $e';
      notifyListeners();
    }
  }

  // Clear error message
  void clear_error() {
    _error_message = null;
    notifyListeners();
  }

  // Set search query
  void set_search_query(String query) {
    _search_query = query;
    _apply_filters();
    notifyListeners();
  }

  // Search contacts as you type
  List<Contact> search_contacts_as_you_type(String query) {
    if (query.isEmpty) return [];
    
    final lowercase_query = query.toLowerCase();
    return _contacts.where((contact) {
      return contact.name.toLowerCase().contains(lowercase_query) ||
             contact.email.toLowerCase().contains(lowercase_query) ||
             (contact.company?.toLowerCase().contains(lowercase_query) ?? false);
    }).take(10).toList(); // Limit to 10 suggestions
  }

  // Apply filters and sorting
  void _apply_filters() {
    List<Contact> filtered = List.from(_contacts);
    
    // Apply search filter
    if (_search_query.isNotEmpty) {
      filtered = _contacts_service.search_contacts(filtered, _search_query);
    }
    
    // Apply sorting
    filtered = _contacts_service.sort_contacts(filtered, _sort_by, _sort_ascending);
    
    _filtered_contacts = filtered;
  }

  // Get contacts count by category
  Map<String, int> get_contacts_count() {
    final total = _contacts.length;
    final favorites = _contacts.where((c) => c.is_favorite).length;
    final with_company = _contacts.where((c) => c.company != null && c.company!.isNotEmpty).length;
    final with_phone = _contacts.where((c) => c.phone != null && c.phone!.isNotEmpty).length;
    
    return {
      'total': total,
      'favorites': favorites,
      'with_company': with_company,
      'with_phone': with_phone,
    };
  }

  // Get contacts by company
  Map<String, List<Contact>> get_contacts_by_company() {
    final grouped = <String, List<Contact>>{};
    
    for (final contact in _contacts) {
      final company = contact.company ?? 'Unknown';
      if (!grouped.containsKey(company)) {
        grouped[company] = [];
      }
      grouped[company]!.add(contact);
    }
    
    return grouped;
  }
} 