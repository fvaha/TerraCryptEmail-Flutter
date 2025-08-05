import 'package:flutter/foundation.dart';
import '../models/contact.dart';
import '../services/contacts_service.dart';

class ContactsProvider extends ChangeNotifier {
  final ContactsService _contacts_service = ContactsService();
  
  List<Contact> _contacts = [];
  List<Contact> _filtered_contacts = [];
  bool _is_loading = false;
  String _search_query = '';

  List<Contact> get contacts => _filtered_contacts;
  List<Contact> get all_contacts => _contacts;
  bool get is_loading => _is_loading;
  String get search_query => _search_query;

  Future<void> load_contacts() async {
    try {
      _is_loading = true;
      notifyListeners();

      _contacts = await _contacts_service.get_all_contacts();
      _apply_filters();
    } catch (e) {
      print('Error loading contacts: $e');
    } finally {
      _is_loading = false;
      notifyListeners();
    }
  }

  Future<void> add_contact(Contact contact) async {
    try {
      await _contacts_service.add_contact(contact);
      await load_contacts();
    } catch (e) {
      print('Error adding contact: $e');
    }
  }

  Future<void> update_contact(Contact contact) async {
    try {
      await _contacts_service.update_contact(contact);
      await load_contacts();
    } catch (e) {
      print('Error updating contact: $e');
    }
  }

  Future<void> delete_contact(String contact_id) async {
    try {
      await _contacts_service.delete_contact(contact_id);
      await load_contacts();
    } catch (e) {
      print('Error deleting contact: $e');
    }
  }

  void set_search_query(String query) {
    _search_query = query;
    _apply_filters();
    notifyListeners();
  }

  void _apply_filters() {
    _filtered_contacts = _contacts.where((contact) {
      if (_search_query.isNotEmpty) {
        return contact.name.toLowerCase().contains(_search_query.toLowerCase()) ||
               contact.email.toLowerCase().contains(_search_query.toLowerCase()) ||
               (contact.company?.toLowerCase().contains(_search_query.toLowerCase()) ?? false);
      }
      return true;
    }).toList();
  }

  Contact? get_contact_by_email(String email) {
    try {
      return _contacts.firstWhere((contact) => contact.email.toLowerCase() == email.toLowerCase());
    } catch (e) {
      return null;
    }
  }
} 