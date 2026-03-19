import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:beeact_mobile/core/theme/brand_theme.dart';
import 'package:beeact_mobile/core/widgets/hexagon_background.dart';
import 'package:beeact_mobile/features/apiaries/data/models/apiary.dart';
import 'package:beeact_mobile/features/hives/data/models/hive.dart';
import 'package:beeact_mobile/features/hives/presentation/create_hive_screen.dart';
import 'package:beeact_mobile/features/hives/presentation/hive_details_screen.dart';
import 'package:flutter/material.dart';

class HiveListScreen extends StatefulWidget {
  const HiveListScreen({
    super.key,
    required this.appState,
    required this.apiary,
    this.prefilteredHives,
    this.titleOverride,
  });

  final AppState appState;
  final Apiary apiary;
  final List<Hive>? prefilteredHives;
  final String? titleOverride;

  @override
  State<HiveListScreen> createState() => _HiveListScreenState();
}

class _HiveListScreenState extends State<HiveListScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.prefilteredHives == null) {
      widget.appState.loadHives(apiaryId: widget.apiary.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final displayedHives = widget.prefilteredHives ?? widget.appState.hives;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titleOverride ?? widget.apiary.name),
        actions: [
          if (widget.prefilteredHives == null)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CreateHiveScreen(
                      appState: widget.appState,
                      apiary: widget.apiary,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_home_work_outlined),
            ),
        ],
      ),
      body: Stack(
        children: [
          const Align(
            alignment: Alignment.topCenter,
            child: HexagonBackground(height: 200),
          ),
          RefreshIndicator(
            onRefresh: widget.prefilteredHives == null
                ? () => widget.appState.loadHives(apiaryId: widget.apiary.id)
                : () async {},
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                    border: Border.all(
                      color: BrandTheme.cyan.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (widget.titleOverride ?? l10n.hivesInThisApiary)
                            .toUpperCase(),
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: BrandTheme.cyan,
                                  letterSpacing: 0.9,
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.apiary.name,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${l10n.totalHives}: ${displayedHives.length}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: BrandTheme.muted,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (displayedHives.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        l10n.noHivesYet,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: BrandTheme.muted,
                            ),
                      ),
                    ),
                  ),
                ...displayedHives.map(
                  (hive) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 8),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: BrandTheme.panelSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.home_work_outlined),
                        ),
                        title: Text(
                          hive.name,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        subtitle: Text('${hive.hiveType} • ${hive.status}'),
                        trailing: hive.queenYear == null
                            ? const Icon(Icons.chevron_right)
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${hive.queenYear}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          color: BrandTheme.text,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.queenYearLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: BrandTheme.muted,
                                        ),
                                  ),
                                ],
                              ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => HiveDetailsScreen(
                                hive: hive,
                                appState: widget.appState,
                              ),
                            ),
                          );
                        },
                      ),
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
