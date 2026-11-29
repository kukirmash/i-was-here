# I Was Here — клиент

Flutter-клиент к REST API `iwh` (см. `../docs/REST%20API.md`): регистрация и вход
по JWT, публичная галерея пользователей, переименование, смена пароля и удаление
своего аккаунта. Для каждого пользователя строится процедурный «срез агата» по
`created_at` — по спецификации `../docs/Срез агата.md`.

## Запуск разработкой

Бэкенд:

```sh
make env-up
make migrate-up
make iwh-run          # :8080
```

Клиент:

```sh
cd client
flutter pub get
flutter run -d chrome --dart-define=API_BASE=http://localhost:8080
```

`API_BASE` по умолчанию — `http://localhost:8080`.

## Веб-версия в Docker

Сервис `iwh-web` описан в корневом `docker-compose.yaml` вместе с базой:

```sh
make web-run    # сборка и запуск: http://127.0.0.1:8081
make web-down   # остановка
```

nginx раздаёт собранный web-бандл и проксирует `/users` и `/auth` на API,
который запускается на хосте через `make iwh-run`. Браузер обращается к тому же
origin, поэтому CORS не нужен. Адрес API задаётся переменной `API_UPSTREAM`
(по умолчанию `host.docker.internal:8080`).

## Вход и сессия

- `POST /auth/register` создаёт пользователя и сразу возвращает токен, поэтому
  после регистрации отдельный вход не нужен. `POST /auth/login` выдаёт новый
  токен существующему пользователю.
- Токен живёт 3 суток, отзыва на сервере нет: «выйти» — значит забыть токен на
  клиенте (`SessionController.logout`).
- В браузере сессия сохраняется в `localStorage` под ключом `iwh.session`,
  поэтому перезагрузка страницы не разлогинивает. JWT с истёкшим `exp`
  отбрасывается при старте. Вне браузера хранилище — память процесса.
- Чтения (`GET /users`, `GET /users/{id}`) публичные: галерея открыта и без
  входа, а `PATCH` и `DELETE` требуют токен владельца. Ответ `401 unauthorized`
  на запрос с токеном сбрасывает сессию автоматически.
- Любое изменение профиля требует `curr_password` — даже смена одного логина.
  Неверный текущий пароль приходит как `403 invalid current password` и
  показывается прямо в диалоге, без разлогина.

## Тема и язык

- Светлая и тёмная темы: переключаются кнопкой с ползунками в шапке галереи
  (`showSettingsDialog`), применяются сразу и сохраняются в `localStorage`
  под ключом `iwh.settings`.
- Русский и английский: все подписи собраны в `lib/i18n/app_strings.dart`
  (`RuStrings`, `EnStrings`), включая названия и описания мутаций, фазы Луны,
  сезоны, время суток и тексты ошибок API. Язык переключается там же.
- Палитра интерфейса — `AppPalette` как `ThemeExtension`; экраны берут цвета
  через `context.palette`, поэтому смена темы не требует пересоздания виджетов.

## Устройство

```
lib/
  agate/       prng.dart, genome.dart, geometry.dart, painter.dart, agate_view.dart
  api/         api_client.dart — единственный слой адаптации под бэкенд
  i18n/        app_strings.dart (Ru/En), validators.dart
  models/      user.dart — User и UserAuth (пользователь + токен)
  screens/     users_screen.dart, user_detail_screen.dart, auth_screen.dart,
               info_screen.dart
  session/     session_controller.dart — состояние входа
  settings/    app_settings.dart — тема и язык
  storage/     local_store*.dart — localStorage в браузере, память вне его
  widgets/     user_dialogs.dart, settings_dialog.dart, rarity_frame.dart
```

- Геном строится только из `created_at` (UTC, миллисекунды) и текущего времени;
  на сервере ничего не хранится.
- Статический слой камня рисуется один раз в `RepaintBoundary`, динамика
  (блик, иризация, вспышки) — по движению указателя.
- Мутации рисуются по алгоритмам раздела 5.1 спецификации: глазчатый агат —
  круглая полость, резкие кольца радужки и 45–65 затухающих лучей; кинцуги —
  три прохода золотых жил; двойная жеода — кольца покрывают оба лепестка;
  инклюз — под верхними полупрозрачными слоями.
- Готовые картинки кэшируются на процесс (`AgateArtwork.create`, ключ —
  timestamp + детализация + эпоха «сейчас»), поэтому прокрутка списка и
  возврат на экраны не пересчитывают геометрию.
- Ошибки бэкенда приходят plain text без машиночитаемого кода; `ApiClient`
  переводит их в `ApiErrorKind` (`validation`, `unauthorized`, `forbidden`,
  `notFound`, `conflict`, `server`, `network`), а `AppStrings.apiError`
  локализует текст по виду ошибки и ответу сервера.

