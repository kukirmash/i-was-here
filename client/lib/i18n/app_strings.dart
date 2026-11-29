import 'package:flutter/widgets.dart';

import '../agate/genome.dart';
import '../api/api_client.dart';

/// Все тексты интерфейса. Язык выбирается в настройках и живёт в
/// [StringsScope], поэтому смена языка перестраивает экраны целиком.
abstract class AppStrings {
  const AppStrings();

  /// Строки текущего языка. Вне [StringsScope] — русский.
  static AppStrings of(BuildContext context) => StringsScope.of(context);

  // --- Навигация и общее ------------------------------------------------

  String get navInfo;
  String get navMyStone;
  String get navSignIn;
  String get navSignOut;
  String get navDelete;
  String get navSettings;

  String get showMore;
  String get retry;
  String get refresh;
  String get loadFailedTitle;

  String get emptyTitle;
  String get emptyMessage;
  String get createStone;
  String get myStone;

  String get galleryTitle;
  String get galleryDescription;

  String get ownerBadge;
  String signedInAs(String login);
  String get signedIn;

  // --- Вход и регистрация -----------------------------------------------

  String get authRegisterTitle;
  String get authLoginTitle;
  String get authNewStone;
  String get authWelcomeBack;
  String get authRegisterSubtitle;
  String get loginLabel;
  String get passwordLabel;
  String get repeatPasswordLabel;
  String get repeatPasswordRequired;
  String get passwordsMismatch;
  String get createStoneAction;
  String get signInAction;
  String get haveAccount;
  String get noAccount;

  // --- Карточка камня ---------------------------------------------------

  String get maturity;
  String get moon;
  String get timeOfDay;
  String get season;
  String get rarity;
  String get mutations;
  String get rename;
  String get changePassword;
  String get passwordUpdated;

  // --- Диалоги ----------------------------------------------------------

  String get deleteStoneTitle;
  String deleteStoneBody(String login);
  String get cancel;
  String get newLogin;
  String get currentPassword;
  String get save;
  String get changePasswordTitle;
  String get newPassword;
  String get repeatNewPassword;
  String get changePasswordAction;

  // --- Справка ----------------------------------------------------------

  String get reference;
  String get howStoneWorks;
  String get infoIntro;
  String get sectionBase;
  String get sectionMutations;
  String get sectionRarity;
  String get baseTimeOfDayRow;
  String get baseSeasonRow;
  String get baseAgeRow;
  String get baseMoonRow;
  String get mutationsChanceNote;
  String get rarityNote;
  String get levelsNote;
  String get ageLabel;
  String levelLabel(int level);

  // --- Настройки --------------------------------------------------------

  String get settingsTitle;
  String get themeLabel;
  String get themeLight;
  String get themeDark;
  String get languageLabel;
  String get languageRussian;
  String get languageEnglish;
  String get close;

  // --- Ошибки и валидация -----------------------------------------------

  String get errorTimeout;
  String get errorNetwork;
  String get errorInvalidBody;
  String get errorValidation;
  String get errorPasswordTooLong;
  String get errorQuery;
  String get errorUserId;
  String get errorNonPositiveId;
  String get errorBadCredentials;
  String get errorSession;
  String get errorWrongCurrentPassword;
  String get errorForeignProfile;
  String get errorNotFound;
  String get errorConflict;
  String get errorMethod;
  String get errorUnexpected;
  String get errorNeedAuth;
  String serverError(int status);

  String get validateLoginEmpty;
  String get validateLoginMin;
  String get validateLoginMax;
  String get validatePasswordEmpty;
  String get validatePasswordMin;
  String get validatePasswordMax;
  String get validatePasswordBytes;

  // --- Подписи данных ---------------------------------------------------

  String get plainRarityLabel;
  String get oneInPrefix;

  /// Разделитель разрядов в «1 из 2 000» / «1 in 2,000».
  String get digitGroupSeparator;

  /// Разделитель дробной части в процентах.
  String get decimalSeparator;

