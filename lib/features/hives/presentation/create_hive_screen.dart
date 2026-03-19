import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/features/apiaries/data/models/apiary.dart';
import 'package:flutter/material.dart';

class CreateHiveScreen extends StatefulWidget {
  const CreateHiveScreen({
    super.key,
    required this.appState,
    required this.apiary,
  });

  final AppState appState;
  final Apiary apiary;

  @override
  State<CreateHiveScreen> createState() => _CreateHiveScreenState();
}

class _CreateHiveScreenState extends State<CreateHiveScreen> {
  final _nameController = TextEditingController();
  final _hiveTypeController = TextEditingController(text: 'Langstroth');
  final _queenYearController = TextEditingController();
  final _statusController = TextEditingController(text: 'active');

  @override
  void dispose() {
    _nameController.dispose();
    _hiveTypeController.dispose();
    _queenYearController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.createHive)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Text(
              l10n.apiaryLabel(widget.apiary.name),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.hiveName),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _hiveTypeController,
              decoration: InputDecoration(labelText: l10n.hiveType),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _queenYearController,
              decoration: InputDecoration(labelText: l10n.queenYear),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _statusController,
              decoration: InputDecoration(labelText: l10n.status),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.appState.isBusy ? null : _submit,
              child: Text(l10n.saveHive),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    try {
      await widget.appState.createHive(
        apiaryId: widget.apiary.id,
        name: _nameController.text.trim(),
        hiveType: _hiveTypeController.text.trim(),
        status: _statusController.text.trim(),
        queenYear: _queenYearController.text.trim().isEmpty
            ? null
            : int.parse(_queenYearController.text.trim()),
      );

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.appState.errorMessage ?? context.l10n.failedCreateHive)),
      );
    }
  }
}
