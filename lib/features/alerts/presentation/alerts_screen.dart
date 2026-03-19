import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/utils/date_formatters.dart';
import 'package:flutter/material.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.loadAlerts();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.alerts)),
      body: RefreshIndicator(
        onRefresh: widget.appState.loadAlerts,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              l10n.operationalFeed,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (widget.appState.alerts.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.noAlertsYet),
                ),
              ),
            ...widget.appState.alerts.map(
              (alert) {
                final actionLabel = _actionLabel(context, alert.type);
                final actionColor = _actionColor(alert.type, alert.severity);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Chip(label: Text(alert.severity.toUpperCase())),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                alert.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: actionColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            actionLabel,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: actionColor,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(alert.description),
                        const SizedBox(height: 8),
                        Text(
                            '${alert.type} • ${formatDateTime(alert.createdAt)}'),
                        if (alert.latitude != null &&
                            alert.longitude != null) ...[
                          const SizedBox(height: 8),
                          Text(l10n.locationLabel(
                              alert.latitude!, alert.longitude!)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _actionLabel(BuildContext context, String type) {
    final l10n = context.l10n;
    switch (type) {
      case 'treat_now':
        return l10n.treatNow;
      case 'feed_now':
        return l10n.feedNow;
      case 'swarm_risk':
        return l10n.swarmRisk;
      case 'queen_check':
        return l10n.queenCheck;
      case 'varroa_watch':
        return l10n.varroaWatch;
      default:
        return l10n.monitorNormally;
    }
  }

  Color _actionColor(String type, String severity) {
    switch (type) {
      case 'treat_now':
      case 'queen_check':
        return const Color(0xFFFF6B6B);
      case 'feed_now':
      case 'swarm_risk':
      case 'varroa_watch':
        return const Color(0xFFFFC857);
      default:
        return severity.toLowerCase() == 'high'
            ? const Color(0xFFFF6B6B)
            : BrandTheme.cyan;
    }
  }
}
