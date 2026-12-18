import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../gen/adminaxis/v1/auth.pb.dart';
import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/controls.dart';
import '../widgets/chrome.dart';

/// Layout of the screens before login (mockupy/README.md §3): form on the
/// left (10 % margin, max 360 px, centred vertically), stripes on the right,
/// theme switch in the top right corner.
class EntryFrame extends StatelessWidget {
  const EntryFrame({super.key, required this.dark, required this.onTheme, required this.child});

  final bool dark;
  final ValueChanged<bool> onTheme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 900;
    return Stack(
      children: [
        if (wide)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: size.width * 0.46,
            child: const Center(child: Stripes()),
          ),
        Positioned.fill(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.height),
              child: Padding(
                padding: EdgeInsets.fromLTRB(wide ? size.width * 0.10 : 24, 64, 24, 64),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 360), child: child),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 24,
          right: sidePadding(context),
          child: ThemeSwitch(dark: dark, onChanged: onTheme),
        ),
      ],
    );
  }
}

/// Heading with the accent bar above it.
class EntryHeading extends StatelessWidget {
  const EntryHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AccentBar(),
      const SizedBox(height: 10),
      Semantics(header: true, child: Text(text, style: AaText.h1(AaTheme.of(context)))),
    ],
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.api,
    required this.dark,
    required this.onTheme,
    required this.onLoggedIn,
    required this.onPasswordChangeRequired,
    this.notice,
  });

  final Api api;
  final bool dark;
  final ValueChanged<bool> onTheme;
  final ValueChanged<Me> onLoggedIn;
  final void Function(String user, String password) onPasswordChangeRequired;
  final String? notice;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController();
  final _password = TextEditingController();
  late String? _error = widget.notice;
  bool _busy = false;

  @override
  void dispose() {
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final user = _user.text.trim();
    final password = _password.text;
    if (user.isEmpty || password.isEmpty) {
      setState(() => _error = 'Wpisz login i hasło.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await widget.api.auth.login(LoginRequest(username: user, password: password));
      TextInput.finishAutofillContext(); // lets the browser offer to save it
      widget.onLoggedIn(Me.fromLogin(res));
    } catch (e) {
      if (isPasswordChangeRequired(e)) {
        widget.onPasswordChangeRequired(user, password);
        return;
      }
      if (mounted) {
        setState(() {
          _busy = false;
          _error = explain(e);
          _password.clear();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
            const EntryHeading('Zaloguj się'),
            const SizedBox(height: 20),
            AaField(
              label: 'Użytkownik',
              controller: _user,
              autofocus: true,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            AaField(
              label: 'Hasło',
              controller: _password,
              obscure: true,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[const SizedBox(height: 20), AaError(_error!)],
            const SizedBox(height: 28),
            AaButton(label: 'Zaloguj', busyLabel: 'Logowanie…', busy: _busy, expand: true, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
