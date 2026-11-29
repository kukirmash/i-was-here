import 'package:flutter/material.dart';

/// Палитра интерфейса. Живёт в [ThemeData.extensions], поэтому смена темы
/// перекрашивает экраны без пересоздания виджетов.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.text,
    required this.muted,
    required this.body,
    required this.danger,
    required this.onDanger,
  });

  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color line;
  final Color accent;
  final Color onAccent;
  final Color text;
  final Color muted;
  final Color body;
  final Color danger;
  final Color onDanger;

  static const AppPalette dark = AppPalette(
    background: Color(0xFF0A0A0B),
    surface: Color(0xFF0F0F11),
    surfaceHigh: Color(0xFF141417),
    line: Color(0xFF232327),
    accent: Color(0xFFC9B08A),
    onAccent: Color(0xFF17130D),
    text: Color(0xFFF4F1EA),
    muted: Color(0xFF8B8B93),
    body: Color(0xFFC7C3BB),
    danger: Color(0xFFD98B8B),
    onDanger: Color(0xFF23100F),
  );

  /// Светлая тема: тёплая бумага и тот же золотистый акцент, только темнее —
  /// на светлом фоне его надо читать как текст.
  static const AppPalette light = AppPalette(
    background: Color(0xFFF5F2EC),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFEDE8DF),
    line: Color(0xFFDCD5C8),
    accent: Color(0xFF8A6A3C),
    onAccent: Color(0xFFFFF9EE),
    text: Color(0xFF1D1A15),
    muted: Color(0xFF7B7468),
    body: Color(0xFF4B453D),
    danger: Color(0xFFB04A45),
    onDanger: Color(0xFFFFF5F4),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceHigh,
    Color? line,
    Color? accent,
    Color? onAccent,
    Color? text,
    Color? muted,
    Color? body,
    Color? danger,
    Color? onDanger,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      line: line ?? this.line,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      body: body ?? this.body,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      body: Color.lerp(body, other.body, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
