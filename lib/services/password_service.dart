import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/password_entry.dart';

class PasswordService {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'passwords.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE passwords (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            service TEXT,
            username TEXT,
            password TEXT
          )
        ''');
      },
    );
  }

  Future<List<PasswordEntry>> getAll() async {
    final dbClient = await db;
    final maps = await dbClient.query('passwords');
    return maps.map((e) => PasswordEntry.fromMap(e)).toList();
  }

  Future<void> insert(PasswordEntry entry) async {
    final dbClient = await db;
    await dbClient.insert('passwords', entry.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
