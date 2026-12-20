import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/visit_model.dart';
import '../viewmodels/visit_viewmodel.dart';
import '../utils/app_theme.dart';

class AddVisitScreen extends StatefulWidget {
  const AddVisitScreen({super.key});
  @override
  State<AddVisitScreen> createState() => _AddVisitScreenState();
}

class _AddVisitScreenState extends State<AddVisitScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _notes = TextEditingController();
  VisitOutcome? _outcome;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final vm = context.read<VisitViewModel>();
    final saved = await vm.add(_name.text, _outcome!, _notes.text);
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error ?? 'Could not save visit.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<VisitViewModel>().saving;
    return Scaffold(
      appBar: AppBar(title: const Text('Add visit')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Log a shop visit',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your visit is saved on this device first.',
                    style: TextStyle(color: muted),
                  ),
                  const SizedBox(height: 26),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Shop name',
                      hintText: 'e.g. Market Corner',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a shop name.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<VisitOutcome>(
                    initialValue: _outcome,
                    decoration: const InputDecoration(
                      labelText: 'Visit outcome',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    items: VisitOutcome.values
                        .map(
                          (outcome) => DropdownMenuItem(
                            value: outcome,
                            child: Text(outcome.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _outcome = value),
                    validator: (value) =>
                        value == null ? 'Select an outcome.' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notes,
                    maxLines: 4,
                    minLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      alignLabelWithHint: true,
                      hintText: 'Add details for your next visit',
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: saving ? null : _save,
                    icon: saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(saving ? 'Saving…' : 'Save visit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
