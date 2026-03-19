import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/core/widgets/hexagon_background.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:flutter/material.dart';

class CreateTreatmentScreen extends StatefulWidget {
  const CreateTreatmentScreen({
    super.key,
    required this.appState,
    required this.hive,
  });

  final AppState appState;
  final Hive hive;

  @override
  State<CreateTreatmentScreen> createState() => _CreateTreatmentScreenState();
}

class _CreateTreatmentScreenState extends State<CreateTreatmentScreen> {
  final DateTime _treatmentDate = DateTime.now();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();

  String _treatmentType = 'varroa';

  @override
  void dispose() {
    _productController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addTreatment)),
      body: Stack(
        children: [
          const Align(
            alignment: Alignment.topCenter,
            child: HexagonBackground(height: 220),
          ),
          ListView(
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
                    color: BrandTheme.cyan.withValues(alpha: 0.18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.hive.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.rapidTreatmentLog,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: BrandTheme.warning,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.logTreatmentInSeconds,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    _TreatmentSummary(
                      label: l10n.treatmentDateLabel,
                      value: formatDate(_treatmentDate),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _TreatmentSection(
                title: l10n.treatmentType,
                subtitle: l10n.chooseTreatmentPurpose,
                child: Column(
                  children: [
                    _TreatmentChoiceCard(
                      label: l10n.varroaControlTreatment,
                      detail: l10n.varroaControlTreatmentHint,
                      icon: Icons.bug_report_outlined,
                      accent: const Color(0xFFFF6B6B),
                      selected: _treatmentType == 'varroa',
                      onTap: () => setState(() => _treatmentType = 'varroa'),
                    ),
                    const SizedBox(height: 12),
                    _TreatmentChoiceCard(
                      label: l10n.feedingSupportTreatment,
                      detail: l10n.feedingSupportTreatmentHint,
                      icon: Icons.water_drop_outlined,
                      accent: BrandTheme.warning,
                      selected: _treatmentType == 'feeding',
                      onTap: () => setState(() => _treatmentType = 'feeding'),
                    ),
                    const SizedBox(height: 12),
                    _TreatmentChoiceCard(
                      label: l10n.queenSupportTreatment,
                      detail: l10n.queenSupportTreatmentHint,
                      icon: Icons.hive_outlined,
                      accent: BrandTheme.mint,
                      selected: _treatmentType == 'queen_support',
                      onTap: () =>
                          setState(() => _treatmentType = 'queen_support'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _TreatmentSection(
                title: l10n.productName,
                subtitle: l10n.tapProductOrWriteCustom,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _productSuggestions(l10n).map((product) {
                        return ActionChip(
                          label: Text(product),
                          onPressed: () => setState(() {
                            _productController.text = product;
                            _productController.selection =
                                TextSelection.fromPosition(
                              TextPosition(offset: product.length),
                            );
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _productController,
                      decoration: InputDecoration(labelText: l10n.productName),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _TreatmentSection(
                title: l10n.quickFieldFlags,
                subtitle: l10n.tapToBuildNotes,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _TreatmentNoteChip(
                      label: l10n.doseAppliedFlag,
                      onTap: () => _appendQuickNote(l10n.doseAppliedFlag),
                    ),
                    _TreatmentNoteChip(
                      label: l10n.followUpNeededFlag,
                      onTap: () => _appendQuickNote(l10n.followUpNeededFlag),
                    ),
                    _TreatmentNoteChip(
                      label: l10n.goodAcceptanceFlag,
                      onTap: () => _appendQuickNote(l10n.goodAcceptanceFlag),
                    ),
                    _TreatmentNoteChip(
                      label: l10n.monitorNextVisitFlag,
                      onTap: () => _appendQuickNote(l10n.monitorNextVisitFlag),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _TreatmentSection(
                title: l10n.notes,
                subtitle: l10n.optionalShortNotes,
                child: TextField(
                  controller: _notesController,
                  decoration: InputDecoration(labelText: l10n.notes),
                  minLines: 2,
                  maxLines: 4,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: widget.appState.isBusy ? null : _submit,
                icon: const Icon(Icons.medication_outlined),
                label: Text(l10n.saveTreatment),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<String> _productSuggestions(AppLocalizations l10n) {
    switch (_treatmentType) {
      case 'feeding':
        return [l10n.syrupProduct, l10n.pattyProduct, l10n.proteinMixProduct];
      case 'queen_support':
        return [
          l10n.queenCageProduct,
          l10n.queenMarkerProduct,
          l10n.supportKitProduct
        ];
      case 'varroa':
      default:
        return [
          l10n.oxalicAcidProduct,
          l10n.formicAcidProduct,
          l10n.thymolProduct
        ];
    }
  }

  void _appendQuickNote(String note) {
    final current = _notesController.text.trim();
    final next = current.isEmpty ? note : '$current, $note';
    setState(() {
      _notesController.text = next;
      _notesController.selection =
          TextSelection.fromPosition(TextPosition(offset: next.length));
    });
  }

  Future<void> _submit() async {
    try {
      await widget.appState.createTreatment(
        hiveId: widget.hive.id,
        treatmentType: _treatmentType,
        productName: _productController.text.trim(),
        date: _treatmentDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.appState.errorMessage ?? context.l10n.failedCreateTreatment,
          ),
        ),
      );
    }
  }
}

class _TreatmentSection extends StatelessWidget {
  const _TreatmentSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _TreatmentSummary extends StatelessWidget {
  const _TreatmentSummary({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BrandTheme.panel.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: BrandTheme.warning.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: BrandTheme.muted,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: BrandTheme.warning,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _TreatmentChoiceCard extends StatelessWidget {
  const _TreatmentChoiceCard({
    required this.label,
    required this.detail,
    required this.icon,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String detail;
  final IconData icon;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withValues(alpha: 0.12) : BrandTheme.panelSoft,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.35)
                  : BrandTheme.cyan.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      detail,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TreatmentNoteChip extends StatelessWidget {
  const _TreatmentNoteChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(label),
      onPressed: onTap,
    );
  }
}
