import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/inventory_item.dart';

class InventoryService {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'inventory.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE inventory(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            quantity INTEGER,
            price REAL
          )
        ''');
      },
    );
  }

  Future<List<InventoryItem>> getAll() async {
    final database = await db;
    final maps = await database.query('inventory');
    return maps.map((map) => InventoryItem.fromMap(map)).toList();
  }

  Future<int> insert(InventoryItem item) async {
    final database = await db;
    return await database.insert('inventory', item.toMap());
  }

  Future<int> update(InventoryItem item) async {
    final database = await db;
    return await database.update('inventory', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<int> delete(int id) async {
    final database = await db;
    return await database.delete('inventory', where: 'id = ?', whereArgs: [id]);
  }
}
