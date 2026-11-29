import 'dart:convert';

import 'package:flutter/material.dart';

import '../storage/local_store.dart';

/// Тема и язык интерфейса. Хранится в том же [LocalStore], что и сессия,
/// поэтому переживает перезапуск браузерной вкладки.
class AppSettingsController extends ChangeNotifier {
  AppSettingsController({required LocalStore storage}) : _storage = storage;

  static const String _storageKey = 'iwh.settings';

  final LocalStore _storage;

  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('ru');

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  Locale get locale => _locale;

  bool get isEnglish => _locale.languageCode == 'en';

  Future<void> load() async {
    final raw = await _storage.read(_storageKey);
    if (raw == null) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      if (decoded['theme'] == 'light') _themeMode = ThemeMode.light;
      if (decoded['theme'] == 'dark') _themeMode = ThemeMode.dark;
      final language = decoded['language'];
      if (language == 'en') _locale = const Locale('en');
      if (language == 'ru') _locale = const Locale('ru');
      notifyListeners();
    } on FormatException {
      // Битые настройки: остаёмся на значениях по умолчанию.
      return;
    }
  }

  Future<void> setDark(bool dark) async {
    final mode = dark ? ThemeMode.dark : ThemeMode.light;
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _save();
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.languageCode == 'en' ? 'en' : 'ru';
    if (_locale.languageCode == code) return;
    _locale = Locale(code);
    notifyListeners();
    await _save();
  }

  Future<void> _save() {
    return _storage.write(
      _storageKey,
      jsonEncode(<String, String>{
        'theme': isDark ? 'dark' : 'light',
        'language': _locale.languageCode,
      }),
    );
  }
}
