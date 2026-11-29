import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app.dart';
import 'session/session_controller.dart';
import 'settings/app_settings.dart';
import 'storage/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Одно хранилище на всё приложение: сессия и настройки не мешают друг другу.
  final store = createLocalStore();

  final settings = AppSettingsController(storage: store);
  await settings.load();

  // Токен живёт в ApiClient, а SessionController решает, чей это профиль.
  final session = SessionController(
    api: ApiClient(baseUrl: ApiClient.apiBaseFromEnvironment),
    storage: store,
  );

  runApp(IWasHereApp(session: session, settings: settings));
}
