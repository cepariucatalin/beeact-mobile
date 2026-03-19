import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/widgets/brand_mark.dart';
import 'package:beeact_mobile/core/widgets/hexagon_background.dart';
import 'package:beeact_mobile/features/account/presentation/account_screen.dart';
import 'package:beeact_mobile/features/attention/presentation/needs_attention_screen.dart';
import 'package:beeact_mobile/features/alerts/presentation/alerts_screen.dart';
import 'package:beeact_mobile/features/apiaries/presentation/create_apiary_screen.dart';
import 'package:beeact_mobile/features/dashboard/data/models/apiary_dashboard_summary.dart';
import 'package:beeact_mobile/features/hives/presentation/create_hive_screen.dart';
import 'package:beeact_mobile/features/hives/presentation/hive_list_screen.dart';
import 'package:beeact_mobile/features/maps/presentation/map_overview_screen.dart';
import 'package:beeact_mobile/features/scanner/presentation/scan_hive_screen.dart';
import 'package:beeact_mobile/features/varroa/presentation/create_varroa_report_screen.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<ApiaryDashboardSummary> _summaries = const [];
  bool _isLoadingSummaries = true;
  bool _didSchedulePostLoginPrompt = false;

  @override
  void initState() {
    super.initState();
    _refreshDashboard();
  }

  Future<void> _refreshDashboard() async {
    await widget.appState.loadApiaries();
    final summaries = await widget.appState.buildDashboardSummaries();
    if (!mounted) return;
    setState(() {
      _summaries = summaries;
      _isLoadingSummaries = false;
    });
    _maybeShowPostLoginActions();
  }

  void _maybeShowPostLoginActions() {
    if (_didSchedulePostLoginPrompt ||
        !widget.appState.shouldShowPostLoginActions ||
        !mounted) {
      return;
    }

    _didSchedulePostLoginPrompt = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      widget.appState.consumePostLoginActionsPrompt();
      await showModalBottomSheet<void>(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => _PostLoginActionsSheet(
          appState: widget.appState,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.appState.currentUser!;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CreateApiaryScreen(appState: widget.appState),
                ),
              );
            },
            icon: const Icon(Icons.add_business_outlined),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AccountScreen(appState: widget.appState),
                ),
              );
            },
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AlertsScreen(appState: widget.appState),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          const Align(
            alignment: Alignment.topCenter,
            child: HexagonBackground(height: 240),
          ),
          RefreshIndicator(
            onRefresh: _refreshDashboard,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                _DashboardHeroCard(
                  userName: user.name,
                  apiaryCount: widget.appState.apiaries.length,
                ),
                const SizedBox(height: 20),
                _SectionIntro(
                  eyebrow: l10n.recommendedActions,
                  title: l10n.controlCenter,
                  subtitle: l10n.openPriorityBoard,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        title: l10n.needsAttention,
                        subtitle: l10n.openPriorityBoard,
                        icon: Icons.health_and_safety_outlined,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => NeedsAttentionScreen(
                                  appState: widget.appState),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        title: l10n.scanHiveForInspection,
                        subtitle: l10n.openInspectionFlow,
                        icon: Icons.qr_code_scanner_outlined,
                        onTap: widget.appState.apiaries.isEmpty
                            ? null
                            : () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ScanHiveScreen(
                                        appState: widget.appState),
                                  ),
                                );
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionIntro(
                  eyebrow: l10n.yourApiaries,
                  title: l10n.controlCenter,
                  subtitle:
                      l10n.connectedApiaries(widget.appState.apiaries.length),
                ),
                const SizedBox(height: 12),
                if (_isLoadingSummaries)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (!_isLoadingSummaries && _summaries.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(context.l10n.noApiariesYet),
                    ),
                  ),
                ..._summaries.map(
                  (summary) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _ApiaryOverviewCard(
                      appState: widget.appState,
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
                const SizedBox(height: 8),
                _SectionIntro(
                  eyebrow: l10n.recommendedActions,
                  title: l10n.map,
                  subtitle: l10n.fieldOverview,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionCard(
                        title: l10n.map,
                        subtitle: l10n.fieldOverview,
                        icon: Icons.map_outlined,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  MapOverviewScreen(appState: widget.appState),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionCard(
                        title: l10n.alerts,
                        subtitle: l10n.openFeed,
                        icon: Icons.warning_amber_outlined,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  AlertsScreen(appState: widget.appState),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _QuickActionCard(
                  title: l10n.varroaReport,
                  subtitle: l10n.recordFieldMeasurement,
                  icon: Icons.bug_report_outlined,
                  onTap: widget.appState.apiaries.isEmpty
                      ? null
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CreateVarroaReportScreen(
                                appState: widget.appState,
                                apiaries: widget.appState.apiaries,
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PostLoginActionsSheet extends StatelessWidget {
  const _PostLoginActionsSheet({
    required this.appState,
  });

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasApiaries = appState.apiaries.isNotEmpty;
    final firstApiary = hasApiaries ? appState.apiaries.first : null;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Container(
          decoration: BoxDecoration(
            color: BrandTheme.panel,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: BrandTheme.cyan.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: BrandTheme.cyan.withValues(alpha: 0.16),
                blurRadius: 30,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: BrandTheme.muted.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: BrandTheme.mint.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: BrandTheme.mint.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Text(
                    l10n.controlCenter,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: BrandTheme.mint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.chooseNextAction,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.startSessionFast,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: BrandTheme.muted,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        BrandTheme.cyan.withValues(alpha: 0.18),
                        BrandTheme.mint.withValues(alpha: 0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: BrandTheme.cyan.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: BrandTheme.night.withValues(alpha: 0.44),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: BrandTheme.mint,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasApiaries
                                  ? l10n.connectedApiaries(
                                      appState.apiaries.length)
                                  : l10n.noApiariesYet,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasApiaries
                                  ? l10n.recommendedActions
                                  : l10n.createApiaryFirst,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _PostLoginActionTile(
                  icon: const _ActionGlyph(
                    accent: BrandTheme.cyan,
                    primary: Icons.hive_outlined,
                    badge: Icons.qr_code_2_rounded,
                  ),
                  title: l10n.scanHiveForInspection,
                  subtitle: l10n.openInspectionFlow,
                  onTap: hasApiaries
                      ? () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ScanHiveScreen(appState: appState),
                            ),
                          );
                        }
                      : null,
                ),
                const SizedBox(height: 12),
                _PostLoginActionTile(
                  icon: const _ActionGlyph(
                    accent: BrandTheme.mint,
                    primary: Icons.hive_outlined,
                    badge: Icons.visibility_outlined,
                  ),
                  title: l10n.apiaryOverview,
                  subtitle: l10n.stayOnDashboard,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 12),
                _PostLoginActionTile(
                  icon: const _ActionGlyph(
                    accent: BrandTheme.warning,
                    primary: Icons.hive_outlined,
                    badge: Icons.add_rounded,
                  ),
                  title: l10n.addHive,
                  subtitle: hasApiaries
                      ? l10n.addHiveToApiary
                      : l10n.createApiaryFirst,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => hasApiaries && firstApiary != null
                            ? CreateHiveScreen(
                                appState: appState,
                                apiary: firstApiary,
                              )
                            : CreateApiaryScreen(appState: appState),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PostLoginActionTile extends StatelessWidget {
  const _PostLoginActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BrandTheme.panelSoft,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.5 : 1,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: BrandTheme.muted,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 18,
                  color: BrandTheme.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionGlyph extends StatelessWidget {
  const _ActionGlyph({
    required this.accent,
    required this.primary,
    required this.badge,
  });

  final Color accent;
  final IconData primary;
  final IconData badge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: accent.withValues(alpha: 0.22),
              ),
            ),
            child: Icon(primary, color: accent, size: 26),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: BrandTheme.panel,
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent.withValues(alpha: 0.65),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                badge,
                color: accent,
                size: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApiaryOverviewCard extends StatelessWidget {
  const _ApiaryOverviewCard({
    required this.appState,
    required this.summary,
    required this.onTap,
  });

  final AppState appState;
  final ApiaryDashboardSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weakPercent = (summary.weakShare * 100).round();
    final mediumPercent = (summary.mediumShare * 100).round();
    final strongPercent = (summary.strongShare * 100).round();
    final hasVarroaData = summary.varroaAverage > 0;
    final varroaProgress = (summary.varroaAverage / 100).clamp(0.0, 1.0);
    final (varroaLabel, varroaColor) =
        _varroaPresentation(l10n, summary.varroaAverage);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: BrandTheme.panelSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: BrandTheme.cyan.withValues(alpha: 0.18),
                      ),
                    ),
                    child:
                        const Icon(Icons.hive_outlined, color: BrandTheme.text),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                summary.apiary.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            _HealthScoreBadge(summary: summary),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${summary.apiary.latitude.toStringAsFixed(4)}, ${summary.apiary.longitude.toStringAsFixed(4)}',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: BrandTheme.muted,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _PrimaryMetricCard(
                      label: l10n.apiaryHealthScore,
                      value: '${summary.healthScore}',
                      accent: _healthPresentation(l10n, summary.healthScore).$2,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      children: [
                        _InfoChip(
                          icon: Icons.hive,
                          label: l10n.totalHives,
                          value: '${summary.hiveCount}',
                        ),
                        const SizedBox(height: 10),
                        _InfoChip(
                          icon: Icons.notifications_active_outlined,
                          label: l10n.totalAlerts,
                          value: '${summary.alertCount}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _TrendChip(
                      label: l10n.trend7d,
                      value: l10n.trendDeltaLabel(summary.healthScore7dDelta),
                      delta: summary.healthScore7dDelta,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TrendChip(
                      label: l10n.trend30d,
                      value: l10n.trendDeltaLabel(summary.healthScore30dDelta),
                      delta: summary.healthScore30dDelta,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SectionLabel(label: l10n.hiveStrength),
              const SizedBox(height: 6),
              Text(
                l10n.tapToOpenRelevantHives,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: BrandTheme.muted,
                    ),
              ),
              const SizedBox(height: 14),
              _StrengthBandBar(
                color: BrandTheme.mint,
                label: l10n.strongHives,
                value: l10n.percentLabel(strongPercent),
                fraction: summary.strongShare,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HiveListScreen(
                      appState: appState,
                      apiary: summary.apiary,
                      prefilteredHives: summary.strongHives,
                      titleOverride:
                          '${summary.apiary.name} • ${l10n.strongHives}',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _StrengthBandBar(
                color: const Color(0xFFFFC857),
                label: l10n.mediumHives,
                value: l10n.percentLabel(mediumPercent),
                fraction: summary.mediumShare,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HiveListScreen(
                      appState: appState,
                      apiary: summary.apiary,
                      prefilteredHives: summary.mediumHives,
                      titleOverride:
                          '${summary.apiary.name} • ${l10n.mediumHives}',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _StrengthBandBar(
                color: const Color(0xFFFF6B6B),
                label: l10n.weakHives,
                value: l10n.percentLabel(weakPercent),
                fraction: summary.weakShare,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HiveListScreen(
                      appState: appState,
                      apiary: summary.apiary,
                      prefilteredHives: summary.weakHives,
                      titleOverride:
                          '${summary.apiary.name} • ${l10n.weakHives}',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _SectionLabel(label: l10n.varroaPressure),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: BrandTheme.panelSoft,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                      color: BrandTheme.cyan.withValues(alpha: 0.12)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: varroaProgress,
                        minHeight: 14,
                        backgroundColor: BrandTheme.night,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          hasVarroaData
                              ? const Color(0xFFFFC857)
                              : BrandTheme.cyan.withValues(alpha: 0.35),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      hasVarroaData
                          ? '${summary.varroaAverage.toStringAsFixed(1)}%'
                          : l10n.noVarroaSignalsYet,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: hasVarroaData
                                ? BrandTheme.text
                                : BrandTheme.muted,
                            fontWeight: hasVarroaData
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                    if (hasVarroaData) ...[
                      const SizedBox(height: 10),
                      _SignalPill(
                        label: varroaLabel,
                        color: varroaColor,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: BrandTheme.night.withValues(alpha: 0.42),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.openApiary,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: BrandTheme.text,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const Icon(Icons.arrow_outward_rounded,
                        color: BrandTheme.cyan),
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

class _DashboardHeroCard extends StatelessWidget {
  const _DashboardHeroCard({
    required this.userName,
    required this.apiaryCount,
  });

  final String userName;
  final int apiaryCount;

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
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: BrandTheme.cyan.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: BrandTheme.cyan.withValues(alpha: 0.18),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(compact: true),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BeeACT',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: BrandTheme.text,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.helloUser(userName),
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.05,
                              ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: BrandTheme.night.withValues(alpha: 0.52),
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: BrandTheme.mint.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: BrandTheme.mint,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.connectedApiaries(apiaryCount),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: BrandTheme.text,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Text(
                  l10n.apiaryHealthScore,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: BrandTheme.muted,
                        letterSpacing: 0.3,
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

class _SectionIntro extends StatelessWidget {
  const _SectionIntro({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: BrandTheme.cyan,
                letterSpacing: 1.0,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: BrandTheme.muted,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _PrimaryMetricCard extends StatelessWidget {
  const _PrimaryMetricCard({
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BrandTheme.panelSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: BrandTheme.muted,
                  letterSpacing: 0.4,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
          ),
        ],
      ),
    );
  }
}

class _StrengthBandBar extends StatelessWidget {
  const _StrengthBandBar({
    required this.color,
    required this.label,
    required this.value,
    required this.fraction,
    required this.onTap,
  });

  final Color color;
  final String label;
  final String value;
  final double fraction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: BrandTheme.panelSoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 12,
                backgroundColor: BrandTheme.night,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: BrandTheme.panelSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BrandTheme.cyan.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: BrandTheme.cyan),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: BrandTheme.text,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _SignalPill extends StatelessWidget {
  const _SignalPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _TrendChip extends StatelessWidget {
  const _TrendChip({
    required this.label,
    required this.value,
    required this.delta,
  });

  final String label;
  final String value;
  final int delta;

  @override
  Widget build(BuildContext context) {
    final color = delta >= 0 ? BrandTheme.mint : const Color(0xFFFF6B6B);
    final icon = delta >= 0 ? Icons.north_east : Icons.south_east;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: BrandTheme.panelSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: BrandTheme.muted,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _HealthScoreBadge extends StatelessWidget {
  const _HealthScoreBadge({required this.summary});

  final ApiaryDashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = _healthPresentation(l10n, summary.healthScore);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${summary.healthScore}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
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

(String, Color) _varroaPresentation(AppLocalizations l10n, double value) {
  if (value >= 6) {
    return (l10n.critical, const Color(0xFFFF6B6B));
  }
  if (value >= 3) {
    return (l10n.watchlist, const Color(0xFFFFC857));
  }
  return (l10n.excellent, BrandTheme.mint);
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: BrandTheme.cyan
                      .withValues(alpha: onTap == null ? 0.08 : 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: onTap == null ? BrandTheme.muted : BrandTheme.cyan,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: onTap == null ? BrandTheme.muted : BrandTheme.text,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: onTap == null
                          ? BrandTheme.muted.withValues(alpha: 0.7)
                          : BrandTheme.muted,
                    ),
              ),
              const SizedBox(height: 14),
              Icon(
                Icons.arrow_outward_rounded,
                size: 18,
                color: onTap == null
                    ? BrandTheme.muted.withValues(alpha: 0.5)
                    : BrandTheme.cyan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
