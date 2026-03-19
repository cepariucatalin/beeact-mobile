import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/features/assistant/data/models/assistant_reply.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:flutter/material.dart';

class HiveAssistantScreen extends StatefulWidget {
  const HiveAssistantScreen({
    super.key,
    required this.appState,
    required this.hive,
  });

  final AppState appState;
  final Hive hive;

  @override
  State<HiveAssistantScreen> createState() => _HiveAssistantScreenState();
}

class _HiveAssistantScreenState extends State<HiveAssistantScreen> {
  final TextEditingController _questionController = TextEditingController();
  AssistantReply? _reply;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.askBeeActAi),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [BrandTheme.panelSoft, BrandTheme.night],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: BrandTheme.cyan.withValues(alpha: 0.18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.hive.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.hive.hiveType} • ${widget.hive.status}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: BrandTheme.muted,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.askAboutHive,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: BrandTheme.text,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuestionChip(
                label: l10n.askWhyNeedsAttention,
                onTap: () => _fillSuggestion(l10n.askWhyNeedsAttention),
              ),
              _QuestionChip(
                label: l10n.askNextFieldAction,
                onTap: () => _fillSuggestion(l10n.askNextFieldAction),
              ),
              _QuestionChip(
                label: l10n.askTreatmentQuestion,
                onTap: () => _fillSuggestion(l10n.askTreatmentQuestion),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _questionController,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.assistantQuestion,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: widget.appState.isBusy ? null : _submitQuestion,
            icon: const Icon(Icons.auto_awesome),
            label: Text(l10n.sendToAssistant),
          ),
          if (_reply != null) ...[
            const SizedBox(height: 20),
            _AssistantReplyCard(reply: _reply!),
          ],
        ],
      ),
    );
  }

  void _fillSuggestion(String question) {
    setState(() {
      _questionController.text = question;
      _questionController.selection = TextSelection.fromPosition(
        TextPosition(offset: _questionController.text.length),
      );
    });
  }

  Future<void> _submitQuestion() async {
    final question = _questionController.text.trim();
    if (question.isEmpty) return;

    try {
      final reply = await widget.appState.askHiveAssistant(
        hiveId: widget.hive.id,
        question: question,
        locale: Localizations.localeOf(context).languageCode,
      );
      if (!mounted) return;
      setState(() {
        _reply = reply;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.appState.errorMessage ?? context.l10n.assistantUnavailable),
        ),
      );
    }
  }
}

class _QuestionChip extends StatelessWidget {
  const _QuestionChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      label: Text(label),
      avatar: const Icon(Icons.bolt, size: 16),
    );
  }
}

class _AssistantReplyCard extends StatelessWidget {
  const _AssistantReplyCard({required this.reply});

  final AssistantReply reply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (riskLabel, riskColor) = _riskPresentation(l10n, reply.riskLevel);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.fieldAssistant,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: riskColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${l10n.risk}: $riskLabel',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: riskColor,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ReplySection(title: l10n.summary, body: reply.summary),
            const SizedBox(height: 12),
            _ReplySection(title: l10n.nextAction, body: reply.nextAction),
            const SizedBox(height: 12),
            _ReplySection(title: l10n.rationale, body: reply.rationale),
            const SizedBox(height: 12),
            Text(
              '${l10n.aiSource}: ${reply.source}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: BrandTheme.muted,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  (String, Color) _riskPresentation(AppLocalizations l10n, String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return (l10n.riskLow, BrandTheme.mint);
      case 'high':
        return (l10n.riskHigh, const Color(0xFFFF6B6B));
      default:
        return (l10n.riskMedium, const Color(0xFFFFC857));
    }
  }
}

class _ReplySection extends StatelessWidget {
  const _ReplySection({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: BrandTheme.cyan,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 6),
        Text(body),
      ],
    );
  }
}
