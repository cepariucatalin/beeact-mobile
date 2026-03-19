import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:beeact_mobile/core/widgets/hexagon_background.dart';
import 'package:beeact_mobile/features/alerts/data/models/alert_item.dart';
import 'package:beeact_mobile/features/assistant/data/models/operations_copilot_reply.dart';
import 'package:beeact_mobile/features/alerts/presentation/alerts_screen.dart';
import 'package:beeact_mobile/features/dashboard/data/models/apiary_dashboard_summary.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:beeact_mobile/features/hives/presentation/hive_details_screen.dart';
import 'package:beeact_mobile/features/hives/presentation/hive_list_screen.dart';
import 'package:flutter/material.dart';

class NeedsAttentionScreen extends StatefulWidget {
  const NeedsAttentionScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<NeedsAttentionScreen> createState() => _NeedsAttentionScreenState();
}

class _NeedsAttentionScreenState extends State<NeedsAttentionScreen> {
  List<ApiaryDashboardSummary> _summaries = const [];
  OperationsCopilotReply? _copilotReply;
  bool _isLoading = true;
  String _localeCode = 'en';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _localeCode = Localizations.localeOf(context).languageCode;
  }

  Future<void> _refresh() async {
    await widget.appState.loadAlerts();
    final summaries = await widget.appState.buildDashboardSummaries();
    OperationsCopilotReply? copilotReply;
    try {
      copilotReply = await widget.appState.getOperationsCopilot(
        locale: _localeCode,
      );
    } catch (_) {
      copilotReply = null;
    }
    if (!mounted) return;
    setState(() {
      _summaries = summaries;
      _copilotReply = copilotReply;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weakEntries = _summaries
        .expand((summary) => summary.weakHives.map((hive) => (summary, hive)))
        .toList();
    final hotspotSummaries = _summaries
        .where((summary) => summary.varroaAverage >= 6)
        .toList()
      ..sort((a, b) => b.varroaAverage.compareTo(a.varroaAverage));
    final actionCards = _buildActionCards(
      context: context,
      weakEntries: weakEntries,
      hotspotSummaries: hotspotSummaries,
      alerts: widget.appState.alerts,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.needsAttention),
      ),
      body: Stack(
        children: [
          const Align(
            alignment: Alignment.topCenter,
            child: HexagonBackground(height: 220),
          ),
          RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                _PriorityHeader(
                  weakHiveCount: weakEntries.length,
                  alertCount: widget.appState.alerts.length,
                  hotspotCount: hotspotSummaries.length,
                ),
                const SizedBox(height: 20),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  if (_copilotReply != null) ...[
                    _OperationsCopilotCard(reply: _copilotReply!),
                    const SizedBox(height: 20),
                  ],
                  _SectionTitle(
                      title: l10n.todaysPriorities,
                      subtitle: l10n.priorityBoard),
                  const SizedBox(height: 12),
                  if (actionCards.isEmpty)
                    _EmptyStateCard(message: l10n.noPriorityAlerts)
                  else
                    ...actionCards.map(
                      (card) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ActionCard(
                          color: card.color,
                          title: card.title,
                          description: card.description,
                          cta: card.cta,
                          onTap: card.onTap,
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                      title: l10n.weakColonies,
                      subtitle: l10n.weakHivesNeedFollowUp),
                  const SizedBox(height: 12),
                  if (weakEntries.isEmpty)
                    _EmptyStateCard(message: l10n.noWeakHivesNow)
                  else
                    ...weakEntries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _WeakHiveCard(
                          hive: entry.$2,
                          apiaryName: entry.$1.apiary.name,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => HiveDetailsScreen(
                                  hive: entry.$2,
                                  appState: widget.appState,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                      title: l10n.varroaHotspots,
                      subtitle: l10n.elevatedVarroa),
                  const SizedBox(height: 12),
                  if (hotspotSummaries.isEmpty)
                    _EmptyStateCard(message: l10n.noVarroaHotspots)
                  else
                    ...hotspotSummaries.map(
                      (summary) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _VarroaHotspotCard(
                          summary: summary,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => HiveListScreen(
                                  appState: widget.appState,
                                  apiary: summary.apiary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                      title: l10n.alerts, subtitle: l10n.priorityBoard),
                  const SizedBox(height: 12),
                  if (widget.appState.alerts.isEmpty)
                    _EmptyStateCard(message: l10n.noPriorityAlerts)
                  else
                    ...widget.appState.alerts.take(6).map(
                          (alert) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _AlertCard(alert: alert),
                          ),
                        ),
                  if (widget.appState.alerts.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  AlertsScreen(appState: widget.appState),
                            ),
                          );
                        },
                        child: Text(l10n.openAllAlerts),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_ActionItem> _buildActionCards({
    required BuildContext context,
    required List<(ApiaryDashboardSummary, Hive)> weakEntries,
    required List<ApiaryDashboardSummary> hotspotSummaries,
    required List<AlertItem> alerts,
  }) {
    final l10n = context.l10n;
    final actions = <_ActionItem>[];

    if (weakEntries.isNotEmpty) {
      final firstSummary = weakEntries.first.$1;
      actions.add(
        _ActionItem(
          color: const Color(0xFFFF6B6B),
          title: l10n.weakColonies,
          description: l10n.inspectWeakHivesAction(weakEntries.length),
          cta: l10n.openWeakColonies,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HiveListScreen(
                  appState: widget.appState,
                  apiary: firstSummary.apiary,
                  prefilteredHives: firstSummary.weakHives,
                  titleOverride:
                      '${firstSummary.apiary.name} • ${l10n.weakHives}',
                ),
              ),
            );
          },
        ),
      );
    }

    if (hotspotSummaries.isNotEmpty) {
      final hotspot = hotspotSummaries.first;
      actions.add(
        _ActionItem(
          color: const Color(0xFFFFC857),
          title: l10n.elevatedVarroa,
          description: l10n.reviewVarroaAction(hotspot.apiary.name),
          cta: l10n.reviewHotspots,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HiveListScreen(
                  appState: widget.appState,
                  apiary: hotspot.apiary,
                ),
              ),
            );
          },
        ),
      );
    }

    if (alerts.isNotEmpty) {
      actions.add(
        _ActionItem(
          color: BrandTheme.cyan,
          title: l10n.alerts,
          description:
              l10n.clearAlertsAction(alerts.length > 3 ? 3 : alerts.length),
          cta: l10n.triageAlerts,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AlertsScreen(appState: widget.appState),
              ),
            );
          },
        ),
      );
    }

    return actions;
  }
}

