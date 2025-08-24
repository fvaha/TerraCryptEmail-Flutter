import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:enough_mail/enough_mail.dart';
import '../models/contact.dart';

class ContactsService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _init_database();
    return _database!;
  }

  Future<Database> _init_database() async {
    String path = join(await getDatabasesPath(), 'contacts.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _on_create,
    );
  }

  Future<void> _on_create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contacts(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT,
        company TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<List<Contact>> get_all_contacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('contacts', orderBy: 'name ASC');
    return List.generate(maps.length, (i) => Contact.from_map(maps[i]));
  }

  Future<void> add_contact(Contact contact) async {
    final db = await database;
    await db.insert(
      'contacts',
      contact.to_map(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> update_contact(Contact contact) async {
    final db = await database;
    await db.update(
      'contacts',
      contact.to_map(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  Future<void> delete_contact(String contact_id) async {
    final db = await database;
    await db.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [contact_id],
    );
  }

  Future<Contact?> get_contact_by_email(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contacts',
      where: 'email = ?',
      whereArgs: [email],
    );
    
    if (maps.isNotEmpty) {
      return Contact.from_map(maps.first);
    }
    return null;
  }

  // Extract contacts from email messages using enough_mail's parsing
  List<Contact> extract_contacts_from_messages(List<MimeMessage> messages) {
    final contacts = <Contact>[];
    final seen_emails = <String>{};

    for (final message in messages) {
      // Extract from address
      if (message.from != null) {
        for (final from_addr in message.from!) {
          if (!seen_emails.contains(from_addr.email)) {
            contacts.add(Contact.from_mail_address(from_addr));
            seen_emails.add(from_addr.email);
          }
        }
      }

      // Extract to addresses
      for (final to_addr in message.recipients) {
        if (!seen_emails.contains(to_addr.email)) {
          contacts.add(Contact.from_mail_address(to_addr));
          seen_emails.add(to_addr.email);
        }
      }

      // Extract CC recipients
      final cc_addr = message.cc?.map((addr) => addr.toString()).toList() ?? [];
      for (final addr in cc_addr) {
        if (!seen_emails.contains(addr)) {
          seen_emails.add(addr);
          final contact = Contact.from_email_string(addr);
          if (contact != null) {
            contacts.add(contact);
          }
        }
      }
      
      // Extract BCC recipients
      final bcc_addr = message.bcc?.map((addr) => addr.toString()).toList() ?? [];
      for (final addr in bcc_addr) {
        if (!seen_emails.contains(addr)) {
          seen_emails.add(addr);
          final contact = Contact.from_email_string(addr);
          if (contact != null) {
            contacts.add(contact);
          }
        }
      }
    }

    return contacts;
  }

  // Parse email addresses from text using enough_mail's parsing
  List<Contact> parse_contacts_from_text(String text) {
    final contacts = <Contact>[];
    final seen_emails = <String>{};

    // Simple regex to find email addresses in text
    final email_regex = RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Z|a-z]{2,}\b');
    final matches = email_regex.allMatches(text);

    for (final match in matches) {
      final email = match.group(0)!;
      if (!seen_emails.contains(email)) {
        contacts.add(Contact.from_email(email));
        seen_emails.add(email);
      }
    }

    return contacts;
  }

  // Validate email address format
  bool is_valid_email(String email) {
    try {
      final mail_address = MailAddress.parse(email);
      return mail_address.email.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Parse email address string to MailAddress
  MailAddress? parse_email_address(String email_string) {
    try {
      return MailAddress.parse(email_string);
    } catch (e) {
      return null;
    }
  }

  // Format contact list for display
  String format_contact_list(List<Contact> contacts) {
    if (contacts.isEmpty) return '';
    
    return contacts.map((contact) => contact.display_name).join(', ');
  }

  // Search contacts by query
  List<Contact> search_contacts(List<Contact> contacts, String query) {
    if (query.isEmpty) return contacts;
    
    final lowercase_query = query.toLowerCase();
    return contacts.where((contact) {
      return contact.name.toLowerCase().contains(lowercase_query) ||
             contact.email.toLowerCase().contains(lowercase_query) ||
             (contact.company?.toLowerCase().contains(lowercase_query) ?? false);
    }).toList();
  }

  // Sort contacts by various criteria
  List<Contact> sort_contacts(List<Contact> contacts, String sort_by, bool ascending) {
    final sorted = List<Contact>.from(contacts);
    
    switch (sort_by) {
      case 'name':
        sorted.sort((a, b) => ascending 
          ? a.name.toLowerCase().compareTo(b.name.toLowerCase())
          : b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case 'email':
        sorted.sort((a, b) => ascending 
          ? a.email.toLowerCase().compareTo(b.email.toLowerCase())
          : b.email.toLowerCase().compareTo(a.email.toLowerCase()));
        break;
      case 'company':
        sorted.sort((a, b) {
          final a_company = a.company ?? '';
          final b_company = b.company ?? '';
          return ascending 
            ? a_company.toLowerCase().compareTo(b_company.toLowerCase())
            : b_company.toLowerCase().compareTo(a_company.toLowerCase());
        });
        break;
      case 'created':
        sorted.sort((a, b) => ascending 
          ? a.created_at.compareTo(b.created_at)
          : b.created_at.compareTo(a.created_at));
        break;
      case 'favorite':
        sorted.sort((a, b) => ascending 
          ? a.is_favorite.toString().compareTo(b.is_favorite.toString())
          : b.is_favorite.toString().compareTo(a.is_favorite.toString()));
        break;
      default:
        // Default sort by name
        sorted.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }
    
    return sorted;
  }

  // Get contact suggestions based on input
  List<Contact> get_contact_suggestions(List<Contact> contacts, String input) {
    if (input.isEmpty) return contacts.take(10).toList();
    
    final lowercase_input = input.toLowerCase();
    final suggestions = contacts.where((contact) {
      return contact.name.toLowerCase().startsWith(lowercase_input) ||
             contact.email.toLowerCase().startsWith(lowercase_input) ||
             contact.name.toLowerCase().contains(lowercase_input) ||
             contact.email.toLowerCase().contains(lowercase_input);
    }).toList();
    
    // Sort by relevance (exact matches first)
    suggestions.sort((a, b) {
      final a_name_starts = a.name.toLowerCase().startsWith(lowercase_input);
      final b_name_starts = b.name.toLowerCase().startsWith(lowercase_input);
      final a_email_starts = a.email.toLowerCase().startsWith(lowercase_input);
      final b_email_starts = b.email.toLowerCase().startsWith(lowercase_input);
      
      if (a_name_starts && !b_name_starts) return -1;
      if (!a_name_starts && b_name_starts) return 1;
      if (a_email_starts && !b_email_starts) return -1;
      if (!a_email_starts && b_email_starts) return 1;
      
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    
    return suggestions.take(10).toList();
  }

  // Merge duplicate contacts
  List<Contact> merge_duplicate_contacts(List<Contact> contacts) {
    final unique_contacts = <Contact>[];
    final seen_emails = <String>{};
    
    for (final contact in contacts) {
      if (!seen_emails.contains(contact.email)) {
        unique_contacts.add(contact);
        seen_emails.add(contact.email);
      } else {
        // Find existing contact and merge information
        final existing_index = unique_contacts.indexWhere((c) => c.email == contact.email);
        if (existing_index != -1) {
          final existing = unique_contacts[existing_index];
          final merged = existing.copy_with(
            name: existing.name.isEmpty ? contact.name : existing.name,
            phone: existing.phone ?? contact.phone,
            company: existing.company ?? contact.company,
            notes: existing.notes ?? contact.notes,
            is_favorite: existing.is_favorite || contact.is_favorite,
          );
          unique_contacts[existing_index] = merged;
        }
      }
    }
    
    return unique_contacts;
  }

  // Export contacts to various formats
  String export_contacts_csv(List<Contact> contacts) {
    final csv_lines = <String>['Name,Email,Phone,Company,Notes,Created,Updated,Favorite'];
    
    for (final contact in contacts) {
      csv_lines.add([
        contact.name,
        contact.email,
        contact.phone ?? '',
        contact.company ?? '',
        contact.notes ?? '',
        contact.created_at.toIso8601String(),
        contact.updated_at.toIso8601String(),
        contact.is_favorite.toString(),
      ].map((field) => '"${field.replaceAll('"', '""')}"').join(','));
    }
    
    return csv_lines.join('\n');
  }

  String export_contacts_vcf(List<Contact> contacts) {
    final vcf_lines = <String>[];
    
    for (final contact in contacts) {
      vcf_lines.add('BEGIN:VCARD');
      vcf_lines.add('VERSION:3.0');
      vcf_lines.add('FN:${contact.name}');
      vcf_lines.add('EMAIL:${contact.email}');
      if (contact.phone != null) vcf_lines.add('TEL:${contact.phone}');
      if (contact.company != null) vcf_lines.add('ORG:${contact.company}');
      if (contact.notes != null) vcf_lines.add('NOTE:${contact.notes}');
      vcf_lines.add('REV:${contact.updated_at.toIso8601String()}');
      vcf_lines.add('END:VCARD');
      vcf_lines.add(''); // Empty line between contacts
    }
    
    return vcf_lines.join('\n');
  }
} 