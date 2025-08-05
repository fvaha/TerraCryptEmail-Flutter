import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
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

  Future<List<Contact>> search_contacts(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contacts',
      where: 'name LIKE ? OR email LIKE ? OR company LIKE ?',
      whereArgs: ['%$query%', '%$query%', '%$query%'],
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Contact.from_map(maps[i]));
  }
} 