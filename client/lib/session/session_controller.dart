import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/user.dart';
import '../storage/local_store.dart';

/// Состояние входа: кто вошёл, какой токен и что с ним можно делать.
///
/// Токен принадлежит [ApiClient] и попадает в каждый запрос; после смены
/// логина или пароля обновляется и сохранённая копия пользователя.
class SessionController extends ChangeNotifier {
  SessionController({required this.api, required LocalStore storage})
      : _storage = storage {
    api.onUnauthorized = _dropExpired;
  }

  static const String _storageKey = 'iwh.session';

  final ApiClient api;
  final LocalStore _storage;

  UserAuth? _auth;
  bool _restoring = true;

  /// `true`, пока читаем сохранённую сессию: экран показывает загрузку.
  bool get isRestoring => _restoring;

  bool get isSignedIn => _auth != null;

  User? get user => _auth?.user;

  /// Свой профиль можно менять, чужой — только смотреть.
  bool isOwner(int id) => _auth?.user.id == id;

  /// Поднимает сохранённую сессию при запуске. Просроченный токен (поле `exp`
  /// JWT) отбрасывается сразу: отзыва токенов на сервере нет.
  Future<void> restore() async {
    final raw = await _storage.read(_storageKey);
    if (raw != null) {
      final auth = _decode(raw);
      if (auth == null || _isExpired(auth.authToken)) {
        await _storage.write(_storageKey, null);
      } else {
        _auth = auth;
        api.token = auth.authToken;
      }
    }
    _restoring = false;
    notifyListeners();
  }

  Future<UserAuth> register({
    required String login,
    required String password,
  }) async {
    final auth = await api.register(login: login, password: password);
    await _adopt(auth);
    return auth;
  }

  Future<UserAuth> login({
    required String login,
    required String password,
  }) async {
    final auth = await api.login(login: login, password: password);
    await _adopt(auth);
    return auth;
  }

  /// Выход — действие клиента: сервер токены не отзывает.
  Future<void> logout() async {
    _auth = null;
    api.token = null;
    await _storage.write(_storageKey, null);
    notifyListeners();
  }

  Future<User> rename(String login, {required String currPassword}) async {
    final current = _requireUser();
    final updated = await api.updateUser(
      current.id,
      currPassword: currPassword,
      login: login,
    );
    await _remember(updated);
    return updated;
  }

  Future<User> changePassword({
    required String currPassword,
    required String newPassword,
  }) async {
    final current = _requireUser();
    final updated = await api.updateUser(
      current.id,
      currPassword: currPassword,
      newPassword: newPassword,
    );
    await _remember(updated);
    return updated;
  }

  /// Удаление необратимо; токен после него формально жив, но записи уже нет.
  Future<void> deleteAccount() async {
    final current = _requireUser();
    await api.deleteUser(current.id);
    await logout();
  }

  User _requireUser() {
    final current = _auth?.user;
    if (current == null) {
      throw const ApiException(
        kind: ApiErrorKind.unauthorized,
        message: 'Need sign in',
        detail: 'need auth',
      );
    }
    return current;
  }

  Future<void> _adopt(UserAuth auth) async {
    _auth = auth;
    api.token = auth.authToken;
    await _storage.write(_storageKey, jsonEncode(auth.toJson()));
    notifyListeners();
  }

  Future<void> _remember(User updated) async {
    final auth = _auth;
    if (auth == null) return;
    final next = UserAuth(user: updated, authToken: auth.authToken);
    _auth = next;
    await _storage.write(_storageKey, jsonEncode(next.toJson()));
    notifyListeners();
  }

  void _dropExpired() {
    if (_auth == null) return;
    _auth = null;
    api.token = null;
    unawaited(_storage.write(_storageKey, null));
    notifyListeners();
  }

  static UserAuth? _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final auth = UserAuth.fromJson(decoded);
      return auth.authToken.isEmpty ? null : auth;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  static bool _isExpired(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return true;
    try {
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      final decoded = jsonDecode(payload);
      if (decoded is! Map<String, dynamic>) return true;
      final exp = decoded['exp'];
      if (exp is! num) return true;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      return nowMs >= exp.toInt() * 1000;
    } on FormatException {
      return true;
    }
  }
}
