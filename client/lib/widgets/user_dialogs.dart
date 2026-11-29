import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../i18n/app_strings.dart';
import '../i18n/validators.dart';
import '../models/user.dart';
import '../session/session_controller.dart';
import '../theme/app_palette.dart';

/// Переименование своего камня: бэкенд требует текущий пароль даже тогда,
/// когда меняется только логин.
Future<User?> showRenameUserDialog(
  BuildContext context,
  SessionController session,
  User user,
) {
  return showDialog<User>(
    context: context,
    builder: (context) => _RenameDialog(session: session, user: user),
  );
}

/// Смена пароля: текущий пароль, новый и повтор. Возвращает обновлённого
/// пользователя либо `null` при отмене.
Future<User?> showChangePasswordDialog(
  BuildContext context,
  SessionController session,
) {
  return showDialog<User>(
    context: context,
    builder: (context) => _ChangePasswordDialog(session: session),
  );
}

/// `true` — аккаунт удалён, сессия уже сброшена.
Future<bool> confirmDeleteUser(
  BuildContext context,
  SessionController session,
) async {
  final user = session.user;
  if (user == null) return false;
  final s = AppStrings.of(context);
  final palette = context.palette;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      title: Text(s.deleteStoneTitle),
      content: SizedBox(
        width: 420,
        child: Text(
          s.deleteStoneBody(user.login),
          style: const TextStyle(fontSize: 14, height: 1.6),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: palette.danger,
            foregroundColor: palette.onDanger,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(s.navDelete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  try {
    await session.deleteAccount();
    return true;
  } on ApiException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.of(context).apiError(error))),
      );
    }
    return false;
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.session, required this.user});

  final SessionController session;
  final User user;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _login =
      TextEditingController(text: widget.user.login);
  final TextEditingController _currPassword = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _login.dispose();
    _currPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final updated = await widget.session.rename(
        _login.text.trim(),
        currPassword: _currPassword.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final palette = context.palette;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      title: Text(s.rename),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                TextFormField(
                  controller: _login,
                  autofocus: true,
                  enabled: !_busy,
                  decoration: InputDecoration(labelText: s.newLogin),
                  validator: (value) => validateLogin(value, s),
                ),
                const SizedBox(height: 14),
                _CurrentPasswordField(
                  controller: _currPassword,
                  enabled: !_busy,
                  onSubmitted: _submit,
                ),
                if (_error != null) _FormError(message: s.apiError(_error!)),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: palette.accent,
            foregroundColor: palette.onAccent,
          ),
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(s.save),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({required this.session});

  final SessionController session;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _currPassword.dispose();
    _newPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final updated = await widget.session.changePassword(
        currPassword: _currPassword.text,
        newPassword: _newPassword.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final palette = context.palette;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      title: Text(s.changePasswordTitle),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _CurrentPasswordField(
                  controller: _currPassword,
                  enabled: !_busy,
                  autofocus: true,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _newPassword,
                  enabled: !_busy,
                  obscureText: true,
                  decoration: InputDecoration(labelText: s.newPassword),
                  validator: (value) => validatePassword(value, s),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirm,
                  enabled: !_busy,
                  obscureText: true,
                  decoration: InputDecoration(labelText: s.repeatNewPassword),
                  validator: (value) {
                    if ((value ?? '').isEmpty) {
                      return s.repeatPasswordRequired;
                    }
                    if (value != _newPassword.text) {
                      return s.passwordsMismatch;
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submit(),
                ),
                if (_error != null) _FormError(message: s.apiError(_error!)),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: palette.accent,
            foregroundColor: palette.onAccent,
          ),
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(s.changePasswordAction),
        ),
      ],
    );
  }
}

/// Текущий пароль нужен и для смены логина, и для смены пароля.
class _CurrentPasswordField extends StatelessWidget {
  const _CurrentPasswordField({
    required this.controller,
    required this.enabled,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool autofocus;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);

    return TextFormField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      obscureText: true,
      decoration: InputDecoration(labelText: s.currentPassword),
      validator: (value) => validatePassword(value, s),
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
    );
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13,
          height: 1.45,
          color: context.palette.danger,
        ),
      ),
    );
  }
}
