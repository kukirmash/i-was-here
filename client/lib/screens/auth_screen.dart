import 'package:flutter/material.dart';

import '../agate/agate_view.dart';
import '../api/api_client.dart';
import '../i18n/app_strings.dart';
import '../i18n/validators.dart';
import '../session/session_controller.dart';
import '../theme/app_palette.dart';

/// Вход и регистрация в одном экране: бэкенд отдаёт токен сразу после
/// регистрации, поэтому оба сценария заканчиваются одинаково — сессией.
///
/// Закрывается с `true`, если вход удался.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.session,
    this.startWithRegister = false,
  });

  final SessionController session;

  /// Заголовок «Создать камень» ведёт сразу на регистрацию.
  final bool startWithRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  /// Декоративный образец для заголовка — тот же генератор, без пользователя.
  static const int _sampleMs = 1779025200000;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _login = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  late bool _register = widget.startWithRegister;
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _switchMode(bool register) {
    if (_busy || register == _register) return;
    setState(() {
      _register = register;
      _error = null;
    });
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _busy = true;
      _error = null;
    });

    final login = _login.text.trim();
    final password = _password.text;
    try {
      if (_register) {
        await widget.session.register(login: login, password: password);
      } else {
        await widget.session.login(login: login, password: password);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
    final theme = Theme.of(context);
    final palette = context.palette;
    final s = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_register ? s.authRegisterTitle : s.authLoginTitle),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 48),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Center(
                    child: AgateView(
                      createdAtMs: _sampleMs,
                      size: 132,
                      points: 110,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    _register ? s.authNewStone : s.authWelcomeBack,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall,
                  ),
                  const SizedBox(height: 14),
                  if (_register)
                    Text(
                      s.authRegisterSubtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 13.5),
                    ),
                  const SizedBox(height: 30),
                  SegmentedButton<bool>(
                    segments: <ButtonSegment<bool>>[
                      ButtonSegment<bool>(
                        value: false,
                        label: Text(s.authLoginTitle),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        label: Text(s.authRegisterTitle),
                      ),
                    ],
                    selected: <bool>{_register},
                    showSelectedIcon: false,
                    onSelectionChanged: _busy
                        ? null
                        : (selection) => _switchMode(selection.first),
                    style: SegmentedButton.styleFrom(
                      foregroundColor: palette.body,
                      backgroundColor: palette.surface,
                      selectedForegroundColor: palette.onAccent,
                      selectedBackgroundColor: palette.accent,
                      side: BorderSide(color: palette.line),
                      textStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _login,
                    autofocus: true,
                    enabled: !_busy,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(labelText: s.loginLabel),
                    validator: (value) => validateLogin(value, s),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _password,
                    enabled: !_busy,
                    obscureText: true,
                    textInputAction:
                        _register ? TextInputAction.next : TextInputAction.done,
                    decoration: InputDecoration(labelText: s.passwordLabel),
                    validator: (value) => validatePassword(value, s),
                    onFieldSubmitted: _register ? null : (_) => _submit(),
                  ),
                  if (_register) ...<Widget>[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirm,
                      enabled: !_busy,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      decoration:
                          InputDecoration(labelText: s.repeatPasswordLabel),
                      validator: (value) {
                        if ((value ?? '').isEmpty) {
                          return s.repeatPasswordRequired;
                        }
                        if (value != _password.text) {
                          return s.passwordsMismatch;
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _submit(),
                    ),
                  ],
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: 18),
                    Text(
                      s.apiError(_error!),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: palette.danger,
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _register ? s.createStoneAction : s.signInAction,
                          ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _busy ? null : () => _switchMode(!_register),
                    child: Text(_register ? s.haveAccount : s.noAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
