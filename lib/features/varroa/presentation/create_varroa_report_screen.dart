import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/features/apiaries/data/models/apiary.dart';
import 'package:flutter/material.dart';

class CreateVarroaReportScreen extends StatefulWidget {
  const CreateVarroaReportScreen({
    super.key,
    required this.appState,
    required this.apiaries,
  });

  final AppState appState;
  final List<Apiary> apiaries;

  @override
  State<CreateVarroaReportScreen> createState() => _CreateVarroaReportScreenState();
}

class _CreateVarroaReportScreenState extends State<CreateVarroaReportScreen> {
  late int _selectedApiaryId;
  final _methodController = TextEditingController(text: 'alcohol wash');
  final _mitesController = TextEditingController(text: '0');
  final _sampleSizeController = TextEditingController(text: '300');
  final _dateController = TextEditingController(text: formatDate(DateTime.now()));
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedApiaryId = widget.apiaries.first.id;
    _syncCoordinates();
  }

  @override
  void dispose() {
    _methodController.dispose();
    _mitesController.dispose();
    _sampleSizeController.dispose();
    _dateController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedApiary = widget.apiaries.firstWhere((apiary) => apiary.id == _selectedApiaryId);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.varroaReport)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            DropdownButtonFormField<int>(
              initialValue: _selectedApiaryId,
              items: widget.apiaries
                  .map(
                    (apiary) => DropdownMenuItem<int>(
                      value: apiary.id,
                      child: Text(apiary.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedApiaryId = value;
                  _syncCoordinates();
                });
              },
              decoration: InputDecoration(labelText: l10n.apiary),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.usingApiaryCoordinates(selectedApiary.name),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _methodController,
              decoration: InputDecoration(labelText: l10n.method),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _mitesController,
              decoration: InputDecoration(labelText: l10n.mitesCount),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sampleSizeController,
              decoration: InputDecoration(labelText: l10n.sampleSize),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dateController,
              decoration: InputDecoration(labelText: l10n.dateYmd),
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
            const SizedBox(height: 20),
            FilledButton(
              onPressed: widget.appState.isBusy ? null : _submit,
              child: Text(l10n.saveReport),
            ),
          ],
        ),
      ),
    );
  }

  void _syncCoordinates() {
    final apiary = widget.apiaries.firstWhere((item) => item.id == _selectedApiaryId);
    _latitudeController.text = apiary.latitude.toString();
    _longitudeController.text = apiary.longitude.toString();
  }

  Future<void> _submit() async {
    try {
      await widget.appState.createVarroaReport(
        apiaryId: _selectedApiaryId,
        method: _methodController.text.trim(),
        mitesCount: int.parse(_mitesController.text.trim()),
        sampleSize: int.parse(_sampleSizeController.text.trim()),
        date: DateTime.parse(_dateController.text.trim()),
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
      );

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.appState.errorMessage ?? context.l10n.failedCreateVarroaReport)),
      );
    }
  }
}