  String timeOfDayLabel(DayBand band);
  String seasonLabel(SeasonBand band);
  String moonLabel(MoonBand band);
  String mutationTitle(String id);
  String mutationDescription(String id);

  String rarityLabel(AgatePassport passport) {
    if (passport.mutations.isEmpty) return plainRarityLabel;
    return oneIn((1 / passport.rarity).round());
  }

  String oneIn(int value) => '$oneInPrefix${groupDigits(value)}';

  String groupDigits(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(digitGroupSeparator);
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  String percent(double chance) {
    final value = chance * 100;
    final text = value >= 1
        ? value.round().toString()
        : value.toStringAsFixed(1).replaceAll('.', decimalSeparator);
    return '$text%';
  }

  /// Человеческий текст ошибки API: коды бэкенда переводим один раз здесь.
  String apiError(ApiException error) {
    switch (error.kind) {
      case ApiErrorKind.network:
        return error.detail == null ? errorTimeout : errorNetwork;
      case ApiErrorKind.unauthorized:
        if (error.detail == 'invalid login or password') {
          return errorBadCredentials;
        }
        if (error.detail == 'need auth') return errorNeedAuth;
        return errorSession;
      case ApiErrorKind.forbidden:
        return error.detail == 'invalid current password'
            ? errorWrongCurrentPassword
            : errorForeignProfile;
      case ApiErrorKind.notFound:
        return errorNotFound;
      case ApiErrorKind.conflict:
        return errorConflict;
      case ApiErrorKind.validation:
        switch (error.detail) {
          case 'invalid request body':
            return errorInvalidBody;
          case 'password too long':
            return errorPasswordTooLong;
          case 'invalid query params':
            return errorQuery;
          case 'invalid user id':
            return errorUserId;
          case 'negative or zero user id':
            return errorNonPositiveId;
          default:
            return errorValidation;
        }
      case ApiErrorKind.server:
        return error.statusCode == 405
            ? errorMethod
            : serverError(error.statusCode ?? 500);
    }
  }
}

/// Строки по умолчанию: используются, если область ещё не установлена.
class RuStrings extends AppStrings {
  const RuStrings();

  @override
  String get navInfo => 'ИНФОРМАЦИЯ';
  @override
  String get navMyStone => 'МОЙ КАМЕНЬ';
  @override
  String get navSignIn => 'ВОЙТИ';
  @override
  String get navSignOut => 'ВЫЙТИ';
  @override
  String get navDelete => 'УДАЛИТЬ';
  @override
  String get navSettings => 'Настройки';

  @override
  String get showMore => 'ПОКАЗАТЬ ЕЩЁ';
  @override
  String get retry => 'Повторить';
  @override
  String get refresh => 'Обновить';
  @override
  String get loadFailedTitle => 'Не удалось загрузить';

  @override
  String get emptyTitle => 'Пока пусто';
  @override
  String get emptyMessage =>
      'Первый камень появится, когда кто-то зарегистрируется.';
  @override
  String get createStone => 'Создать камень';
  @override
  String get myStone => 'Мой камень';

  @override
  String get galleryTitle => 'Срез Агата';
  @override
  String get galleryDescription =>
      'Агат — слоистый халцедон: концентрические полосы, тонкие переливы и '
      'кристаллическая сердцевина. Каждый срез здесь рождается из момента '
      'регистрации и не повторяется.';

  @override
  String get ownerBadge => 'ВЫ';
  @override
  String signedInAs(String login) => 'Вы вошли как $login';
  @override
  String get signedIn => 'Вы вошли';

