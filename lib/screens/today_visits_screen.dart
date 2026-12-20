import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/visit_model.dart';
import '../viewmodels/visit_viewmodel.dart';
import '../utils/app_theme.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/visit_card.dart';
import 'add_visit_screen.dart';

class TodayVisitsScreen extends StatelessWidget {
  const TodayVisitsScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddVisitScreen()));
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visit saved on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VisitViewModel>();
    final sync = vm.syncService;
    final pending = vm.visits
        .where(
          (v) =>
              v.status == SyncStatus.pending ||
              v.status == SyncStatus.syncing ||
              v.status == SyncStatus.failed,
        )
        .length;
    final synced = vm.visits.where((v) => v.status == SyncStatus.synced).length;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.route_outlined, color: accent),
            SizedBox(width: 10),
            Text(
              'Field Visit Tracker',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Add visit'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
              children: [
                Text(
                  formatDay(DateTime.now()).toUpperCase(),
                  style: const TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "Today's visits",
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: ink,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      _Stat(value: vm.visits.length, label: 'Total'),
                      _Stat(value: pending, label: 'Awaiting sync'),
                      _Stat(value: synced, label: 'Synced'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          sync.online ? Icons.wifi : Icons.cloud_off_outlined,
                          size: 19,
                          color: sync.online ? accent : muted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          sync.online ? 'Network available' : 'Offline',
                          style: const TextStyle(color: muted),
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: sync.online && !sync.running
                          ? () => sync.sync(retryFailed: true)
                          : null,
                      icon: const Icon(Icons.sync, size: 19),
                      label: Text(sync.running ? 'Syncing' : 'Sync now'),
                    ),
                  ],
                ),
                if (sync.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      sync.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  'Visit log',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                if (vm.loading)
                  const Center(child: CircularProgressIndicator())
                else if (vm.error != null)
                  Column(
                    children: [
                      Text(
                        vm.error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                      TextButton(
                        onPressed: vm.load,
                        child: const Text('Reload'),
                      ),
                    ],
                  )
                else if (vm.visits.isEmpty)
                  EmptyStateWidget(onAdd: () => _add(context))
                else
                  for (final visit in vm.visits)
                    VisitCard(
                      visit: visit,
                      onRetry: sync.online && !sync.running
                          ? () => sync.retry(visit.id)
                          : null,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final int value;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Color(0xffc6d9e5), fontSize: 12),
        ),
      ],
    ),
  );
}
