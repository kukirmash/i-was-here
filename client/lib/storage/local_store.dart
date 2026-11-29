import 'local_store_base.dart';
import 'local_store_io.dart'
    if (dart.library.js_interop) 'local_store_web.dart' as platform;

export 'local_store_base.dart';

/// В браузере — `localStorage`, вне браузера — память.
LocalStore createLocalStore() => platform.createLocalStore();
