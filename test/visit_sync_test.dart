import 'package:flutter_test/flutter_test.dart';
import 'package:field_visit_tracker/models/visit_model.dart';
import 'package:field_visit_tracker/repositories/visit_repository.dart';
import 'package:field_visit_tracker/services/sync_service.dart';

class MemoryRepository implements VisitRepository {
  final Map<String, Visit> rows = {};

  @override
  Future<void> insert(Visit visit) async {
    rows[visit.id] = visit;
  }

  @override
  Future<List<Visit>> today() async => rows.values.toList();
  @override
  Future<List<Visit>> withStatus(SyncStatus status) async =>
      rows.values.where((visit) => visit.status == status).toList();
  @override
  Future<void> updateStatus(
    String id,
    SyncStatus status, [
    DateTime? syncedAt,
  ]) async {
    final map = rows[id]!.toMap()
      ..['sync_status'] = status.name
      ..['synced_at'] = syncedAt?.toIso8601String();
    rows[id] = Visit.fromMap(map);
  }

  @override
  Future<void> recoverInterrupted() async {
    for (final visit in await withStatus(SyncStatus.syncing)) {
      await updateStatus(visit.id, SyncStatus.pending);
    }
  }
}

class ScriptedApi implements VisitApi {
  ScriptedApi({this.failures = 0});
  int failures;
  int calls = 0;
  @override
  Future<void> send(Visit visit) async {
    calls++;
    if (failures > 0) {
      failures--;
      throw Exception('Simulated failure');
    }
  }
}

void main() {
  late MemoryRepository repo;
  late Visit visit;

  setUp(() {
    repo = MemoryRepository();
    visit = Visit.create(
      'Corner Shop',
      VisitOutcome.interested,
      'Call next week',
    );
  });

  test('adding a visit preserves its data and starts pending', () async {
    await repo.insert(visit);
    final saved = (await repo.today()).single;
    expect(saved.shopName, 'Corner Shop');
    expect(saved.status, SyncStatus.pending);
    expect(Visit.fromMap(saved.toJson()).id, saved.id);
  });

  test('successful sync stores a timestamp', () async {
    await repo.insert(visit);
    final sync = SyncService(repo, ScriptedApi())..setOnline(true);
    await sync.sync();
    expect(repo.rows[visit.id]!.status, SyncStatus.synced);
    expect(repo.rows[visit.id]!.syncedAt, isNotNull);
    sync.dispose();
  });

  test('failure keeps local data and manual retry succeeds', () async {
    await repo.insert(visit);
    final sync = SyncService(repo, ScriptedApi(failures: 1))..setOnline(true);
    await sync.sync();
    expect(repo.rows[visit.id]!.status, SyncStatus.failed);
    expect((await repo.today()).single.notes, 'Call next week');
    await sync.retry(visit.id);
    expect(repo.rows[visit.id]!.status, SyncStatus.synced);
    sync.dispose();
  });

  test('offline sync leaves visits pending', () async {
    await repo.insert(visit);
    final api = ScriptedApi();
    final sync = SyncService(repo, api);
    await sync.sync();
    expect(api.calls, 0);
    expect(repo.rows[visit.id]!.status, SyncStatus.pending);
    sync.dispose();
  });

  test('interrupted sync is recovered without deleting data', () async {
    await repo.insert(visit);
    await repo.updateStatus(visit.id, SyncStatus.syncing);
    await repo.recoverInterrupted();
    expect(repo.rows[visit.id]!.status, SyncStatus.pending);
  });
}