class _PriorityHeader extends StatelessWidget {
  const _PriorityHeader({
    required this.weakHiveCount,
    required this.alertCount,
    required this.hotspotCount,
  });

  final int weakHiveCount;
  final int alertCount;
  final int hotspotCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(22),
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
            l10n.recommendedActions.toUpperCase(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: BrandTheme.cyan,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.needsAttention,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.priorityBoard,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: BrandTheme.muted,
                ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  color: const Color(0xFFFF6B6B),
                  label: l10n.weakColonies,
                  value: '$weakHiveCount',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  color: const Color(0xFFFFC857),
                  label: l10n.alerts,
                  value: '$alertCount',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  color: BrandTheme.cyan,
                  label: l10n.elevatedVarroa,
                  value: '$hotspotCount',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OperationsCopilotCard extends StatelessWidget {
  const _OperationsCopilotCard({required this.reply});

  final OperationsCopilotReply reply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.operationalCopilot.toUpperCase(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: BrandTheme.cyan,
                    letterSpacing: 0.9,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.todaysPlan,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              reply.overview,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: BrandTheme.text,
                  ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: BrandTheme.panelSoft,
                borderRadius: BorderRadius.circular(18),
                border:
                    Border.all(color: BrandTheme.cyan.withValues(alpha: 0.14)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.track_changes_outlined, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${l10n.operationsFocus}: ${reply.focusArea}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: BrandTheme.text,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            if (reply.priorities.isNotEmpty) ...[
              const SizedBox(height: 16),
              ...reply.priorities.map(
                (priority) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(
                          color: BrandTheme.mint.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Icon(
                          Icons.priority_high_rounded,
                          size: 14,
                          color: BrandTheme.mint,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          priority,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: BrandTheme.text,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              reply.rationale,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: BrandTheme.muted,
                  ),
            ),
            const SizedBox(height: 10),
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
}

class _ActionItem {
  const _ActionItem({
    required this.color,
    required this.title,
    required this.description,
    required this.cta,
    required this.onTap,
  });

  final Color color;
  final String title;
  final String description;
  final String cta;
  final VoidCallback onTap;
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.color,
    required this.title,
    required this.description,
    required this.cta,
    required this.onTap,
  });

  final Color color;
  final String title;
  final String description;
  final String cta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.bolt_rounded, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: BrandTheme.muted,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      cta,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.arrow_outward_rounded, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: BrandTheme.panelSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: BrandTheme.muted,
                ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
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
        Text(title, style: Theme.of(context).textTheme.titleLarge),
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

class _WeakHiveCard extends StatelessWidget {
  const _WeakHiveCard({
    required this.hive,
    required this.apiaryName,
    required this.onTap,
  });

  final Hive hive;
  final String apiaryName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0x22FF6B6B),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.priority_high, color: Color(0xFFFF6B6B)),
        ),
        title: Text(hive.name),
        subtitle: Text('$apiaryName • ${hive.hiveType} • ${hive.status}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _VarroaHotspotCard extends StatelessWidget {
  const _VarroaHotspotCard({
    required this.summary,
    required this.onTap,
  });

  final ApiaryDashboardSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (healthLabel, healthColor) =
        _healthPresentation(l10n, summary.healthScore);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      summary.apiary.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(
                    l10n.varroaAverageLabel(summary.varroaAverage),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: const Color(0xFFFFC857),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${l10n.apiaryHealthScore}: ${summary.healthScore}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: healthColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      healthLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: healthColor,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _InlineTrendBadge(
                    label: l10n.trend7d,
                    delta: summary.healthScore7dDelta,
                  ),
                  const SizedBox(width: 8),
                  _InlineTrendBadge(
                    label: l10n.trend30d,
                    delta: summary.healthScore30dDelta,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (summary.varroaAverage / 100).clamp(0.0, 1.0),
                  minHeight: 14,
                  backgroundColor: BrandTheme.panelSoft,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Color(0xFFFFC857)),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaPill(text: l10n.weakHiveCountLabel(summary.weakCount)),
                  _MetaPill(text: l10n.alertCountLabel(summary.alertCount)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final AlertItem alert;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(alert.severity.toUpperCase()),
                  backgroundColor: BrandTheme.panelSoft,
                  side:
                      BorderSide(color: BrandTheme.cyan.withValues(alpha: 0.2)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alert.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(alert.description),
            const SizedBox(height: 8),
            Text(
              '${alert.type} • ${formatDateTime(alert.createdAt)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: BrandTheme.muted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({required this.message});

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

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: BrandTheme.panelSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: BrandTheme.text,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

(String, Color) _healthPresentation(AppLocalizations l10n, int score) {
  if (score >= 80) {
    return (l10n.excellent, BrandTheme.mint);
  }
  if (score >= 55) {
    return (l10n.watchlist, const Color(0xFFFFC857));
  }
  return (l10n.critical, const Color(0xFFFF6B6B));
}

class _InlineTrendBadge extends StatelessWidget {
  const _InlineTrendBadge({
    required this.label,
    required this.delta,
  });

  final String label;
  final int delta;

  @override
  Widget build(BuildContext context) {
    final color = delta >= 0 ? BrandTheme.mint : const Color(0xFFFF6B6B);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label ${l10n.trendDeltaLabel(delta)}',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
