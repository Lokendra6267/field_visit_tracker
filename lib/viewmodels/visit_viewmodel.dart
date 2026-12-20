import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../models/visit_model.dart';
import '../repositories/visit_repository.dart';
import '../services/sync_service.dart';

class VisitViewModel extends ChangeNotifier {
  VisitViewModel(
    this.repository,
    this.syncService, {
    Connectivity? connectivity,
  }) : connectivity = connectivity ?? Connectivity();
  final VisitRepository repository;
  final SyncService syncService;
  final Connectivity connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  List<Visit> visits = [];
  bool loading = true;
  bool saving = false;
  String? error;
  int _loadVersion = 0;
  bool _disposed = false;

  Future<void> initialize() async {
    syncService.addListener(_onSyncChanged);
    try {
      await repository.recoverInterrupted();
      await load();
      _subscription = connectivity.onConnectivityChanged.listen(
        _onConnectivity,
        onError: (Object e) {
          error = 'Unable to monitor connectivity.';
          _notify();
        },
      );
      _onConnectivity(await connectivity.checkConnectivity());
    } catch (e) {
      loading = false;
      error = 'Could not initialize local visits. Please restart the app.';
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _onConnectivity(List<ConnectivityResult> results) {
    final wasOnline = syncService.online;
    final online = hasConnection(results);
    syncService.setOnline(online);
    if (online && !wasOnline) unawaited(syncService.sync());
  }

  void _onSyncChanged() {
    unawaited(load());
    _notify();
  }

  Future<void> load() async {
    final version = ++_loadVersion;
    try {
      final result = await repository.today();
      if (version != _loadVersion || _disposed) return;
      visits = result;
      error = null;
    } catch (e) {
      if (version != _loadVersion) return;
      error = 'Could not load visits from local storage.';
    }
    loading = false;
    _notify();
  }

  Future<bool> add(String name, VisitOutcome outcome, String notes) async {
    if (saving || name.trim().isEmpty) return false;
    saving = true;
    error = null;
    _notify();
    try {
      await repository.insert(Visit.create(name, outcome, notes));
      await load();
      if (syncService.online) unawaited(syncService.sync());
      return true;
    } catch (e) {
      error = 'Could not save the visit. Please try again.';
      return false;
    } finally {
      saving = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    syncService.removeListener(_onSyncChanged);
    super.dispose();
  }
}
