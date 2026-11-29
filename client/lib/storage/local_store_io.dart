import 'local_store_base.dart';

/// Вне браузера платформенное хранилище не тянем: живём в памяти.
LocalStore createLocalStore() => MemoryLocalStore();
