import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/project.dart';

class ProjectService {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'projects.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            description TEXT,
            status TEXT
          )
        ''');
      },
    );
  }

  Future<List<Project>> getAll({String? status}) async {
    final database = await db;
    List<Map<String, dynamic>> maps;
    if (status != null) {
      maps = await database.query('projects', where: 'status = ?', whereArgs: [status]);
    } else {
      maps = await database.query('projects');
    }
    return maps.map((map) => Project.fromMap(map)).toList();
  }

  Future<int> insert(Project project) async {
    final database = await db;
    return await database.insert('projects', project.toMap());
  }

  Future<int> update(Project project) async {
    final database = await db;
    return await database.update('projects', project.toMap(), where: 'id = ?', whereArgs: [project.id]);
  }

  Future<int> delete(int id) async {
    final database = await db;
    return await database.delete('projects', where: 'id = ?', whereArgs: [id]);
  }
}
