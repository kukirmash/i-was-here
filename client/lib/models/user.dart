/// Пользователь из REST API.
///
/// `created_at` приходит строкой RFC 3339 с offset сервера; для генератора
/// агата важно только UTC-значение в миллисекундах.
class User {
  const User({
    required this.id,
    required this.version,
    required this.login,
    required this.createdAt,
  });

  final int id;
  final int version;
  final String login;
  final DateTime createdAt;

  int get createdAtMs => createdAt.toUtc().millisecondsSinceEpoch;

  factory User.fromJson(Map<String, dynamic> json) {
    final createdAt = json['created_at'];
    return User(
      id: (json['id'] as num).toInt(),
      version: (json['version'] as num?)?.toInt() ?? 1,
      login: json['login'] as String? ?? '',
      createdAt: DateTime.parse(createdAt as String),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'version': version,
        'login': login,
        'created_at': createdAt.toIso8601String(),
      };
}

/// Ответ `POST /auth/register` и `POST /auth/login`: пользователь и его JWT.
class UserAuth {
  const UserAuth({required this.user, required this.authToken});

  final User user;

  /// JWT для заголовка `Authorization: Bearer <auth_token>`.
  final String authToken;

  factory UserAuth.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    return UserAuth(
      user: User.fromJson(
        user is Map<String, dynamic> ? user : const <String, dynamic>{},
      ),
      authToken: json['auth_token'] as String? ?? '',
    );
  }

  /// Сохраняется между запусками: токен живёт 3 суток, отзыва нет.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'user': user.toJson(),
        'auth_token': authToken,
      };
}

/// Страница списка с keyset-курсором.
class UserPage {
  const UserPage({required this.users, required this.nextCursor});

  final List<User> users;

  /// id последнего элемента страницы, если есть следующая; иначе null.
  /// Бэкенд отдаёт именно id, а не номер страницы.
  final int? nextCursor;

  bool get hasMore => nextCursor != null;
}