  @override
  String get authRegisterTitle => 'РЕГИСТРАЦИЯ';
  @override
  String get authLoginTitle => 'ВХОД';
  @override
  String get authNewStone => 'Новый камень';
  @override
  String get authWelcomeBack => 'С возвращением';
  @override
  String get authRegisterSubtitle =>
      'Срез агата строится по моменту регистрации, поэтому он появится сразу '
      'после создания аккаунта.';
  @override
  String get loginLabel => 'Логин';
  @override
  String get passwordLabel => 'Пароль';
  @override
  String get repeatPasswordLabel => 'Пароль ещё раз';
  @override
  String get repeatPasswordRequired => 'Повторите пароль';
  @override
  String get passwordsMismatch => 'Пароли не совпадают';
  @override
  String get createStoneAction => 'СОЗДАТЬ КАМЕНЬ';
  @override
  String get signInAction => 'ВОЙТИ';
  @override
  String get haveAccount => 'Уже есть аккаунт? Войти';
  @override
  String get noAccount => 'Нет аккаунта? Зарегистрироваться';

  @override
  String get maturity => 'Зрелость';
  @override
  String get moon => 'Луна';
  @override
  String get timeOfDay => 'Время суток';
  @override
  String get season => 'Сезон';
  @override
  String get rarity => 'Редкость';
  @override
  String get mutations => 'Мутации';
  @override
  String get rename => 'Переименовать';
  @override
  String get changePassword => 'Сменить пароль';
  @override
  String get passwordUpdated => 'Пароль обновлён';

  @override
  String get deleteStoneTitle => 'Удалить камень?';
  @override
  String deleteStoneBody(String login) =>
      '$login исчезнет безвозвратно: запись удаляется из базы физически, '
      'восстановить её будет нельзя. Вход в аккаунт станет невозможен.';
  @override
  String get cancel => 'ОТМЕНА';
  @override
  String get newLogin => 'Новый логин';
  @override
  String get currentPassword => 'Текущий пароль';
  @override
  String get save => 'СОХРАНИТЬ';
  @override
  String get changePasswordTitle => 'Сменить пароль';
  @override
  String get newPassword => 'Новый пароль';
  @override
  String get repeatNewPassword => 'Новый пароль ещё раз';
  @override
  String get changePasswordAction => 'СМЕНИТЬ ПАРОЛЬ';

  @override
  String get reference => 'СПРАВКА';
  @override
  String get howStoneWorks => 'Как устроен камень';
  @override
  String get infoIntro =>
      'Срез строится только по времени регистрации: один и тот же момент '
      'всегда даёт один и тот же рисунок.';
  @override
  String get sectionBase => '01 — ОСНОВА';
  @override
  String get sectionMutations => '02 — МУТАЦИИ';
  @override
  String get sectionRarity => '03 — РЕДКОСТЬ';
  @override
  String get baseTimeOfDayRow =>
      'цвет: ночь — индиго, утро — персик, день — сапфир, вечер — аметист';
  @override
  String get baseSeasonRow => 'контраст и температура колец';
  @override
  String get baseAgeRow =>
      'плотность: чем старше запись, тем теснее кольца';
  @override
  String get baseMoonRow =>
      'полнолуние включает молочный «Лунный кварц»';
  @override
  String get mutationsChanceNote =>
      'Шанс указан для одной мутации; признаки независимы, поэтому итоговая '
      'редкость перемножается.';
  @override
  String get rarityNote =>
      'Редкость камня — произведение шансов всех его мутаций. Один признак '
      '5% — это «1 из 20», вместе с признаком 3% — уже «1 из 667». Камень без '
      'мутаций встречается чаще всего.';
  @override
  String get levelsNote =>
      'Десять уровней: от серого к зелёному, синему и золоту. С восьмого '
      'уровня камень светится, как LED, на десятом — сильнее всего.';
  @override
  String get ageLabel => 'Возраст';
  @override
  String levelLabel(int level) => 'уровень $level';

  @override
  String get settingsTitle => 'Настройки';
  @override
  String get themeLabel => 'Тема';
  @override
  String get themeLight => 'Светлая';
  @override
  String get themeDark => 'Тёмная';
  @override
  String get languageLabel => 'Язык';
  @override
  String get languageRussian => 'Русский';
  @override
  String get languageEnglish => 'English';
  @override
  String get close => 'ЗАКРЫТЬ';

