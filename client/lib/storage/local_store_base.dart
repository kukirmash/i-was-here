/// Простое хранилище «ключ — строка» между запусками приложения.
///
/// В браузере это `localStorage`, вне браузера — память процесса. Значения
/// хранятся как есть: сериализацию JSON делают вызывающие.
abstract interface class LocalStore {
  Future<String?> read(String key);

  /// `null` удаляет ключ.
  Future<void> write(String key, String? value);
}

/// Хранилище в памяти: используется вне браузера и в тестах.
class MemoryLocalStore implements LocalStore {
  MemoryLocalStore([Map<String, String>? initial])
      : _values = <String, String>{...?initial};

  final Map<String, String> _values;

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _values.remove(key);
    } else {
      _values[key] = value;
    }
  }
}
