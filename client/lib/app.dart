import 'dart:async';

import 'package:flutter/material.dart';

import 'i18n/app_strings.dart';
import 'screens/users_screen.dart';
import 'session/session_controller.dart';
import 'settings/app_settings.dart';
import 'theme/app_palette.dart';

class IWasHereApp extends StatefulWidget {
  const IWasHereApp({
    super.key,
    required this.session,
    required this.settings,
  });

  final SessionController session;
  final AppSettingsController settings;

  @override
  State<IWasHereApp> createState() => _IWasHereAppState();
}

class _IWasHereAppState extends State<IWasHereApp> {
  @override
  void initState() {
    super.initState();
    // Сохранённая сессия поднимается один раз, до первого показа списка.
    unawaited(widget.session.restore());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final dark = widget.settings.isDark;
        final palette = dark ? AppPalette.dark : AppPalette.light;
        final strings =
            widget.settings.isEnglish ? const EnStrings() : const RuStrings();

        return MaterialApp(
          title: 'I Was Here',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(palette, dark),
          builder: (context, child) => StringsScope(
            strings: strings,
            child: child ?? const SizedBox.shrink(),
          ),
          home: _Home(session: widget.session, settings: widget.settings),
        );
      },
    );
  }
}

/// Пока сессия восстанавливается, показываем загрузку: иначе список успеет
/// отрисоваться без кнопок владельца и «мигнёт» после входа.
class _Home extends StatelessWidget {
  const _Home({required this.session, required this.settings});

  final SessionController session;
  final AppSettingsController settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        if (session.isRestoring) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return UsersScreen(session: session, settings: settings);
      },
    );
  }
}

ThemeData _buildTheme(AppPalette p, bool dark) {
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: dark ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: p.accent,
    onPrimary: p.onAccent,
    secondary: p.accent,
    surface: p.surface,
    onSurface: p.text,
    error: p.danger,
    onError: p.onDanger,
  );

  OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.background,
    splashFactory: InkRipple.splashFactory,
    extensions: <ThemeExtension<dynamic>>[p],
    appBarTheme: AppBarTheme(
      backgroundColor: p.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 24,
      titleTextStyle: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 3,
        color: p.muted,
      ),
      iconTheme: IconThemeData(color: p.muted, size: 20),
      actionsIconTheme: IconThemeData(color: p.muted, size: 20),
    ),
    textTheme: TextTheme(
      displayLarge: TextStyle(
        fontSize: 46,
        height: 1.02,
        fontWeight: FontWeight.w300,
        letterSpacing: -1.0,
        color: p.text,
      ),
      displaySmall: TextStyle(
        fontSize: 32,
        height: 1.1,
        fontWeight: FontWeight.w300,
        letterSpacing: -0.4,
        color: p.text,
      ),
      headlineSmall: TextStyle(
        fontSize: 23,
        height: 1.2,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.2,
        color: p.text,
      ),
      titleMedium: TextStyle(
        fontSize: 15.5,
        height: 1.35,
        fontWeight: FontWeight.w500,
        color: p.text,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: p.text,
      ),
      bodyMedium: TextStyle(fontSize: 14.5, height: 1.65, color: p.body),
      bodySmall: TextStyle(fontSize: 12.5, height: 1.6, color: p.muted),
      labelLarge: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        color: p.body,
      ),
      labelSmall: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w500,
        letterSpacing: 2.4,
        color: p.muted,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border(p.line),
      enabledBorder: border(p.line),
      focusedBorder: border(p.accent, 1.2),
      labelStyle: TextStyle(color: p.muted),
      helperStyle: TextStyle(color: p.muted, fontSize: 11.5),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
        textStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        side: BorderSide(color: p.line),
        textStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.6,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.muted,
        textStyle: const TextStyle(fontSize: 12, letterSpacing: 1.2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      side: BorderSide(color: p.line),
      labelStyle: TextStyle(color: p.body, fontSize: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      shape: const StadiumBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.surfaceHigh,
      contentTextStyle: TextStyle(color: p.text, fontSize: 13),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.all(16),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w400,
        color: p.text,
      ),
      contentTextStyle: TextStyle(fontSize: 14, height: 1.6, color: p.body),
    ),
    dividerTheme: DividerThemeData(color: p.line, thickness: 1, space: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
  );
}
