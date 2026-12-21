import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gen/adminaxis/v1/auth.pb.dart';
import 'src/widgets/motion.dart';
import 'src/api.dart';
import 'src/http_io.dart' if (dart.library.js_interop) 'src/http_web.dart' as http;
import 'src/session.dart';
import 'src/screens/certificates.dart';
import 'src/screens/account.dart';
import 'src/screens/users.dart';
import 'src/screens/login.dart';
import 'src/screens/mail.dart';
import 'src/screens/menu.dart';
import 'src/screens/password_reset.dart';
import 'src/screens/set_password.dart';
import 'src/screens/sms.dart';
import 'src/theme.dart';
import 'src/widgets/chrome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read before Flutter takes over the address bar.
  final resetToken = http.takeResetToken();
  final prefs = await SharedPreferences.getInstance();
  runApp(PanelApp(api: Api(), prefs: prefs, resetToken: resetToken));
}

enum _Stage { starting, login, setPassword, forgotPassword, resetLink, home }

enum _Page { menu, account, directory, sms, certificates, mail }

/// The whole panel. It keeps only what the screens share: the theme, who is
/// logged in, and which screen is shown. Everything else is the API's.
class PanelApp extends StatefulWidget {
  const PanelApp({super.key, required this.api, required this.prefs, this.resetToken});

  final Api api;
  final SharedPreferences prefs;

  /// Opened from a password reset e-mail (…/#reset=TOKEN).
  final String? resetToken;

  @override
  State<PanelApp> createState() => _PanelAppState();
}

class _PanelAppState extends State<PanelApp> {
  static const _themeKey = 'adminaxis.theme';

  late bool _dark;
  _Stage _stage = _Stage.starting;
  _Page _page = _Page.menu;
  Me? _me;
  String? _notice; // shown on the login screen (e.g. session expired)
  String? _success; // good news on the login screen (a new password)
  String _loginUser = ''; // login typed in before, e.g. after a new password
  (String, String)? _temporary; // login + temporary password

  @override
  void initState() {
    super.initState();
    // Remembered choice; on the first visit the system setting.
    final saved = widget.prefs.getString(_themeKey);
    _dark = saved == null
        ? WidgetsBinding.instance.platformDispatcher.platformBrightness != Brightness.light
        : saved == 'dark';
    if (widget.resetToken != null) {
      _stage = _Stage.resetLink;
    } else {
      _resume();
    }
  }

  /// An open session (cookie) survives a page reload.
  Future<void> _resume() async {
    try {
      final who = await widget.api.auth.whoAmI(WhoAmIRequest());
      setState(() {
        _me = Me.fromWhoAmI(who);
        _stage = _Stage.home;
      });
    } catch (_) {
      setState(() => _stage = _Stage.login);
    }
  }

  void _setTheme(bool dark) {
    setState(() => _dark = dark);
    widget.prefs.setString(_themeKey, dark ? 'dark' : 'light');
  }

  void _loggedIn(Me me) => setState(() {
    _me = me;
    _notice = null;
    _temporary = null;
    _page = _Page.menu;
    _stage = _Stage.home;
  });

  void _needsNewPassword(String user, String password) => setState(() {
    _temporary = (user, password);
    _notice = null;
    _stage = _Stage.setPassword;
  });

  Future<void> _logout() async {
    try {
      await widget.api.auth.logout(LogoutRequest());
    } catch (_) {
      // The session may already be gone; the screen goes back to login.
    }
    _toLogin(null);
  }

  void _toLogin(String? notice) => setState(() {
    _me = null;
    _temporary = null;
    _notice = notice;
    _success = null;
    _stage = _Stage.login;
  });

  void _passwordSet(String user) => setState(() {
    _notice = null;
    _success = 'Ustawiono nowe hasło. Zaloguj się nim.';
    _loginUser = user;
    _stage = _Stage.login;
  });

  void _sessionExpired() => _toLogin('Sesja wygasła. Zaloguj się ponownie.');