  @override
  String get errorTimeout => 'Сервер не ответил вовремя. Попробуйте ещё раз.';
  @override
  String get errorNetwork => 'Не удалось связаться с сервером.';
  @override
  String get errorInvalidBody =>
      'Некорректное тело запроса: проверьте JSON и типы полей.';
  @override
  String get errorValidation =>
      'Проверьте поля: логин 3–32 символа, пароль 8–64 символа.';
  @override
  String get errorPasswordTooLong =>
      'Пароль длиннее 72 байт. Для кириллицы это около 36 символов.';
  @override
  String get errorQuery => 'Некорректные параметры пагинации.';
  @override
  String get errorUserId => 'В адресе не число: ожидается /users/{id}.';
  @override
  String get errorNonPositiveId => 'Идентификатор должен быть положительным.';
  @override
  String get errorBadCredentials => 'Неверный логин или пароль.';
  @override
  String get errorSession =>
      'Сессия истекла или токен недействителен. Войдите заново.';
  @override
  String get errorWrongCurrentPassword => 'Текущий пароль указан неверно.';
  @override
  String get errorForeignProfile =>
      'Это чужой камень: изменить можно только свой.';
  @override
  String get errorNotFound =>
      'Пользователь не найден: возможно, его уже удалили.';
  @override
  String get errorConflict => 'Логин уже занят другим пользователем.';
  @override
  String get errorMethod => 'Сервер не поддерживает этот метод.';
  @override
  String get errorUnexpected => 'Сервер вернул неожиданный ответ.';
  @override
  String get errorNeedAuth => 'Нужно войти в аккаунт.';
  @override
  String serverError(int status) =>
      'Сервер ответил ошибкой $status. Попробуйте позже.';

  @override
  String get validateLoginEmpty => 'Введите логин';
  @override
  String get validateLoginMin => 'Минимум 3 символа';
  @override
  String get validateLoginMax => 'Максимум 32 символа';
  @override
  String get validatePasswordEmpty => 'Введите пароль';
  @override
  String get validatePasswordMin => 'Минимум 8 символов';
  @override
  String get validatePasswordMax => 'Максимум 64 символа';
  @override
  String get validatePasswordBytes =>
      'Пароль длиннее 72 байт: кириллица занимает 2 байта на символ';

  @override
  String get plainRarityLabel => 'без мутаций';
  @override
  String get oneInPrefix => '1 из ';
  @override
  String get digitGroupSeparator => '\u2009';
  @override
  String get decimalSeparator => ',';

  @override
  String timeOfDayLabel(DayBand band) {
    switch (band) {
      case DayBand.night:
        return 'Ночь · индиго и бирюза';
      case DayBand.morning:
        return 'Утро · персик и розовый кварц';
      case DayBand.day:
        return 'День · сапфир и нефрит';
      case DayBand.evening:
        return 'Вечер · аметист и янтарь';
      case DayBand.lateNight:
        return 'Поздняя ночь · глубокий кобальт';
    }
  }

  @override
  String seasonLabel(SeasonBand band) {
    switch (band) {
      case SeasonBand.winter:
        return 'Зима · резкие границы колец';
      case SeasonBand.spring:
        return 'Весна · мягкие переливы';
      case SeasonBand.summer:
        return 'Лето · тёплое ядро';
      case SeasonBand.autumn:
        return 'Осень · холодная корка';
    }
  }

  @override
  String moonLabel(MoonBand band) {
    switch (band) {
      case MoonBand.newMoon:
        return 'Новолуние';
      case MoonBand.young:
        return 'Молодая луна';
      case MoonBand.firstQuarter:
        return 'Первая четверть';
      case MoonBand.waxing:
        return 'Растущая луна';
      case MoonBand.full:
        return 'Полнолуние';
      case MoonBand.waning:
        return 'Убывающая луна';
      case MoonBand.lastQuarter:
        return 'Последняя четверть';
      case MoonBand.old:
        return 'Старая луна';
    }
  }

