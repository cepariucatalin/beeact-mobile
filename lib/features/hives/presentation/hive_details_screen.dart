import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/widgets/hexagon_background.dart';
import 'package:beeact_mobile/features/assistant/presentation/hive_assistant_screen.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:beeact_mobile/features/inspections/presentation/create_inspection_screen.dart';
import 'package:beeact_mobile/features/treatments/presentation/create_treatment_screen.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class HiveDetailsScreen extends StatefulWidget {
  const HiveDetailsScreen({
    super.key,
    required this.hive,
    required this.appState,
  });

  final Hive hive;
  final AppState appState;

  @override
  State<HiveDetailsScreen> createState() => _HiveDetailsScreenState();
}

class _HiveDetailsScreenState extends State<HiveDetailsScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.loadInspections(hiveId: widget.hive.id);
    widget.appState.loadTreatments(hiveId: widget.hive.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inspections = widget.appState.inspections;
    final treatments = widget.appState.treatments;
    final latestInspection = inspections.isNotEmpty ? inspections.first : null;
    final latestTreatment = treatments.isNotEmpty ? treatments.first : null;
    final statusColor = _statusColor(widget.hive.status);

    return Scaffold(
      appBar: AppBar(title: Text(widget.hive.name)),
      body: Stack(
        children: [
          const Align(
            alignment: Alignment.topCenter,
            child: HexagonBackground(height: 220),
          ),
          RefreshIndicator(
            onRefresh: () async {
              await widget.appState.loadInspections(hiveId: widget.hive.id);
              await widget.appState.loadTreatments(hiveId: widget.hive.id);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [BrandTheme.panelSoft, BrandTheme.night],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: BrandTheme.cyan.withValues(alpha: 0.18)),
                    boxShadow: [
                      BoxShadow(
                        color: BrandTheme.cyan.withValues(alpha: 0.14),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                              color: statusColor.withValues(alpha: 0.26)),
                        ),
                        child: Text(
                          widget.hive.status,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        widget.hive.name,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.hive.hiveType,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: BrandTheme.muted,
                                ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _HiveStatTile(
                              label: l10n.queenYearLabel,
                              value: widget.hive.queenYear?.toString() ??
                                  l10n.unknown,
                              accent: BrandTheme.mint,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _HiveStatTile(
                              label: l10n.latestInspection,
                              value: latestInspection != null
                                  ? formatDate(latestInspection.date)
                                  : l10n.unknown,
                              accent: BrandTheme.cyan,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionBlock(
                  eyebrow: l10n.recommendedActions,
                  title: l10n.startInspection,
                  subtitle: l10n.scannedHiveOverview,
                  child: Column(
                    children: [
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
                              icon: const Icon(Icons.fact_check_outlined),
                              label: Text(l10n.inspection),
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
                              icon: const Icon(Icons.medication_outlined),
                              label: Text(l10n.treatment),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => HiveAssistantScreen(
                                  appState: widget.appState,
                                  hive: widget.hive,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.auto_awesome),
                          label: Text(l10n.askBeeActAi),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionBlock(
                  eyebrow: l10n.qrCode,
                  title: l10n.beeActHiveCode,
                  subtitle: widget.hive.name,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: QrImageView(
                          data: widget.hive.name,
                          size: 150,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: BrandTheme.night,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: BrandTheme.night,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _DetailRow(
                        icon: Icons.catching_pokemon_outlined,
                        title: l10n.hiveTypeLabel,
                        value: widget.hive.hiveType,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.event_available_outlined,
                        title: l10n.queenYearLabel,
                        value:
                            widget.hive.queenYear?.toString() ?? l10n.unknown,
                      ),
                      const SizedBox(height: 10),
                      _DetailRow(
                        icon: Icons.info_outline,
                        title: l10n.statusLabel,
                        value: widget.hive.status,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionHeader(
                  title: l10n.recentInspections,
                  subtitle: latestInspection != null
                      ? formatDate(latestInspection.date)
                      : l10n.noInspectionsYet,
                ),
                const SizedBox(height: 12),
                if (inspections.isEmpty)
                  _EmptyInfoCard(message: l10n.noInspectionsYet)
                else
                  ...inspections.map(
                    (inspection) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TimelineCard(
                        icon: inspection.queenSeen
                            ? Icons.check_circle_outline
                            : Icons.remove_circle_outline,
                        iconColor: inspection.queenSeen
                            ? BrandTheme.mint
                            : const Color(0xFFFF6B6B),
                        title: formatDate(inspection.date),
                        subtitle: l10n.broodHoneyPollen(
                          inspection.broodFrames,
                          inspection.honeyFrames,
                          inspection.pollenFrames,
                        ),
                        trailing: inspection.temperament ?? 'n/a',
                      ),
                    ),
                  ),
                const SizedBox(height: 20),
                _SectionHeader(
                  title: l10n.recentTreatments,
                  subtitle: latestTreatment != null
                      ? formatDate(latestTreatment.date)
                      : l10n.noTreatmentsYet,
                ),
                const SizedBox(height: 12),
                if (treatments.isEmpty)
                  _EmptyInfoCard(message: l10n.noTreatmentsYet)
                else
                  ...treatments.map(
                    (treatment) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TimelineCard(
                        icon: Icons.healing_outlined,
                        iconColor: BrandTheme.cyan,
                        title: treatment.productName,
                        subtitle:
                            '${treatment.treatmentType} • ${formatDate(treatment.date)}',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: BrandTheme.cyan,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: BrandTheme.muted,
                  ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: BrandTheme.muted,
              ),
        ),
      ],
    );
  }
}

class _HiveStatTile extends StatelessWidget {
  const _HiveStatTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BrandTheme.night.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: BrandTheme.muted,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: BrandTheme.text,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: BrandTheme.panelSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: BrandTheme.muted,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: BrandTheme.text,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: trailing == null
            ? null
            : Text(
                trailing!,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: BrandTheme.text,
                      fontWeight: FontWeight.w700,
                    ),
              ),
      ),
    );
  }
}

class _EmptyInfoCard extends StatelessWidget {
  const _EmptyInfoCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: BrandTheme.muted,
              ),
        ),
      ),
    );
  }
}

Color _statusColor(String status) {
  final normalized = status.toLowerCase();
  if (normalized.contains('strong') ||
      normalized.contains('healthy') ||
      normalized.contains('active')) {
    return BrandTheme.mint;
  }
  if (normalized.contains('weak') || normalized.contains('critical')) {
    return const Color(0xFFFF6B6B);
  }
  return const Color(0xFFFFC857);
}
