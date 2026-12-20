import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({super.key, required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xffdce5eb)),
    ),
    child: Column(
      children: [
        const CircleAvatar(
          radius: 30,
          backgroundColor: Color(0xffe0f1ef),
          child: Icon(Icons.assignment_outlined, color: accent, size: 30),
        ),
        const SizedBox(height: 16),
        Text('No visits today', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'Log your first shop visit. It will be saved even without a signal.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('Log a visit'),
        ),
      ],
    ),
  );
}
