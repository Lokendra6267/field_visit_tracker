import 'package:flutter/material.dart';
import '../models/visit_model.dart';

class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({super.key, required this.status});
  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (status) {
      SyncStatus.pending => (
        'Pending',
        const Color(0xff8a5800),
        Icons.schedule,
      ),
      SyncStatus.syncing => ('Syncing', const Color(0xff2456a6), Icons.sync),
      SyncStatus.synced => (
        'Synced',
        const Color(0xff176b48),
        Icons.check_circle_outline,
      ),
      SyncStatus.failed => (
        'Failed',
        const Color(0xffa33132),
        Icons.error_outline,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
