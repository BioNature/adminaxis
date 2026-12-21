import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../gen/adminaxis/v1/user.pb.dart';
import '../../gen/adminaxis/v1/password_reset.pb.dart';
import '../api.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/controls.dart';
import '../widgets/password_rules.dart';
import 'login.dart';

/// The two new-password fields with the domain's rules, shared by both
/// screens below.
class _NewPassword {
  final first = TextEditingController();
  final second = TextEditingController();

  void dispose() {
    first.dispose();
    second.dispose();
  }

  /// What is wrong before asking the server (null: send it).
  String? get problem {
    if (first.text.isEmpty || second.text.isEmpty) return 'Wpisz nowe hasło dwa razy.';
    if (first.text != second.text) return 'Hasła się różnią.';
    return null;
  }

  List<Widget> widgets(GetPasswordPolicyResponse? policy, VoidCallback submit, {bool autofocus = false}) => [
    PasswordRules(policy: policy, withMinAge: false),
    const SizedBox(height: 20),
    AaField(
      label: 'Nowe hasło',
      controller: first,
      obscure: true,
      autofocus: autofocus,
      autofillHints: const [AutofillHints.newPassword],
      textInputAction: TextInputAction.next,
    ),
    const SizedBox(height: 20),
    AaField(
      label: 'Powtórz nowe hasło',
      controller: second,
      obscure: true,
      autofillHints: const [AutofillHints.newPassword],
      onSubmitted: (_) => submit(),
    ),
  ];
}

