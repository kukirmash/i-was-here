import 'package:web/web.dart' as web;

import 'local_store_base.dart';

LocalStore createLocalStore() => _WebLocalStore();

class _WebLocalStore implements LocalStore {
  @override
  Future<String?> read(String key) async {
    try {
      return web.window.localStorage.getItem(key);
    } catch (_) {
      // Хранилище запрещено (приватный режим) — считаем, что данных нет.
      return null;
    }
  }

  @override
  Future<void> write(String key, String? value) async {
    try {
      final storage = web.window.localStorage;
      if (value == null) {
        storage.removeItem(key);
      } else {
        storage.setItem(key, value);
      }
    } catch (_) {
      // Записать не удалось: значения останутся в памяти до перезапуска.
      return;
    }
  }
}