  @override
  String mutationTitle(String id) {
    switch (id) {
      case MutationId.kintsugi:
        return 'Кинцуги';
      case MutationId.doubleGeode:
        return 'Двойная жеода';
      case MutationId.mossDendrites:
        return 'Моховые дендриты';
      case MutationId.iridescence:
        return 'Иризация';
      case MutationId.eyeAgate:
        return 'Глазчатый агат';
      case MutationId.albino:
        return 'Лунный кварц';
      case MutationId.obsidian:
        return 'Обсидиан';
      case MutationId.inclusion:
        return 'Инклюз';
      default:
        return id;
    }
  }

  @override
  String mutationDescription(String id) {
    switch (id) {
      case MutationId.kintsugi:
        return 'Золотые жилы-трещины от края к центру';
      case MutationId.doubleGeode:
        return 'Две сросшиеся кристаллические полости';
      case MutationId.mossDendrites:
        return 'Ветвистые фрактальные включения в средних слоях';
      case MutationId.iridescence:
        return 'Радужный перелив, реагирующий на свет';
      case MutationId.eyeAgate:
        return 'Круглое «око» с радиальными лучами';
      case MutationId.albino:
        return 'Полное обесцвечивание, молочная палитра';
      case MutationId.obsidian:
        return 'Почти чёрная порода с раскалённой жилой';
      case MutationId.inclusion:
        return 'Застывший артефакт внутри полупрозрачного слоя';
      default:
        return id;
    }
  }
}

/// Английские тексты. Держим те же ключи, что и в [RuStrings].
class EnStrings extends AppStrings {
  const EnStrings();

  @override
  String get navInfo => 'INFORMATION';
  @override
  String get navMyStone => 'MY STONE';
  @override
  String get navSignIn => 'SIGN IN';
  @override
  String get navSignOut => 'SIGN OUT';
  @override
  String get navDelete => 'DELETE';
  @override
  String get navSettings => 'Settings';

  @override
  String get showMore => 'SHOW MORE';
  @override
  String get retry => 'Retry';
  @override
  String get refresh => 'Refresh';
  @override
  String get loadFailedTitle => 'Could not load';

  @override
  String get emptyTitle => 'Empty for now';
  @override
  String get emptyMessage => 'The first stone appears when someone signs up.';
  @override
  String get createStone => 'Create stone';
  @override
  String get myStone => 'My stone';

  @override
  String get galleryTitle => 'Agate Section';
  @override
  String get galleryDescription =>
      'Agate is a banded chalcedony: concentric stripes, subtle shimmer and a '
      'crystal core. Every section here is born from the moment of '
      'registration and never repeats.';

  @override
  String get ownerBadge => 'YOU';
  @override
  String signedInAs(String login) => 'Signed in as $login';
  @override
  String get signedIn => 'Signed in';

  @override
  String get authRegisterTitle => 'SIGN UP';
  @override
  String get authLoginTitle => 'SIGN IN';
  @override
  String get authNewStone => 'New stone';
  @override
  String get authWelcomeBack => 'Welcome back';
  @override
  String get authRegisterSubtitle =>
      'The agate section is built from the moment of registration, so it '
      'appears as soon as the account is created.';
  @override
  String get loginLabel => 'Login';
  @override
  String get passwordLabel => 'Password';
  @override
  String get repeatPasswordLabel => 'Repeat password';
  @override
  String get repeatPasswordRequired => 'Repeat the password';
  @override
  String get passwordsMismatch => 'Passwords do not match';
  @override
  String get createStoneAction => 'CREATE STONE';
  @override
  String get signInAction => 'SIGN IN';
  @override
  String get haveAccount => 'Already have an account? Sign in';
  @override
  String get noAccount => 'No account? Sign up';

  @override
  String get maturity => 'Maturity';
  @override
  String get moon => 'Moon';
  @override
  String get timeOfDay => 'Time of day';
  @override
  String get season => 'Season';
  @override
  String get rarity => 'Rarity';
  @override
  String get mutations => 'Mutations';
  @override
  String get rename => 'Rename';
  @override
  String get changePassword => 'Change password';
  @override
  String get passwordUpdated => 'Password updated';

