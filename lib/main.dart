import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'database/database_helper.dart';
import 'repositories/visit_repository.dart';
import 'services/sync_service.dart';
import 'viewmodels/visit_viewmodel.dart';
import 'screens/today_visits_screen.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = SqliteVisitRepository(DatabaseHelper());
  final sync = SyncService(repository, FakeVisitApi());
  runApp(FieldVisitApp(viewModel: VisitViewModel(repository, sync)));
}

class FieldVisitApp extends StatelessWidget {
  const FieldVisitApp({super.key, required this.viewModel});
  final VisitViewModel viewModel;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<VisitViewModel>(
    create: (_) => viewModel..initialize(),
    child: MaterialApp(
      title: 'Field Visit Tracker',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const TodayVisitsScreen(),
    ),
  );
}
