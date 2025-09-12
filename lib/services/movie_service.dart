import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';

class MovieService {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'movies.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE movies(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            director TEXT,
            year INTEGER
          )
        ''');
      },
    );
  }

  Future<List<Movie>> getAll({String? query}) async {
    final database = await db;
    List<Map<String, dynamic>> maps;
    if (query != null && query.isNotEmpty) {
      maps = await database.query(
        'movies',
        where: 'title LIKE ? OR director LIKE ?',
        whereArgs: ['%$query%', '%$query%'],
      );
    } else {
      maps = await database.query('movies');
    }
    return maps.map((map) => Movie.fromMap(map)).toList();
  }

  Future<int> insert(Movie movie) async {
    final database = await db;
    return await database.insert('movies', movie.toMap());
  }

  Future<int> update(Movie movie) async {
    final database = await db;
    return await database.update('movies', movie.toMap(), where: 'id = ?', whereArgs: [movie.id]);
  }

  Future<int> delete(int id) async {
    final database = await db;
    return await database.delete('movies', where: 'id = ?', whereArgs: [id]);
  }
}