  @override
  String get deleteStoneTitle => 'Delete this stone?';
  @override
  String deleteStoneBody(String login) =>
      '$login will disappear for good: the record is physically deleted from '
      'the database and cannot be restored. Signing in will become impossible.';
  @override
  String get cancel => 'CANCEL';
  @override
  String get newLogin => 'New login';
  @override
  String get currentPassword => 'Current password';
  @override
  String get save => 'SAVE';
  @override
  String get changePasswordTitle => 'Change password';
  @override
  String get newPassword => 'New password';
  @override
  String get repeatNewPassword => 'Repeat new password';
  @override
  String get changePasswordAction => 'CHANGE PASSWORD';

  @override
  String get reference => 'REFERENCE';
  @override
  String get howStoneWorks => 'How the stone works';
  @override
  String get infoIntro =>
      'The section is built from the registration time alone: the same moment '
      'always gives the same pattern.';
  @override
  String get sectionBase => '01 — BASE';
  @override
  String get sectionMutations => '02 — MUTATIONS';
  @override
  String get sectionRarity => '03 — RARITY';
  @override
  String get baseTimeOfDayRow =>
      'colour: night — indigo, morning — peach, day — sapphire, evening — '
      'amethyst';
  @override
  String get baseSeasonRow => 'contrast and temperature of the rings';
  @override
  String get baseAgeRow =>
      'density: the older the record, the tighter the rings';
  @override
  String get baseMoonRow => 'a full moon unlocks the milky "Moon quartz"';
  @override
  String get mutationsChanceNote =>
      'The chance is per mutation; traits are independent, so the final '
      'rarity multiplies.';
  @override
  String get rarityNote =>
      'A stone\'s rarity is the product of the chances of its mutations. One '
      '5% trait is "1 in 20"; together with a 3% trait it is already '
      '"1 in 667". A stone without mutations is the most common.';
  @override
  String get levelsNote =>
      'Ten levels: from grey to green, blue and gold. From level eight the '
      'stone glows like an LED, at level ten the brightest.';
  @override
  String get ageLabel => 'Age';
  @override
  String levelLabel(int level) => 'level $level';

  @override
  String get settingsTitle => 'Settings';
  @override
  String get themeLabel => 'Theme';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get languageLabel => 'Language';
  @override
  String get languageRussian => 'Русский';
  @override
  String get languageEnglish => 'English';
  @override
  String get close => 'CLOSE';

  @override
  String get errorTimeout => 'The server did not respond in time. Try again.';
  @override
  String get errorNetwork => 'Could not reach the server.';
  @override
  String get errorInvalidBody =>
      'Invalid request body: check the JSON and field types.';
  @override
  String get errorValidation =>
      'Check the fields: login 3–32 characters, password 8–64 characters.';
  @override
  String get errorPasswordTooLong =>
      'The password is longer than 72 bytes. For Cyrillic that is about 36 '
      'characters.';
  @override
  String get errorQuery => 'Invalid pagination parameters.';
  @override
  String get errorUserId => 'The address is not a number: expected /users/{id}.';
  @override
  String get errorNonPositiveId => 'The identifier must be positive.';
  @override
  String get errorBadCredentials => 'Wrong login or password.';
  @override
  String get errorSession =>
      'The session has expired or the token is invalid. Sign in again.';
  @override
  String get errorWrongCurrentPassword => 'The current password is incorrect.';
  @override
  String get errorForeignProfile =>
      'This stone belongs to someone else: only your own can be changed.';
  @override
  String get errorNotFound =>
      'User not found: the account may have been deleted.';
  @override
  String get errorConflict => 'This login is already taken.';
  @override
  String get errorMethod => 'The server does not support this method.';
  @override
  String get errorUnexpected => 'The server returned an unexpected response.';
  @override
  String get errorNeedAuth => 'You need to sign in.';
  @override
  String serverError(int status) =>
      'The server returned error $status. Try again later.';

