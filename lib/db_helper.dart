// lib/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'password.dart';
import 'package:path_provider/path_provider.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('passwords.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE passwords(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        username TEXT NOT NULL,
        password TEXT NOT NULL,
        note TEXT
      )
    ''');
  }

  Future<int> insertPassword(PasswordEntry p) async {
    final db = await database;
    return await db.insert('passwords', p.toMap());
  }

  Future<List<PasswordEntry>> getAllPasswords() async {
    final db = await database;
    final res = await db.query('passwords', orderBy: 'id DESC');
    return res.map((e) => PasswordEntry.fromMap(e)).toList();
  }

  Future<int> updatePassword(PasswordEntry p) async {
    final db = await database;
    return await db.update('passwords', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  Future<int> deletePassword(int id) async {
    final db = await database;
    return await db.delete('passwords', where: 'id = ?', whereArgs: [id]);
  }
}
