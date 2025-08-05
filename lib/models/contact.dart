class Contact {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? company;
  final String? notes;
  final DateTime created_at;
  final DateTime updated_at;

  Contact({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.company,
    this.notes,
    required this.created_at,
    required this.updated_at,
  });

  factory Contact.from_map(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      company: map['company'],
      notes: map['notes'],
      created_at: DateTime.parse(map['created_at']),
      updated_at: DateTime.parse(map['updated_at']),
    );
  }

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
    };
  }

  Contact copy_with({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? notes,
    DateTime? created_at,
    DateTime? updated_at,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      notes: notes ?? this.notes,
      created_at: created_at ?? this.created_at,
      updated_at: updated_at ?? this.updated_at,
    );
  }
} 