  @override
  String get validateLoginEmpty => 'Enter a login';
  @override
  String get validateLoginMin => 'At least 3 characters';
  @override
  String get validateLoginMax => 'At most 32 characters';
  @override
  String get validatePasswordEmpty => 'Enter a password';
  @override
  String get validatePasswordMin => 'At least 8 characters';
  @override
  String get validatePasswordMax => 'At most 64 characters';
  @override
  String get validatePasswordBytes =>
      'The password is longer than 72 bytes: Cyrillic takes 2 bytes per '
      'character';

  @override
  String get plainRarityLabel => 'no mutations';
  @override
  String get oneInPrefix => '1 in ';
  @override
  String get digitGroupSeparator => ',';
  @override
  String get decimalSeparator => '.';

  @override
  String timeOfDayLabel(DayBand band) {
    switch (band) {
      case DayBand.night:
        return 'Night · indigo and turquoise';
      case DayBand.morning:
        return 'Morning · peach and rose quartz';
      case DayBand.day:
        return 'Day · sapphire and nephrite';
      case DayBand.evening:
        return 'Evening · amethyst and amber';
      case DayBand.lateNight:
        return 'Late night · deep cobalt';
    }
  }

  @override
  String seasonLabel(SeasonBand band) {
    switch (band) {
      case SeasonBand.winter:
        return 'Winter · sharp ring edges';
      case SeasonBand.spring:
        return 'Spring · soft shimmer';
      case SeasonBand.summer:
        return 'Summer · warm core';
      case SeasonBand.autumn:
        return 'Autumn · cold crust';
    }
  }

  @override
  String moonLabel(MoonBand band) {
    switch (band) {
      case MoonBand.newMoon:
        return 'New moon';
      case MoonBand.young:
        return 'Young moon';
      case MoonBand.firstQuarter:
        return 'First quarter';
      case MoonBand.waxing:
        return 'Waxing moon';
      case MoonBand.full:
        return 'Full moon';
      case MoonBand.waning:
        return 'Waning moon';
      case MoonBand.lastQuarter:
        return 'Last quarter';
      case MoonBand.old:
        return 'Old moon';
    }
  }

  @override
  String mutationTitle(String id) {
    switch (id) {
      case MutationId.kintsugi:
        return 'Kintsugi';
      case MutationId.doubleGeode:
        return 'Twin geode';
      case MutationId.mossDendrites:
        return 'Moss dendrites';
      case MutationId.iridescence:
        return 'Iridescence';
      case MutationId.eyeAgate:
        return 'Eye agate';
      case MutationId.albino:
        return 'Moon quartz';
      case MutationId.obsidian:
        return 'Obsidian';
      case MutationId.inclusion:
        return 'Inclusion';
      default:
        return id;
    }
  }

  @override
  String mutationDescription(String id) {
    switch (id) {
      case MutationId.kintsugi:
        return 'Golden veins of cracks from the edge to the centre';
      case MutationId.doubleGeode:
        return 'Two fused crystal cavities';
      case MutationId.mossDendrites:
        return 'Branching fractal inclusions in the middle layers';
      case MutationId.iridescence:
        return 'A rainbow sheen that reacts to light';
      case MutationId.eyeAgate:
        return 'A round eye with radial rays';
      case MutationId.albino:
        return 'Fully bleached, milky palette';
      case MutationId.obsidian:
        return 'An almost black stone with a glowing vein';
      case MutationId.inclusion:
        return 'A frozen artefact inside a translucent layer';
      default:
        return id;
    }
  }
}

/// Доступ к строкам из любого виджета под [MaterialApp].
class StringsScope extends InheritedWidget {
  const StringsScope({super.key, required this.strings, required super.child});

  final AppStrings strings;

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StringsScope>();
    return scope?.strings ?? const RuStrings();
  }

  @override
  bool updateShouldNotify(StringsScope oldWidget) =>
      oldWidget.strings.runtimeType != strings.runtimeType;
}