  @override
  Widget build(BuildContext context) {
    final p = _dark ? AaPalette.night : AaPalette.light;
    return AaTheme(
      palette: p,
      child: MaterialApp(
        title: 'AdminAxis',
        debugShowCheckedModeBanner: false,
        theme: materialTheme(p),
        locale: const Locale('pl'),
        builder: (context, child) => MinAppWidth(child: child!),
        home: AnnotatedRegion<SystemUiOverlayStyle>(
          value: _dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            body: AnimatedContainer(duration: const Duration(milliseconds: 250), color: p.bg, child: _body()),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    switch (_stage) {
      case _Stage.starting:
        return const SizedBox.expand();
      case _Stage.login:
        return LoginScreen(
          api: widget.api,
          dark: _dark,
          onTheme: _setTheme,
          notice: _notice,
          success: _success,
          initialUser: _loginUser,
          onLoggedIn: _loggedIn,
          onPasswordChangeRequired: _needsNewPassword,
          onForgotPassword: (user) => setState(() {
            _loginUser = user;
            _stage = _Stage.forgotPassword;
          }),
        );
      case _Stage.forgotPassword:
        return ForgotPasswordScreen(
          api: widget.api,
          dark: _dark,
          onTheme: _setTheme,
          initialUser: _loginUser,
          onDone: _passwordSet,
          onCancel: () => _toLogin(null),
        );
      case _Stage.resetLink:
        return ResetLinkScreen(
          api: widget.api,
          dark: _dark,
          onTheme: _setTheme,
          token: widget.resetToken!,
          onDone: _passwordSet,
          onCancel: () => _toLogin(null),
        );
      case _Stage.setPassword:
        final (user, password) = _temporary!;
        return SetPasswordScreen(
          api: widget.api,
          dark: _dark,
          onTheme: _setTheme,
          username: user,
          temporaryPassword: password,
          onLoggedIn: _loggedIn,
          onCancel: () => _toLogin(null),
          onLoginFailed: _toLogin,
        );
      case _Stage.home:
        final me = _me!;
        return _FadeIn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TopBar(
                userName: me.user.username,
                dark: _dark,
                onTheme: _setTheme,
                onLogout: _logout,
                onHome: _page == _Page.menu ? null : () => setState(() => _page = _Page.menu),
              ),
              Expanded(
                child: PanelSwitcher(
                  child: switch (_page) {
                    _Page.menu => MenuScreen(
                      key: const ValueKey(_Page.menu),
                      api: widget.api,
                      me: me,
                      onOpenAccount: () => setState(() => _page = _Page.account),
                      onOpenDirectory: () => setState(() => _page = _Page.directory),
                      onOpenSms: () => setState(() => _page = _Page.sms),
                      onOpenCertificates: () => setState(() => _page = _Page.certificates),
                      onOpenMail: () => setState(() => _page = _Page.mail),
                    ),
                    _Page.mail => MailScreen(
                      key: const ValueKey(_Page.mail),
                      api: widget.api,
                      onSessionExpired: _sessionExpired,
                      onBack: () => setState(() => _page = _Page.menu),
                    ),
                    _Page.certificates => CertificatesScreen(
                      key: const ValueKey(_Page.certificates),
                      api: widget.api,
                      me: me,
                      onSessionExpired: _sessionExpired,
                      onBack: () => setState(() => _page = _Page.menu),
                    ),
                    _Page.sms => SmsScreen(
                      key: const ValueKey(_Page.sms),
                      api: widget.api,
                      me: me,
                      onSessionExpired: _sessionExpired,
                      onBack: () => setState(() => _page = _Page.menu),
                    ),
                    _Page.directory => UsersScreen(
                      key: const ValueKey(_Page.directory),
                      api: widget.api,
                      me: me,
                      onSessionExpired: _sessionExpired,
                      onBack: () => setState(() => _page = _Page.menu),
                    ),
                    _Page.account => AccountScreen(
                      key: const ValueKey(_Page.account),
                      api: widget.api,
                      me: me,
                      onMeChanged: (m) => setState(() => _me = m),
                      onSessionExpired: _sessionExpired,
                      onBack: () => setState(() => _page = _Page.menu),
                    ),
                  },
                ),
              ),
            ],
          ),
        );
    }
  }
}

/// The top bar fades in after the login screen has left; the page itself
/// comes in with [PanelSwitcher] (still when animations are off).
class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: const Cubic(0.2, 0.8, 0.2, 1),
      builder: (context, t, child) => Opacity(opacity: t, child: child),
      child: child,
    );
  }
}
