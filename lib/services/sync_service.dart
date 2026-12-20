import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../models/visit_model.dart';
import '../repositories/visit_repository.dart';

abstract class VisitApi {
  Future<void> send(Visit visit);
}

/// Shops prefixed with "Fail once:" fail on their first attempt in this session.
class FakeVisitApi implements VisitApi {
  final Set<String> _attempted = {};

  @override
  Future<void> send(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (visit.shopName.toLowerCase().startsWith('fail once:') &&
        _attempted.add(visit.id)) {
      throw Exception('Simulated connection failure');
    }
  }
}

class SyncService extends ChangeNotifier {
  SyncService(this.repository, this.api);
  final VisitRepository repository;
  final VisitApi api;
  bool _running = false;
  bool _requested = false;
  bool get running => _running;
  bool online = false;
  String? error;

  void setOnline(bool value) {
    online = value;
    notifyListeners();
  }

  Future<void> sync({bool retryFailed = false}) async {
    if (!online) return;
    if (_running) {
      _requested = true;
      return;
    }
    _running = true;
    error = null;
    notifyListeners();
    try {
      if (retryFailed) {
        for (final visit in await repository.withStatus(SyncStatus.failed)) {
          await repository.updateStatus(visit.id, SyncStatus.pending);
        }
      }
      do {
        _requested = false;
        final visits = await repository.withStatus(SyncStatus.pending);
        for (final visit in visits) {
          if (!online) break;
          await repository.updateStatus(visit.id, SyncStatus.syncing);
          notifyListeners();
          try {
            await api.send(visit);
          } catch (e) {
            await repository.updateStatus(visit.id, SyncStatus.failed);
            error = 'A visit could not be synced. You can retry it.';
            notifyListeners();
            continue;
          }
          await repository.updateStatus(
            visit.id,
            SyncStatus.synced,
            DateTime.now(),
          );
          notifyListeners();
        }
      } while (_requested && online);
    } catch (e) {
      error = 'Sync could not finish. Please try again.';
    } finally {
      _running = false;
      notifyListeners();
    }
  }

  Future<void> retry(String id) async {
    if (_running || !online) return;
    try {
      await repository.updateStatus(id, SyncStatus.pending);
      notifyListeners();
      await sync();
    } catch (e) {
      error = 'Could not retry this visit.';
      notifyListeners();
    }
  }
}

bool hasConnection(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);
