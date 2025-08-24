import 'package:enough_mail/enough_mail.dart';

class Contact {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? company;
  final String? notes;
  final DateTime created_at;
  final DateTime updated_at;
  final bool is_favorite;

  Contact({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.company,
    this.notes,
    required this.created_at,
    required this.updated_at,
    this.is_favorite = false,
  });

  // Factory constructor from enough_mail's MailAddress
  factory Contact.from_mail_address(MailAddress mail_address) {
    final id = '${mail_address.email}_${DateTime.now().millisecondsSinceEpoch}';
    final name = mail_address.personalName ?? mail_address.email.split('@')[0];
    
    return Contact(
      id: id,
      name: name,
      email: mail_address.email,
      created_at: DateTime.now(),
      updated_at: DateTime.now(),
    );
  }

  // Factory constructor from email string
  factory Contact.from_email(String email) {
    final id = '${email}_${DateTime.now().millisecondsSinceEpoch}';
    final name = email.split('@')[0];
    
    return Contact(
      id: id,
      name: name,
      email: email,
      created_at: DateTime.now(),
      updated_at: DateTime.now(),
    );
  }

  // Factory constructor from email string (alias for from_email)
  factory Contact.from_email_string(String email_string) {
    return Contact.from_email(email_string);
  }

  // Copy with method for updating contact properties
  Contact copy_with({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? notes,
    DateTime? created_at,
    DateTime? updated_at,
    bool? is_favorite,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      notes: notes ?? this.notes,
      created_at: created_at ?? this.created_at,
      updated_at: updated_at ?? DateTime.now(),
      is_favorite: is_favorite ?? this.is_favorite,
    );
  }

  // Convert to map for storage or serialization
  Map<String, dynamic> to_map() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'notes': notes,
      'created_at': created_at.toIso8601String(),
      'updated_at': updated_at.toIso8601String(),
      'is_favorite': is_favorite,
    };
  }

  // Factory constructor from map
  factory Contact.from_map(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      company: map['company'],
      notes: map['notes'],
      created_at: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
      updated_at: DateTime.tryParse(map['updated_at'] ?? '') ?? DateTime.now(),
      is_favorite: map['is_favorite'] ?? false,
    );
  }

  // Convert to enough_mail's MailAddress
  MailAddress to_mail_address() {
    return MailAddress(name, email);
  }

  // Get display name (name if available, otherwise email)
  String get display_name {
    return name.isNotEmpty ? name : email;
  }

  // Get initials for avatar display
  String get initials {
    if (name.isEmpty) {
      return email.substring(0, 2).toUpperCase();
    }
    
    final name_parts = name.split(' ');
    if (name_parts.length >= 2) {
      return '${name_parts[0][0]}${name_parts[1][0]}'.toUpperCase();
    } else {
      return name.substring(0, 2).toUpperCase();
    }
  }

  // Check if contact has complete information
  bool get is_complete {
    return name.isNotEmpty && email.isNotEmpty;
  }

  // Validate email format
  bool get is_valid_email {
    final email_regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return email_regex.hasMatch(email);
  }

  @override
  String toString() {
    return 'Contact(id: $id, name: $name, email: $email)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Contact && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
} 