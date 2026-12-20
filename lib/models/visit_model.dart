import 'dart:math';

enum VisitOutcome {
  interested('Interested'),
  notInterested('Not Interested'),
  followUp('Follow-up Required'),
  orderPlaced('Order Placed');

  const VisitOutcome(this.label);
  final String label;
}

enum SyncStatus { pending, syncing, synced, failed }

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.notes,
    required this.visitDate,
    required this.createdAt,
    this.status = SyncStatus.pending,
    this.syncedAt,
  });

  factory Visit.create(String shopName, VisitOutcome outcome, String notes) {
    final now = DateTime.now();
    final random = Random.secure();
    final id = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return Visit(
      id: id,
      shopName: shopName.trim(),
      outcome: outcome,
      notes: notes.trim(),
      visitDate: now,
      createdAt: now,
    );
  }

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String notes;
  final DateTime visitDate;
  final DateTime createdAt;
  final SyncStatus status;
  final DateTime? syncedAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'shop_name': shopName,
    'outcome': outcome.name,
    'notes': notes,
    'visit_date': visitDate.toIso8601String(),
    'created_at': createdAt.toIso8601String(),
    'sync_status': status.name,
    'synced_at': syncedAt?.toIso8601String(),
  };

  Map<String, Object?> toJson() => toMap();

  factory Visit.fromMap(Map<String, Object?> map) => Visit(
    id: map['id'] as String,
    shopName: map['shop_name'] as String,
    outcome: VisitOutcome.values.byName(map['outcome'] as String),
    notes: (map['notes'] as String?) ?? '',
    visitDate: DateTime.parse(map['visit_date'] as String),
    createdAt: DateTime.parse(map['created_at'] as String),
    status: SyncStatus.values.byName(map['sync_status'] as String),
    syncedAt: map['synced_at'] == null
        ? null
        : DateTime.parse(map['synced_at'] as String),
  );
}
