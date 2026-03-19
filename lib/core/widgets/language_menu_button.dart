import 'package:beeact_mobile/app/app_state.dart';
import 'package:beeact_mobile/core/localization/app_localizations.dart';
import 'package:flutter/material.dart';

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({
    super.key,
    required this.appState,
    this.compact = false,
  });

  final AppState appState;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentLocale = appState.localeOverride?.languageCode ?? 'auto';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.language,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        SegmentedButton<String>(
          segments: [
            ButtonSegment<String>(
              value: 'auto',
              label: Text(l10n.auto),
            ),
            ButtonSegment<String>(
              value: 'en',
              label: Text(l10n.english),
            ),
            ButtonSegment<String>(
              value: 'ro',
              label: Text(l10n.romanian),
            ),
          ],
          selected: {currentLocale},
          onSelectionChanged: (selection) {
            final value = selection.first;
            switch (value) {
              case 'en':
                appState.setLocale(const Locale('en'));
              case 'ro':
                appState.setLocale(const Locale('ro'));
              default:
                appState.setLocale(null);
            }
          },
          showSelectedIcon: false,
          style: ButtonStyle(
            visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
          ),
        ),
      ],
    );
  }
}