/// "Nie pamiętam hasła" on the login screen: a code by SMS to the mobile
/// number in the account's data, then a new password
/// (PasswordResetService: StartSmsPasswordReset, VerifySmsPasswordReset,
/// CompletePasswordReset). Not for administrators – the server sends them
/// nothing, and the answer is the same for every login.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.api,
    required this.dark,
    required this.onTheme,
    required this.initialUser,
    required this.onDone,
    required this.onCancel,
  });

  final Api api;
  final bool dark;
  final ValueChanged<bool> onTheme;
  final String initialUser;

  /// The password is set: back to the login screen with this login.
  final ValueChanged<String> onDone;
  final VoidCallback onCancel;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final _user = TextEditingController(text: widget.initialUser);
  final _code = TextEditingController();
  final _pw = _NewPassword();
  GetPasswordPolicyResponse? _policy;
  bool _sent = false;
  bool _busy = false;
  String? _token; // after a right code
  String? _error;
  String? _note;

  @override
  void initState() {
    super.initState();
    widget.api.auth.getPasswordPolicy(GetPasswordPolicyRequest()).then((p) {
      if (mounted) setState(() => _policy = p);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _user.dispose();
    _code.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final user = _user.text.trim();
    if (user.isEmpty) {
      setState(() => _error = 'Wpisz login.');
      return;
    }
    setState(() {
      _busy = true;
      _error = _note = null;
    });
    try {
      await widget.api.passwordReset.startSmsPasswordReset(StartSmsPasswordResetRequest(username: user));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _note = _sent ? 'Wysłano nowy kod – poprzedni już nie działa.' : null;
        _sent = true;
        _token = null;
        _code.clear();
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = explain(e);
        });
      }
    }
  }

  Future<void> _set() async {
    if (_busy) return;
    final code = _code.text.trim();
    if (_token == null && code.isEmpty) {
      setState(() => _error = 'Wpisz kod z SMS-a.');
      return;
    }
    final problem = _pw.problem;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = _note = null;
    });
    final user = _user.text.trim();
    try {
      _token ??= (await widget.api.passwordReset.verifySmsPasswordReset(
        VerifySmsPasswordResetRequest(username: user, code: code),
      )).resetToken;
      final res = await widget.api.passwordReset.completePasswordReset(
        CompletePasswordResetRequest(resetToken: _token!, newPassword: _pw.first.text),
      );
      TextInput.finishAutofillContext();
      widget.onDone(res.username);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = explain(e, passwordChange: true);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return EntryFrame(
      dark: widget.dark,
      onTheme: widget.onTheme,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(alignment: Alignment.centerLeft, child: LogoStacked()),
            const SizedBox(height: 40),
            const EntryHeading('Nowe hasło'),
            const SizedBox(height: 12),
            if (!_sent) ...[
              Text(
                'Wpisz login. Na numer komórki zapisany w danych konta przyjdzie SMS z kodem. '
                'Administratorzy ustawiają hasło u innego administratora.',
                style: AaText.body(p),
              ),
              const SizedBox(height: 20),
              AaField(
                label: 'Użytkownik',
                controller: _user,
                autofocus: true,
                autofillHints: const [AutofillHints.username],
                onSubmitted: (_) => _send(),
              ),
              if (_error != null) ...[const SizedBox(height: 20), AaError(_error!)],
              const SizedBox(height: 28),
              AaButton(label: 'Wyślij kod SMS', busyLabel: 'Wysyłanie…', busy: _busy, expand: true, onPressed: _send),
            ] else ...[
              Text(
                'Jeśli konto ${_user.text.trim()} ma w danych numer komórki, za chwilę przyjdzie SMS z kodem '
                '(ważny 10 minut). Wpisz go i ustaw nowe hasło.',
                style: AaText.body(p),
              ),
              const SizedBox(height: 20),
              AaField(
                label: 'Kod z SMS-a',
                controller: _code,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: 6,
                enabled: _token == null,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              ..._pw.widgets(_policy, _set),
              if (_note != null) ...[const SizedBox(height: 20), AaSuccess(_note!)],
              if (_error != null) ...[const SizedBox(height: 20), AaError(_error!)],
              const SizedBox(height: 28),
              AaButton(label: 'Ustaw hasło', busyLabel: 'Zapisywanie…', busy: _busy, expand: true, onPressed: _set),
              const SizedBox(height: 12),
              AaButton(
                label: 'Wyślij kod ponownie',
                kind: AaButtonKind.secondary,
                expand: true,
                onPressed: _busy || _token != null ? null : _send,
              ),
            ],
            const SizedBox(height: 12),
            AaButton(
              label: 'Wróć do logowania',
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

/// The page opened from the e-mailed link (…/#reset=TOKEN): the person sets
/// a new password (GetPasswordReset, CompletePasswordReset).
class ResetLinkScreen extends StatefulWidget {
  const ResetLinkScreen({
    super.key,
    required this.api,
    required this.dark,
    required this.onTheme,
    required this.token,
    required this.onDone,
    required this.onCancel,
  });

  final Api api;
  final bool dark;
  final ValueChanged<bool> onTheme;
  final String token;
  final ValueChanged<String> onDone;
  final VoidCallback onCancel;

  @override
  State<ResetLinkScreen> createState() => _ResetLinkScreenState();
}

class _ResetLinkScreenState extends State<ResetLinkScreen> {
  final _pw = _NewPassword();
  GetPasswordPolicyResponse? _policy;
  GetPasswordResetResponse? _reset;
  bool _loading = true;
  bool _busy = false;
  String? _linkError;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.api.auth.getPasswordPolicy(GetPasswordPolicyRequest()).then((p) {
      if (mounted) setState(() => _policy = p);
    }, onError: (_) {});
    widget.api.passwordReset
        .getPasswordReset(GetPasswordResetRequest(resetToken: widget.token))
        .then(
          (r) {
            if (mounted) {
              setState(() {
                _reset = r;
                _loading = false;
              });
            }
          },
          onError: (Object e) {
            if (mounted) {
              setState(() {
                _linkError = explain(e);
                _loading = false;
              });
            }
          },
        );
  }

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  Future<void> _set() async {
    if (_busy) return;
    final problem = _pw.problem;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await widget.api.passwordReset.completePasswordReset(
        CompletePasswordResetRequest(resetToken: widget.token, newPassword: _pw.first.text),
      );
      TextInput.finishAutofillContext();
      widget.onDone(res.username);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = explain(e, passwordChange: true);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final r = _reset;
    final who = r == null
        ? ''
        : r.displayName.isEmpty
        ? r.username
        : '${r.displayName} (${r.username})';
    return EntryFrame(
      dark: widget.dark,
      onTheme: widget.onTheme,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Align(alignment: Alignment.centerLeft, child: LogoStacked()),
            const SizedBox(height: 40),
            const EntryHeading('Ustaw nowe hasło'),
            const SizedBox(height: 12),
            if (_loading)
              Text('Sprawdzanie linku…', style: AaText.body(p))
            else if (_linkError != null)
              AaError(_linkError!)
            else ...[
              Text('Nowe hasło do konta $who.', style: AaText.body(p)),
              const SizedBox(height: 16),
              ..._pw.widgets(_policy, _set, autofocus: true),
              if (_error != null) ...[const SizedBox(height: 20), AaError(_error!)],
              const SizedBox(height: 28),
              AaButton(label: 'Ustaw hasło', busyLabel: 'Zapisywanie…', busy: _busy, expand: true, onPressed: _set),
            ],
            const SizedBox(height: 12),
            AaButton(
              label: 'Przejdź do logowania',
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
