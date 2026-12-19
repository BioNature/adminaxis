import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../gen/adminaxis/v1/auth.pb.dart';
import '../../gen/adminaxis/v1/user.pb.dart';
import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/controls.dart';
import '../widgets/password_rules.dart';
import 'login.dart';

/// First login with a temporary password: Login answered
/// "password_change_required", so the person sets their own password
/// (AuthService.ChangePassword, no session needed) and is logged in with it.
class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({
    super.key,
    required this.api,
    required this.dark,
    required this.onTheme,
    required this.username,
    required this.temporaryPassword,
    required this.onLoggedIn,
    required this.onCancel,
    required this.onLoginFailed,
  });

  final Api api;
  final bool dark;
  final ValueChanged<bool> onTheme;
  final String username;
  final String temporaryPassword;
  final ValueChanged<Me> onLoggedIn;
  final VoidCallback onCancel;
  final ValueChanged<String> onLoginFailed;

  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  GetPasswordPolicyResponse? _policy;
  String? _error;
  Me? _done; // logged in: the screen is leaving
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.api.auth.getPasswordPolicy(GetPasswordPolicyRequest()).then((p) {
      if (mounted) setState(() => _policy = p);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final pw = _new.text;
    if (pw.isEmpty || _repeat.text.isEmpty) {
      setState(() => _error = 'Wpisz nowe hasło dwa razy.');
      return;
    }
    if (pw != _repeat.text) {
      setState(() => _error = 'Hasła się różnią.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.auth.changePassword(
        ChangePasswordRequest(username: widget.username, currentPassword: widget.temporaryPassword, newPassword: pw),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = explain(e, passwordChange: true);
        });
      }
      return;
    }
    try {
      final res = await widget.api.auth.login(LoginRequest(username: widget.username, password: pw));
      TextInput.finishAutofillContext();
      if (mounted) setState(() => _done = Me.fromLogin(res));
    } catch (e) {
      widget.onLoginFailed('Hasło zmienione. ${explain(e)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return EntryFrame(
      dark: widget.dark,
      onTheme: widget.onTheme,
      leaving: _done != null,
      onLeft: () => widget.onLoggedIn(_done!),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(alignment: Alignment.centerLeft, child: LogoStacked()),
            const SizedBox(height: 40),
            const EntryHeading('Ustaw nowe hasło'),
            const SizedBox(height: 12),
            Text(
              'Konto ${widget.username} ma hasło tymczasowe. Ustaw własne, żeby się zalogować.',
              style: AaText.body(p),
            ),
            const SizedBox(height: 16),
            PasswordRules(policy: _policy, withMinAge: false),
            const SizedBox(height: 20),
            AaField(
              label: 'Nowe hasło',
              controller: _new,
              obscure: true,
              autofocus: true,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            AaField(
              label: 'Powtórz nowe hasło',
              controller: _repeat,
              obscure: true,
              autofillHints: const [AutofillHints.newPassword],
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[const SizedBox(height: 20), AaError(_error!)],
            const SizedBox(height: 28),
            AaButton(label: 'Ustaw hasło', busyLabel: 'Zapisywanie…', busy: _busy, expand: true, onPressed: _submit),
            const SizedBox(height: 12),
            AaButton(
              label: 'Anuluj',
              kind: AaButtonKind.secondary,
              expand: true,
              onPressed: _busy ? null : widget.onCancel,
            ),
          ],
        ),
      ),
    );
  }
}
