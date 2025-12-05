

import 'package:sqflite/sqflite.dart';

import 'package:path/path.dart';
import '../models/health_record.dart';

class HealthDB {
  static final HealthDB instance = HealthDB._init();
  static Database? _db;
  HealthDB._init();

  Future<Database> get db async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'healthmate.db');
    _db = await openDatabase(path, version: 1, onCreate: _createDB);
    return _db!;
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE health_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        steps INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        water INTEGER NOT NULL
      )
    ''');
    // Insert dummy records
    await db.insert('health_records', {
      'date': DateTime.now().toIso8601String().substring(0, 10),
      'steps': 3500,
      'calories': 220,
      'water': 1200
    });
    await db.insert('health_records', {
      'date': DateTime.now()
          .subtract(const Duration(days: 1))
          .toIso8601String()
          .substring(0, 10),
      'steps': 7000,
      'calories': 450,
      'water': 1800
    });
  }

  Future<List<HealthRecord>> getAll() async {
    final database = await db;
    final res = await database.query('health_records', orderBy: 'date DESC');
    return res.map((r) => HealthRecord.fromMap(r)).toList();
  }

  Future<int> insert(HealthRecord record) async {
    final database = await db;
    return await database.insert('health_records', record.toMap());
  }

  Future<int> update(HealthRecord record) async {
    final database = await db;
    return await database.update('health_records', record.toMap(),
        where: 'id=?', whereArgs: [record.id]);
  }

  Future<int> delete(int id) async {
    final database = await db;
    return await database
        .delete('health_records', where: 'id=?', whereArgs: [id]);
  }

  Future<List<HealthRecord>> getByDate(String date) async {
    final database = await db;
    final res = await database.query('health_records',
        where: 'date=?', whereArgs: [date], orderBy: 'date DESC');
    return res.map((r) => HealthRecord.fromMap(r)).toList();
  }

  Future close() async {
    final database = await db;
    await database.close();
    _db = null;
  }
}
