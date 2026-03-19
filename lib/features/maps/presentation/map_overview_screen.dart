import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';

class MapOverviewScreen extends StatefulWidget {
  const MapOverviewScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<MapOverviewScreen> createState() => _MapOverviewScreenState();
}

class _MapOverviewScreenState extends State<MapOverviewScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.loadMapData();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mapOverview)),
      body: RefreshIndicator(
        onRefresh: widget.appState.loadMapData,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF606C38),
                    Color(0xFFBC6C25),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.fieldOverviewTitle,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.mapPointSummary(
                      widget.appState.apiaryMapPoints.length,
                      widget.appState.varroaMapPoints.length,
                    ),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFFFEFAE0),
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.apiaries, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (widget.appState.apiaryMapPoints.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.noApiaryCoordinatesYet),
                ),
              ),
            ...widget.appState.apiaryMapPoints.map(
              (point) => Card(
                child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(point.name),
                  subtitle: Text(
                    '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(l10n.varroaHeatPoints, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (widget.appState.varroaMapPoints.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.noVarroaReportsYet),
                ),
              ),
            ...widget.appState.varroaMapPoints.map(
              (point) => Card(
                child: ListTile(
                  leading: const Icon(Icons.blur_on_outlined),
                  title: Text(l10n.intensityLabel(point.varroaIntensity)),
                  subtitle: Text(
                    '${point.latitude.toStringAsFixed(4)}, ${point.longitude.toStringAsFixed(4)}',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
