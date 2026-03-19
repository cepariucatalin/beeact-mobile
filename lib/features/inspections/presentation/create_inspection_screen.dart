import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/core/widgets/hexagon_background.dart';
import 'package:beeact_mobile/features/assistant/data/models/inspection_draft.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class CreateInspectionScreen extends StatefulWidget {
  const CreateInspectionScreen({
    super.key,
    required this.appState,
    required this.hive,
  });

  final AppState appState;
  final Hive hive;

  @override
  State<CreateInspectionScreen> createState() => _CreateInspectionScreenState();
}

class _CreateInspectionScreenState extends State<CreateInspectionScreen> {
  final _notesController = TextEditingController();
  final _naturalNotesController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();

  InspectionDraft? _draft;
  final DateTime _inspectionDate = DateTime.now();
  bool _queenSeen = true;
  int _broodFrames = 4;
  int _honeyFrames = 3;
  int _pollenFrames = 2;
  String _temperament = 'calm';
  bool _speechAvailable = false;
  bool _isListening = false;
  List<stt.LocaleName> _speechLocales = const [];
  String? _speechLocaleId;

  @override
  void dispose() {
    _notesController.dispose();
    _naturalNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addInspection)),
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
                      l10n.rapidInspectionMode,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: BrandTheme.mint,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.inspectInSeconds,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _TopMetric(
                            label: l10n.inspectionDateLabel,
                            value: formatDate(_inspectionDate),
                            accent: BrandTheme.cyan,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TopMetric(
                            label: l10n.quickStatus,
                            value: _statusSnapshotLabel(l10n),
                            accent: _statusColor(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _SectionCard(
                title: l10n.queenStatus,
                subtitle: l10n.tapBestMatch,
                child: Row(
                  children: [
                    Expanded(
                      child: _SelectionCard(
                        label: l10n.queenSeen,
                        icon: Icons.check_circle_outline,
                        selected: _queenSeen,
                        accent: BrandTheme.mint,
                        onTap: () => setState(() => _queenSeen = true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SelectionCard(
                        label: l10n.queenNotSeen,
                        icon: Icons.error_outline,
                        selected: !_queenSeen,
                        accent: const Color(0xFFFF6B6B),
                        onTap: () => setState(() => _queenSeen = false),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: l10n.colonyStrength,
                subtitle: l10n.tapNumbersFast,
                child: Column(
                  children: [
                    _FrameSelector(
                      label: l10n.broodFrames,
                      value: _broodFrames,
                      accent: BrandTheme.mint,
                      onChanged: (value) =>
                          setState(() => _broodFrames = value),
                    ),
                    const SizedBox(height: 14),
                    _FrameSelector(
                      label: l10n.honeyFrames,
                      value: _honeyFrames,
                      accent: BrandTheme.warning,
                      onChanged: (value) =>
                          setState(() => _honeyFrames = value),
                    ),
                    const SizedBox(height: 14),
                    _FrameSelector(
                      label: l10n.pollenFrames,
                      value: _pollenFrames,
                      accent: BrandTheme.cyan,
                      onChanged: (value) =>
                          setState(() => _pollenFrames = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: l10n.temperament,
                subtitle: l10n.howDidColonyBehave,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _MoodChip(
                      label: l10n.calmTemperament,
                      selected: _temperament == 'calm',
                      accent: BrandTheme.mint,
                      icon: Icons.spa_outlined,
                      onTap: () => setState(() => _temperament = 'calm'),
                    ),
                    _MoodChip(
                      label: l10n.activeTemperament,
                      selected: _temperament == 'active',
                      accent: BrandTheme.cyan,
                      icon: Icons.bolt_outlined,
                      onTap: () => setState(() => _temperament = 'active'),
                    ),
                    _MoodChip(
                      label: l10n.agitatedTemperament,
                      selected: _temperament == 'agitated',
                      accent: const Color(0xFFFF6B6B),
                      icon: Icons.priority_high_outlined,
                      onTap: () => setState(() => _temperament = 'agitated'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: l10n.quickFieldFlags,
                subtitle: l10n.tapToBuildNotes,
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _QuickFlagChip(
                      label: l10n.lowStoresFlag,
                      onTap: () => _appendQuickNote(l10n.lowStoresFlag),
                    ),
                    _QuickFlagChip(
                      label: l10n.goodBroodPatternFlag,
                      onTap: () => _appendQuickNote(l10n.goodBroodPatternFlag),
                    ),
                    _QuickFlagChip(
                      label: l10n.queenCellsFlag,
                      onTap: () => _appendQuickNote(l10n.queenCellsFlag),
                    ),
                    _QuickFlagChip(
                      label: l10n.needsFeedingFlag,
                      onTap: () => _appendQuickNote(l10n.needsFeedingFlag),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: l10n.fieldNotes,
                subtitle: l10n.optionalShortNotes,
                child: TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.notes,
                  ),
                  minLines: 2,
                  maxLines: 4,
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: l10n.naturalLogging,
                subtitle: l10n.fieldNotesPrompt,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _naturalNotesController,
                      decoration: InputDecoration(labelText: l10n.fieldNotes),
                      minLines: 3,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: widget.appState.isBusy
                                ? null
                                : _toggleVoiceCapture,
                            icon: Icon(
                              _isListening
                                  ? Icons.mic_off_outlined
                                  : Icons.mic_none_outlined,
                            ),
                            label: Text(
                              _isListening
                                  ? l10n.stopVoiceCapture
                                  : l10n.startVoiceCapture,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_speechLocaleId != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.speechRecognitionLocale(_speechLocaleId!),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    if (_isListening) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.listeningNow,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: BrandTheme.mint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed:
                          widget.appState.isBusy ? null : _buildDraftFromNotes,
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(l10n.parseFieldNotes),
                    ),
                    if (_draft != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        l10n.inspectionDraftReady,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: BrandTheme.mint,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(_draft!.summary, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: widget.appState.isBusy ? null : _submit,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(l10n.saveInspection),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusSnapshotLabel(AppLocalizations l10n) {
    final score = (_broodFrames * 2) +
        _honeyFrames +
        _pollenFrames +
        (_queenSeen ? 2 : 0);
    if (!_queenSeen || _temperament == 'agitated' || score <= 6) {
      return l10n.attentionNeeded;
    }
    if (score >= 12) {
      return l10n.thrivingHive;
    }
    return l10n.stableHive;
  }

  Color _statusColor() {
    final score = (_broodFrames * 2) +
        _honeyFrames +
        _pollenFrames +
        (_queenSeen ? 2 : 0);
    if (!_queenSeen || _temperament == 'agitated' || score <= 6) {
      return const Color(0xFFFF6B6B);
    }
    if (score >= 12) {
      return BrandTheme.mint;
    }
    return BrandTheme.warning;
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
      await widget.appState.createInspection(
        hiveId: widget.hive.id,
        date: _inspectionDate,
        queenSeen: _queenSeen,
        broodFrames: _broodFrames,
        honeyFrames: _honeyFrames,
        pollenFrames: _pollenFrames,
        temperament: _temperament,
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
            widget.appState.errorMessage ?? context.l10n.failedCreateInspection,
          ),
        ),
      );
    }
  }

  Future<void> _buildDraftFromNotes() async {
    final notes = _naturalNotesController.text.trim();
    if (notes.isEmpty) return;

    try {
      final draft = await widget.appState.draftInspectionFromNotes(
        hiveId: widget.hive.id,
        notes: notes,
        locale: Localizations.localeOf(context).languageCode,
      );
      if (!mounted) return;
      setState(() {
        _draft = draft;
        _queenSeen = draft.queenSeen;
        _broodFrames = draft.broodFrames;
        _honeyFrames = draft.honeyFrames;
        _pollenFrames = draft.pollenFrames;
        if ((draft.temperament ?? '').isNotEmpty) {
          _temperament = draft.temperament!;
        }
        if ((draft.notes ?? '').isNotEmpty) {
          _notesController.text = draft.notes!;
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.appState.errorMessage ??
                context.l10n.failedParseInspectionNotes,
          ),
        ),
      );
    }
  }

  Future<void> _toggleVoiceCapture() async {
    final appLocale = Localizations.localeOf(context);

    if (_isListening) {
      await _speech.stop();
      if (!mounted) return;
      setState(() {
        _isListening = false;
      });
      return;
    }

    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'done' || status == 'notListening') {
            setState(() {
              _isListening = false;
            });
          }
        },
        onError: (_) {
          if (!mounted) return;
          setState(() {
            _isListening = false;
          });
        },
      );
      if (_speechAvailable) {
        _speechLocales = await _speech.locales();
        final systemLocale = await _speech.systemLocale();
        _speechLocaleId = _resolveSpeechLocaleId(
          appLocale: appLocale,
          locales: _speechLocales,
          systemLocaleId: systemLocale?.localeId,
        );
      }
    }

    if (!_speechAvailable) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.microphoneUnavailable)),
      );
      return;
    }

    final localeId = _speechLocaleId ??
        _resolveSpeechLocaleId(
          appLocale: appLocale,
          locales: _speechLocales,
          systemLocaleId: null,
        );

    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() {
          _naturalNotesController.text = result.recognizedWords;
          _naturalNotesController.selection = TextSelection.fromPosition(
            TextPosition(offset: _naturalNotesController.text.length),
          );
        });
      },
      localeId: localeId,
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
        partialResults: true,
        cancelOnError: true,
        autoPunctuation: true,
      ),
    );

    if (!mounted) return;
    setState(() {
      _isListening = true;
      _speechLocaleId = localeId;
    });
  }

  String _resolveSpeechLocaleId({
    required Locale appLocale,
    required List<stt.LocaleName> locales,
    required String? systemLocaleId,
  }) {
    if (locales.isEmpty) {
      return appLocale.languageCode == 'ro' ? 'ro_RO' : 'en_US';
    }

    final targetLanguage = appLocale.languageCode.toLowerCase();
    stt.LocaleName? exactLocale;
    final appRegion = appLocale.countryCode?.toLowerCase();
    if (appRegion != null && appRegion.isNotEmpty) {
      for (final locale in locales) {
        final normalized = locale.localeId.replaceAll('-', '_').toLowerCase();
        if (normalized == '${targetLanguage}_$appRegion') {
          exactLocale = locale;
          break;
        }
      }
    }
    if (exactLocale != null) {
      return exactLocale.localeId;
    }

    stt.LocaleName? sameLanguage;
    for (final locale in locales) {
      final normalized = locale.localeId.replaceAll('-', '_').toLowerCase();
      if (normalized.startsWith('${targetLanguage}_') ||
          normalized == targetLanguage) {
        sameLanguage = locale;
        break;
      }
    }
    if (sameLanguage != null) {
      return sameLanguage.localeId;
    }

    if (systemLocaleId != null &&
        locales.any((locale) => locale.localeId == systemLocaleId)) {
      return systemLocaleId;
    }

    stt.LocaleName? englishLocale;
    for (final locale in locales) {
      final normalized = locale.localeId.replaceAll('-', '_').toLowerCase();
      if (normalized.startsWith('en_') || normalized == 'en') {
        englishLocale = locale;
        break;
      }
    }
    return englishLocale?.localeId ?? locales.first.localeId;
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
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

class _TopMetric extends StatelessWidget {
  const _TopMetric({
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
        color: BrandTheme.panel.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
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
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _SelectionCard extends StatelessWidget {
  const _SelectionCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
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
          child: Column(
            children: [
              Icon(icon, color: accent),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FrameSelector extends StatelessWidget {
  const _FrameSelector({
    required this.label,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  final String label;
  final int value;
  final Color accent;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$value',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(8, (index) {
            final candidate = index;
            final selected = candidate == value;
            return ChoiceChip(
              label: Text('$candidate'),
              selected: selected,
              onSelected: (_) => onChanged(candidate),
              selectedColor: accent.withValues(alpha: 0.22),
              side: BorderSide(
                color: selected
                    ? accent.withValues(alpha: 0.35)
                    : BrandTheme.cyan.withValues(alpha: 0.14),
              ),
              labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: selected ? BrandTheme.text : BrandTheme.muted,
                    fontWeight: FontWeight.w700,
                  ),
              backgroundColor: BrandTheme.panelSoft,
            );
          }),
        ),
      ],
    );
  }
}

class _MoodChip extends StatelessWidget {
  const _MoodChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18, color: accent),
      label: Text(label),
      onPressed: onTap,
      backgroundColor:
          selected ? accent.withValues(alpha: 0.16) : BrandTheme.panelSoft,
      side: BorderSide(
        color: selected
            ? accent.withValues(alpha: 0.32)
            : BrandTheme.cyan.withValues(alpha: 0.14),
      ),
      labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: BrandTheme.text,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _QuickFlagChip extends StatelessWidget {
  const _QuickFlagChip({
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
