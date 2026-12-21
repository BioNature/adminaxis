import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../gen/adminaxis/v1/auth.pb.dart';
import '../../gen/adminaxis/v1/password_reset.pb.dart';
import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/controls.dart';
import '../widgets/chrome.dart';

/// Layout of the screens before login (mockupy/README.md §3): form on the
/// left (10 % margin, max 360 px, centred vertically), stripes on the right,
/// theme switch in the top right corner.
///
/// Entry: the form fades in sliding down a little, then the stripes slide
/// in. Leaving (after a successful login): the form fades out, the stripes
/// fly to the left top first, then [onLeft]. Without animations (system
/// setting) everything is shown at once.
class EntryFrame extends StatefulWidget {
  const EntryFrame({
    super.key,
    required this.dark,
    required this.onTheme,
    required this.child,
    this.leaving = false,
    this.onLeft,
  });

  final bool dark;
  final ValueChanged<bool> onTheme;
  final Widget child;
  final bool leaving;
  final VoidCallback? onLeft;

  @override
  State<EntryFrame> createState() => _EntryFrameState();
}

class _EntryFrameState extends State<EntryFrame> with SingleTickerProviderStateMixin {
  static const _formIn = Duration(milliseconds: 600);
  static const _formOut = Duration(milliseconds: 260);
  late final AnimationController _form = AnimationController(vsync: this, duration: _formIn, reverseDuration: _formOut);
  bool _stripesLeaving = false;

  @override
  void initState() {
    super.initState();
    _form.forward();
  }

  @override
  void didUpdateWidget(EntryFrame old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) _leave();
  }

  Future<void> _leave() async {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    if (MediaQuery.disableAnimationsOf(context)) return widget.onLeft?.call();
    await _form.reverse();
    if (!mounted) return;
    if (!wide) return widget.onLeft?.call();
    setState(() => _stripesLeaving = true); // the stripes call onLeft
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 900;
    final still = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        if (wide)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: size.width * 0.46,
            child: Center(
              child: still ? const Stripes() : Stripes(delay: _formIn, leaving: _stripesLeaving, onLeft: widget.onLeft),
            ),
          ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _form,
            builder: (context, child) {
              if (still) return child!;
              final v = _form.value;
              final fade = _form.status == AnimationStatus.reverse
                  ? Curves.easeOut.transform(v)
                  : Curves.easeOut.transform((v / 0.6).clamp(0.0, 1.0)); // quickly visible
              final drop = const Cubic(0.2, 0.8, 0.2, 1).transform(v);
              return Opacity(
                opacity: fade,
                child: Transform.translate(offset: Offset(0, -36 * (1 - drop)), child: child),
              );
            },
            child: IgnorePointer(
              ignoring: widget.leaving,
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: size.height),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(wide ? size.width * 0.10 : 24, 64, 24, 64),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 360), child: widget.child),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 24,
          right: sidePadding(context),
          child: ThemeSwitch(dark: widget.dark, onChanged: widget.onTheme),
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
    this.success,
    this.initialUser = '',
    this.onForgotPassword,
  });

  final Api api;
  final bool dark;
  final ValueChanged<bool> onTheme;
  final ValueChanged<Me> onLoggedIn;
  final void Function(String user, String password) onPasswordChangeRequired;
  final String? notice;

  /// Good news (e.g. a new password was set), shown in green.
  final String? success;
  final String initialUser;

  /// "Nie pamiętam hasła" with the typed login; shown only when resetting by
  /// SMS code works (PasswordResetService.GetPasswordResetOptions).
  final ValueChanged<String>? onForgotPassword;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final _user = TextEditingController(text: widget.initialUser);
  final _password = TextEditingController();
  late String? _error = widget.notice;
  late String? _success = widget.success;
  bool _busy = false;
  bool _smsReset = false;

  @override
  void initState() {
    super.initState();
    if (widget.onForgotPassword != null) {
      widget.api.passwordReset.getPasswordResetOptions(GetPasswordResetOptionsRequest()).then((o) {
        if (mounted) setState(() => _smsReset = o.smsAvailable);
      }, onError: (_) {});
    }
  }

  Me? _done; // logged in: the screen is leaving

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
      _error = _success = null;
    });
    try {
      final res = await widget.api.auth.login(LoginRequest(username: user, password: password));
      TextInput.finishAutofillContext(); // lets the browser offer to save it
      if (mounted) setState(() => _done = Me.fromLogin(res));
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
      leaving: _done != null,
      onLeft: () => widget.onLoggedIn(_done!),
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
              autofocus: widget.initialUser.isEmpty,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            AaField(
              label: 'Hasło',
              controller: _password,
              obscure: true,
              autofocus: widget.initialUser.isNotEmpty,
              autofillHints: const [AutofillHints.password],
              onSubmitted: (_) => _submit(),
            ),
            if (_success != null) ...[const SizedBox(height: 20), AaSuccess(_success!)],
            if (_error != null) ...[const SizedBox(height: 20), AaError(_error!)],
            const SizedBox(height: 28),
            AaButton(label: 'Zaloguj', busyLabel: 'Logowanie…', busy: _busy, expand: true, onPressed: _submit),
            if (_smsReset) ...[
              const SizedBox(height: 12),
              AaButton(
                label: 'Nie pamiętam hasła',
                kind: AaButtonKind.secondary,
                expand: true,
                onPressed: _busy ? null : () => widget.onForgotPassword!(_user.text.trim()),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
