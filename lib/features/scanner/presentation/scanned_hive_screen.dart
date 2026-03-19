import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:beeact_mobile/features/hives/presentation/hive_details_screen.dart';
import 'package:beeact_mobile/features/inspections/data/models/inspection.dart';
import 'package:beeact_mobile/features/inspections/presentation/create_inspection_screen.dart';
import 'package:beeact_mobile/features/treatments/data/models/treatment.dart';
import 'package:beeact_mobile/features/treatments/presentation/create_treatment_screen.dart';
import 'package:flutter/material.dart';

class ScannedHiveScreen extends StatefulWidget {
  const ScannedHiveScreen({
    super.key,
    required this.appState,
    required this.hive,
    required this.scannedCode,
  });

  final AppState appState;
  final Hive hive;
  final String scannedCode;

  @override
  State<ScannedHiveScreen> createState() => _ScannedHiveScreenState();
}

class _ScannedHiveScreenState extends State<ScannedHiveScreen> {
  Inspection? _latestInspection;
  Treatment? _latestTreatment;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSnapshot();
  }

  Future<void> _loadSnapshot() async {
    final inspections = await widget.appState.fetchInspectionsForHive(hiveId: widget.hive.id);
    final treatments = await widget.appState.fetchTreatmentsForHive(hiveId: widget.hive.id);
    if (!mounted) return;
    setState(() {
      _latestInspection = inspections.isEmpty ? null : inspections.first;
      _latestTreatment = treatments.isEmpty ? null : treatments.first;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final apiary = _resolveApiaryName();
    final hiveState = _deriveHiveState(context, _latestInspection);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.hiveReady),
      ),
      body: RefreshIndicator(
        onRefresh: _loadSnapshot,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    BrandTheme.panelSoft,
                    BrandTheme.night,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: hiveState.color.withValues(alpha: 0.28)),
                boxShadow: [
                  BoxShadow(
                    color: hiveState.color.withValues(alpha: 0.14),
                    blurRadius: 28,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: hiveState.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      hiveState.label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: hiveState.color,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.hive.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.hive.hiveType} • ${widget.hive.status}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: BrandTheme.muted,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.scannedCodeLabel(widget.scannedCode),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: BrandTheme.cyan,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (apiary != null)
              Card(
                    child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(l10n.apiaryContext),
                  subtitle: Text(apiary),
                ),
              ),
            const SizedBox(height: 8),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.fact_check_outlined),
                  title: Text(l10n.latestInspection),
                  subtitle: Text(
                    _latestInspection == null
                        ? l10n.noInspectionHistory
                        : '${formatDate(_latestInspection!.date)} • ${l10n.broodHoneyPollen(_latestInspection!.broodFrames, _latestInspection!.honeyFrames, _latestInspection!.pollenFrames)}',
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.medication_outlined),
                  title: Text(l10n.latestTreatment),
                  subtitle: Text(
                    _latestTreatment == null
                        ? l10n.noTreatmentHistory
                        : '${_latestTreatment!.productName} • ${formatDate(_latestTreatment!.date)}',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              l10n.scannedHiveOverview,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CreateInspectionScreen(
                            appState: widget.appState,
                            hive: widget.hive,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(l10n.startInspection),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HiveDetailsScreen(
                            hive: widget.hive,
                            appState: widget.appState,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.hive_outlined),
                    label: Text(l10n.openHive),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CreateTreatmentScreen(
                            appState: widget.appState,
                            hive: widget.hive,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.shield_moon_outlined),
                    label: Text(l10n.addTreatmentCta),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  _HiveState _deriveHiveState(BuildContext context, Inspection? inspection) {
    final l10n = context.l10n;
    if (inspection == null) {
      return _HiveState(label: l10n.stableHive, color: BrandTheme.cyan);
    }

    final vitalityScore = (inspection.broodFrames * 2) +
        inspection.honeyFrames +
        inspection.pollenFrames +
        (inspection.queenSeen ? 2 : 0);

    if (vitalityScore >= 12) {
      return _HiveState(label: l10n.thrivingHive, color: BrandTheme.mint);
    }
    if (vitalityScore >= 7) {
      return _HiveState(label: l10n.stableHive, color: const Color(0xFFFFC857));
    }
    return _HiveState(label: l10n.attentionNeeded, color: const Color(0xFFFF6B6B));
  }

  String? _resolveApiaryName() {
    for (final apiary in widget.appState.apiaries) {
      if (apiary.id == widget.hive.apiaryId) {
        return apiary.name;
      }
    }
    return null;
  }
}

class _HiveState {
  const _HiveState({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;
}
