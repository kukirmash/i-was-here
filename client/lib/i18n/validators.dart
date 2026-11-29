import 'dart:convert';

import 'app_strings.dart';

/// Клиентская проверка до отправки: экономит запрос и даёт точный текст.
String? validateLogin(String? value, AppStrings strings) {
  final login = (value ?? '').trim();
  if (login.isEmpty) return strings.validateLoginEmpty;
  if (login.length < 3) return strings.validateLoginMin;
  if (login.length > 32) return strings.validateLoginMax;
  return null;
}

String? validatePassword(
  String? value,
  AppStrings strings, {
  bool required = true,
}) {
  final password = value ?? '';
  if (password.isEmpty) {
    return required ? strings.validatePasswordEmpty : null;
  }
  if (password.length < 8) return strings.validatePasswordMin;
  if (password.length > 64) return strings.validatePasswordMax;
  if (utf8.encode(password).length > 72) return strings.validatePasswordBytes;
  return null;
}
