import 'package:flutter_test/flutter_test.dart';
import 'package:field_visit_tracker/widgets/sync_status_badge.dart';
import 'package:field_visit_tracker/models/visit_model.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('status badges show their labels', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SyncStatusBadge(status: SyncStatus.failed)),
      ),
    );
    expect(find.text('Failed'), findsOneWidget);
  });
}
