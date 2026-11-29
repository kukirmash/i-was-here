import 'package:flutter/material.dart';

import '../i18n/app_strings.dart';
import '../settings/app_settings.dart';
import '../theme/app_palette.dart';

/// Тема и язык. Изменения применяются сразу и сохраняются в LocalStore.
Future<void> showSettingsDialog(
  BuildContext context,
  AppSettingsController settings,
) {
  return showDialog<void>(
    context: context,
    builder: (context) => _SettingsDialog(settings: settings),
  );
}

class _SettingsDialog extends StatelessWidget {
  const _SettingsDialog({required this.settings});

  final AppSettingsController settings;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final palette = context.palette;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          title: Text(s.settingsTitle),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(s.themeLabel.toUpperCase(),
                    style: theme.textTheme.labelSmall),
                const SizedBox(height: 10),
                SegmentedButton<bool>(
                  segments: <ButtonSegment<bool>>[
                    ButtonSegment<bool>(
                      value: false,
                      label: Text(s.themeLight),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      label: Text(s.themeDark),
                    ),
                  ],
                  selected: <bool>{settings.isDark},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      settings.setDark(selection.first),
                  style: _segmentStyle(palette),
                ),
                const SizedBox(height: 24),
                Text(s.languageLabel.toUpperCase(),
                    style: theme.textTheme.labelSmall),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: <ButtonSegment<String>>[
                    ButtonSegment<String>(
                      value: 'ru',
                      label: Text(s.languageRussian),
                    ),
                    ButtonSegment<String>(
                      value: 'en',
                      label: Text(s.languageEnglish),
                    ),
                  ],
                  selected: <String>{settings.locale.languageCode},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      settings.setLocale(Locale(selection.first)),
                  style: _segmentStyle(palette),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.close),
            ),
          ],
        );
      },
    );
  }

  ButtonStyle _segmentStyle(AppPalette palette) {
    return SegmentedButton.styleFrom(
      foregroundColor: palette.body,
      backgroundColor: palette.surface,
      selectedForegroundColor: palette.onAccent,
      selectedBackgroundColor: palette.accent,
      side: BorderSide(color: palette.line),
      textStyle: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
      ),
    );
  }
}
