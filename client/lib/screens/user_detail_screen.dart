import 'package:flutter/material.dart';

import '../agate/agate_view.dart';
import '../agate/genome.dart';
import '../api/api_client.dart';
import '../i18n/app_strings.dart';
import '../models/user.dart';
import '../session/session_controller.dart';
import '../theme/app_palette.dart';
import '../widgets/user_dialogs.dart';

/// Карточка камня. Чужой профиль открыт для просмотра, свой — ещё и для
/// правки: сервер принимает `PATCH` и `DELETE` только с токеном владельца.
class UserDetailScreen extends StatefulWidget {
  const UserDetailScreen({
    super.key,
    required this.session,
    required this.user,
  });

  final SessionController session;
  final User user;

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late User _user = widget.user;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Карточка могла быть открыта из устаревшего списка: подтягиваем текущую
  /// версию. Чтение публичное, поэтому доступно и гостю.
  Future<void> _refresh() async {
    try {
      final fresh = await widget.session.api.getUser(widget.user.id);
      if (!mounted) return;
      setState(() => _user = fresh);
    } on ApiException {
      // Список и так показывает последнее известное состояние.
    }
  }

  Future<void> _rename() async {
    final updated =
        await showRenameUserDialog(context, widget.session, _user);
    if (updated != null && mounted) setState(() => _user = updated);
  }

  Future<void> _changePassword() async {
    final updated = await showChangePasswordDialog(context, widget.session);
    if (updated == null || !mounted) return;
    setState(() => _user = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppStrings.of(context).passwordUpdated)),
    );
  }

  Future<void> _delete() async {
    final deleted = await confirmDeleteUser(context, widget.session);
    if (deleted && mounted) Navigator.of(context).pop();
  }

  Future<void> _logout() async {
    await widget.session.logout();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final s = AppStrings.of(context);
        final palette = context.palette;
        final isOwner = widget.session.isOwner(_user.id);
        final genome = AgateGenome.fromTimestamp(_user.createdAtMs);
        final passport = genome.passport();
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            actions: <Widget>[
              if (isOwner) ...<Widget>[
                TextButton(
                  onPressed: _logout,
                  child: Text(s.navSignOut),
                ),
                TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: palette.danger),
                  child: Text(s.navDelete),
                ),
              ],
              const SizedBox(width: 16),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                children: <Widget>[
                  _StoneStage(createdAtMs: _user.createdAtMs),
                  const SizedBox(height: 8),
                  Text(
                    _user.login,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall,
                  ),
                  const SizedBox(height: 32),
                  const Divider(),
                  _Fact(
                    label: s.maturity,
                    value: '${passport.maturityPercent}%',
                  ),
                  _Fact(label: s.moon, value: s.moonLabel(passport.moon)),
                  _Fact(
                    label: s.timeOfDay,
                    value: s.timeOfDayLabel(passport.timeOfDay),
                  ),
                  _Fact(label: s.season, value: s.seasonLabel(passport.season)),
                  _Fact(
                    label: s.rarity,
                    value: s.rarityLabel(passport),
                    accent: true,
                  ),
                  if (!passport.isPlain) ...<Widget>[
                    _Fact(
                      label: s.mutations,
                      value: passport.mutations
                          .map((m) => s.mutationTitle(m.id))
                          .join(' · '),
                    ),
                  ],
                  const Divider(),
                  const SizedBox(height: 32),
                  if (isOwner)
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _rename,
                            child: Text(s.rename),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _changePassword,
                            child: Text(s.changePassword),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.accent = false});

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 150,
            child: Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: accent ? palette.accent : palette.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Камень на едва заметном свечении: единственный визуальный акцент экрана.
class _StoneStage extends StatelessWidget {
  const _StoneStage({required this.createdAtMs});

  final int createdAtMs;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 340,
            height: 340,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: <Color>[Color(0x1AFFFFFF), Color(0x00000000)],
              ),
            ),
          ),
          AgateView(
            createdAtMs: createdAtMs,
            size: 336,
            interactive: true,
          ),
        ],
      ),
    );
  }
}
