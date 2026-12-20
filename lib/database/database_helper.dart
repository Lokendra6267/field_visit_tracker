import 'package:sqflite/sqflite.dart';
import '../models/visit_model.dart';

class DatabaseHelper {
  Database? _database;
  Future<Database> get database async => _database ??= await _open();

  Future<Database> _open() async {
    final path = '${await getDatabasesPath()}/field_visits.db';
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''CREATE TABLE visits (
        id TEXT PRIMARY KEY,
        shop_name TEXT NOT NULL,
        outcome TEXT NOT NULL,
        notes TEXT,
        visit_date TEXT NOT NULL,
        sync_status TEXT NOT NULL CHECK(sync_status IN ('pending','syncing','synced','failed')),
        created_at TEXT NOT NULL,
        synced_at TEXT
      )''');
        await db.execute('CREATE INDEX visits_date ON visits(visit_date)');
      },
    );
  }

  Future<void> insert(Visit visit) async {
    await (await database).insert('visits', visit.toMap());
  }

  Future<List<Visit>> query({String? where, List<Object?>? args}) async {
    final rows = await (await database).query(
      'visits',
      where: where,
      whereArgs: args,
      orderBy: 'visit_date DESC',
    );
    return rows.map(Visit.fromMap).toList();
  }

  Future<void> updateStatus(
    String id,
    SyncStatus status,
    DateTime? syncedAt,
  ) async {
    await (await database).update(
      'visits',
      {'sync_status': status.name, 'synced_at': syncedAt?.toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> recoverInterrupted() async {
    await (await database).update(
      'visits',
      {'sync_status': SyncStatus.pending.name},
      where: 'sync_status = ?',
      whereArgs: [SyncStatus.syncing.name],
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
