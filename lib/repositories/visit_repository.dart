import '../database/database_helper.dart';
import '../models/visit_model.dart';

abstract class VisitRepository {
  Future<void> insert(Visit visit);
  Future<List<Visit>> today();
  Future<List<Visit>> withStatus(SyncStatus status);
  Future<void> updateStatus(String id, SyncStatus status, [DateTime? syncedAt]);
  Future<void> recoverInterrupted();
}

class SqliteVisitRepository implements VisitRepository {
  SqliteVisitRepository(this.db);
  final DatabaseHelper db;

  @override
  Future<void> insert(Visit visit) => db.insert(visit);

  @override
  Future<List<Visit>> today() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + 1);
    return db.query(
      where: 'visit_date >= ? AND visit_date < ?',
      args: [start.toIso8601String(), end.toIso8601String()],
    );
  }

  @override
  Future<List<Visit>> withStatus(SyncStatus status) =>
      db.query(where: 'sync_status = ?', args: [status.name]);

  @override
  Future<void> updateStatus(
    String id,
    SyncStatus status, [
    DateTime? syncedAt,
  ]) => db.updateStatus(id, status, syncedAt);

  @override
  Future<void> recoverInterrupted() => db.recoverInterrupted();
}
