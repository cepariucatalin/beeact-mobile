import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';

class CreateApiaryScreen extends StatefulWidget {
  const CreateApiaryScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<CreateApiaryScreen> createState() => _CreateApiaryScreenState();
}

class _CreateApiaryScreenState extends State<CreateApiaryScreen> {
  final _nameController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.createApiary)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.apiaryName),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _latitudeController,
              decoration: InputDecoration(labelText: l10n.latitude),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _longitudeController,
              decoration: InputDecoration(labelText: l10n.longitude),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(labelText: l10n.notes),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.appState.isBusy ? null : _submit,
              child: Text(l10n.saveApiary),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    try {
      await widget.appState.createApiary(
        name: _nameController.text.trim(),
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.appState.errorMessage ?? context.l10n.failedCreateApiary)),
      );
    }
  }
}
