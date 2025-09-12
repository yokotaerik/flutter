import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class TaskService {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'tasks.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            priority TEXT
          )
        ''');
      },
    );
  }

  Future<List<Task>> getAll() async {
    final database = await db;
    // Ordena por prioridade: Alta > Média > Baixa
    final maps = await database.rawQuery('''
      SELECT * FROM tasks
      ORDER BY CASE priority
        WHEN 'Alta' THEN 1
        WHEN 'Média' THEN 2
        WHEN 'Baixa' THEN 3
        ELSE 4 END, id DESC
    ''');
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  Future<int> insert(Task task) async {
    final database = await db;
    return await database.insert('tasks', task.toMap());
  }

  Future<int> update(Task task) async {
    final database = await db;
    return await database.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<int> delete(int id) async {
    final database = await db;
    return await database.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
