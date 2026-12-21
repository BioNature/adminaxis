import 'dart:async';

import 'package:flutter/material.dart';
import 'package:protobuf/well_known_types/google/protobuf/field_mask.pb.dart';

import '../../gen/adminaxis/v1/role.pb.dart';
import '../../gen/adminaxis/v1/user.pb.dart';
import '../accounts_util.dart';
import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/password_rules.dart';

/// Section heading inside a panel.
class FormHeading extends StatelessWidget {
  const FormHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        text,
        style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
      ),
    );
  }
}

/// Two fields side by side on wide panels, one under the other on narrow.
class _Pair extends StatelessWidget {
  const _Pair(this.a, this.b);

  final Widget a, b;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < 400
        ? Column(children: [a, const SizedBox(height: 14), b])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: a),
              const SizedBox(width: 14),
              Expanded(child: b),
            ],
          ),
  );
}

/// Personal and organisational details, shared by the new-account and the
/// edit form.
class _Details {
  _Details([User? u])
    : given = TextEditingController(text: u?.givenName ?? ''),
      surname = TextEditingController(text: u?.surname ?? ''),
      display = TextEditingController(text: u?.displayName ?? ''),
      email = TextEditingController(text: u?.email ?? ''),
      mobile = TextEditingController(text: u?.mobile ?? ''),
      title = TextEditingController(text: u?.title ?? ''),
      department = TextEditingController(text: u?.department ?? ''),
      company = TextEditingController(text: u?.company ?? '');

  final TextEditingController given, surname, display, email, mobile, title, department, company;

  /// API field name and its controller.
  List<(String, TextEditingController)> get fields => [
    ('given_name', given),
    ('surname', surname),
    ('display_name', display),
    ('email', email),
    ('mobile', mobile),
    ('title', title),
    ('department', department),
    ('company', company),
  ];

  void dispose() {
    for (final (_, c) in fields) {
      c.dispose();
    }
  }

  /// required: the new-account form, where the name and e-mail must be
  /// filled in (marked with "*").
  ///
  /// errors: fields to outline in red (given_name, surname, email);
  /// displayHint and emailHint: grey text of what is used when the field
  /// stays empty.
  List<Widget> widgets({
    String? displayHelp,
    bool required = false,
    Set<String> errors = const {},
    String? displayHint,
    String? emailHint,
    String? emailHelp,
  }) => [
    _Pair(
      AaField(label: required ? 'Imię *' : 'Imię', controller: given, error: errors.contains('given_name')),
      AaField(label: required ? 'Nazwisko *' : 'Nazwisko', controller: surname, error: errors.contains('surname')),
    ),
    const SizedBox(height: 14),
    AaField(label: 'Nazwa wyświetlana', controller: display, help: displayHelp, hint: displayHint),
    const SizedBox(height: 14),
    _Pair(
      AaField(
        label: required ? 'E-mail *' : 'E-mail',
        controller: email,
        keyboardType: TextInputType.emailAddress,
        hint: emailHint,
        help: emailHelp,
        error: errors.contains('email'),
      ),
      AaField(label: 'Komórka', controller: mobile, keyboardType: TextInputType.phone),
    ),
    const SizedBox(height: 14),
    _Pair(AaField(label: 'Stanowisko', controller: title), AaField(label: 'Dział', controller: department)),
    const SizedBox(height: 14),
    AaField(label: 'Firma', controller: company),
  ];
}

/// Temporary password: typed twice or generated; the rules of the domain
/// are shown. A generated password is shown so it can be passed on.
/// [permanent]: the person types their own password (nothing generated).
class _TempPassword {
  _TempPassword({this.permanent = false});

  final bool permanent;
  final first = TextEditingController();
  final second = TextEditingController();
  String? generated;

  void generate() {
    generated = generatePassword();
    first.text = generated!;
    second.text = generated!;
  }

  void dispose() {
    first.dispose();
    second.dispose();
  }

  /// What is wrong with the typed password (null: fine as far as the panel
  /// can tell; the domain checks the rest).
  String? problem(GetPasswordPolicyResponse? policy) {
    if (first.text.isEmpty) return permanent ? 'Podaj hasło.' : 'Podaj hasło tymczasowe albo je wygeneruj.';
    if (first.text != second.text) return 'Hasła się różnią.';
    final min = policy?.minLength ?? 12;
    if (first.text.length < min) return 'Hasło musi mieć co najmniej $min znaków.';
    return null;
  }

  /// The empty password fields ("password", "password2").
  Set<String> get missing => {if (first.text.isEmpty) 'password', if (second.text.isEmpty) 'password2'};

  List<Widget> widgets(
    BuildContext context,
    GetPasswordPolicyResponse? policy,
    VoidCallback changed, {
    Set<String> errors = const {},
  }) {
    final p = AaTheme.of(context);
    return [
      PasswordRules(policy: policy, withMinAge: false),
      const SizedBox(height: 14),
      _Pair(
        AaField(
          label: permanent ? 'Hasło *' : 'Hasło tymczasowe *',
          controller: first,
          obscure: true,
          autofillHints: const [],
          error: errors.contains('password'),
        ),
        AaField(
          label: 'Powtórz hasło *',
          controller: second,
          obscure: true,
          autofillHints: const [],
          error: errors.contains('password2'),
        ),
      ),
      if (permanent) ...[
        const SizedBox(height: 10),
        Text(
          'Hasło wpisuje osoba, której dotyczy konto – nie musi go potem zmieniać.',
          style: AaText.label(p).copyWith(fontSize: 12),
        ),
      ] else ...[
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AaButton(
              label: 'Wygeneruj hasło',
              kind: AaButtonKind.secondary,
              compact: true,
              onPressed: () {
                generate();
                changed();
              },
            ),
            if (generated != null && first.text == generated)
              SelectableText.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'Hasło do przekazania: ', style: AaText.label(p)),
                    TextSpan(
                      text: generated,
                      style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text('Osoba ustawi własne hasło przy pierwszym logowaniu.', style: AaText.label(p).copyWith(fontSize: 12)),
      ],
    ];
  }
}

/// Role check boxes (the same rules as in the account details).
Widget _roleChecks(Me me, List<Role> roles, Set<String> chosen, bool busy, void Function(String, bool) set) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final r in roles.where((r) => r.name != 'SuperAdmin'))
        Builder(
          builder: (context) {
            final why = cannotGrant(me, r);
            final notes = [if (r.description.isNotEmpty) r.description, ?why];
            return AaCheck(
              value: chosen.contains(r.name),
              label: r.name,
              note: notes.isEmpty ? null : notes.join(' · '),
              onChanged: why != null || busy ? null : (v) => set(r.name, v),
            );
          },
        ),
    ],
  );
}

/// "Nowe konto": UserService.CreateUser.
class NewUserPanel extends StatefulWidget {
  const NewUserPanel({
    super.key,
    required this.api,
    required this.me,
    required this.roles,
    required this.activeDirectory,
    this.emailDomain,
    required this.onSessionExpired,
    required this.onCreated,
    required this.onCancel,
  });

  final Api api;
  final Me me;
  final List<Role>? roles;
  final bool activeDirectory;

  /// E-mail addresses are made as login@emailDomain (null: typed in).
  final String? emailDomain;
  final VoidCallback onSessionExpired;

  /// The new account and what to tell the person who created it.
  final void Function(User user, String note) onCreated;
  final VoidCallback onCancel;

  @override
  State<NewUserPanel> createState() => _NewUserPanelState();
}

class _NewUserPanelState extends State<NewUserPanel> {
  final _d = _Details();
  final _login = TextEditingController();
  final _pw = _TempPassword();
  bool _loginTyped = false; // the person changed the proposed login
  bool _settingLogin = false;
  String? _loginNote; // e.g. the login from the name was taken
  Timer? _proposeTimer;
  GetPasswordPolicyResponse? _policy;
  List<String> _containers = const [];
  String _container = '';
  late final Set<String> _roles = {
    if (widget.roles?.any((r) => r.name == 'AAUser' && cannotGrant(widget.me, r) == null) ?? false) 'AAUser',
  };
  bool _busy = false;
  String? _error;
  bool _showErrors = false; // after "Utwórz konto" with required fields empty

  /// Required fields left empty.
  Set<String> get _missing => {
    if (_d.given.text.trim().isEmpty) 'given_name',
    if (_d.surname.text.trim().isEmpty) 'surname',
    if (_d.email.text.trim().isEmpty && widget.emailDomain == null) 'email',
    if (_login.text.trim().isEmpty) 'login',
    ..._pw.missing,
  };

  @override
  void initState() {
    super.initState();
    for (final c in [_d.given, _d.surname]) {
      c.addListener(_proposeLogin);
    }
    // The grey display name and e-mail follow the name and login; red
    // outlines go away as fields are filled in.
    for (final c in [_d.given, _d.surname, _d.email, _login, _pw.first, _pw.second]) {
      c.addListener(() {
        if (mounted) setState(() {});
      });
    }
    _login.addListener(() {
      if (!_settingLogin) _loginTyped = true;
    });
    widget.api.auth.getPasswordPolicy(GetPasswordPolicyRequest()).then((p) {
      if (mounted) setState(() => _policy = p);
    }, onError: (_) {});
    if (widget.activeDirectory) {
      widget.api.users.listUserContainers(ListUserContainersRequest()).then((r) {
        if (mounted) setState(() => _containers = r.containers);
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _d.dispose();
    _login.dispose();
    _pw.dispose();
    _proposeTimer?.cancel();
    super.dispose();
  }

  /// Asks the server for a free login by the login pattern, a moment after
  /// the name stops changing; a login typed by hand is kept.
  void _proposeLogin() {
    if (_loginTyped) return;
    _proposeTimer?.cancel();
    _proposeTimer = Timer(const Duration(milliseconds: 400), () async {
      final given = _d.given.text.trim(), surname = _d.surname.text.trim();
      if (given.isEmpty && surname.isEmpty) return _setLogin('', null);
      try {
        final res = await widget.api.users.proposeUsername(ProposeUsernameRequest(givenName: given, surname: surname));
        if (!mounted || _loginTyped || given != _d.given.text.trim() || surname != _d.surname.text.trim()) return;
        _setLogin(res.username, res.repeated ? 'login z imienia i nazwiska jest zajęty – dodano numer' : null);
      } catch (e) {
        if (isUnauthenticated(e)) return widget.onSessionExpired();
        if (mounted) _setLogin('', explain(e));
      }
    });
  }

  void _setLogin(String login, String? note) {
    _settingLogin = true;
    _login.text = login;
    _settingLogin = false;
    setState(() => _loginNote = note);
  }

  Future<void> _create() async {
    final problem = _missing.isNotEmpty ? 'Wypełnij pola obowiązkowe.' : _pw.problem(_policy);
    if (problem != null) {
      setState(() {
        _showErrors = true;
        _error = problem;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await widget.api.users.createUser(
        CreateUserRequest(
          username: _login.text.trim(),
          displayName: _d.display.text.trim(),
          givenName: _d.given.text.trim(),
          surname: _d.surname.text.trim(),
          email: _d.email.text.trim(),
          mobile: _d.mobile.text.trim(),
          title: _d.title.text.trim(),
          department: _d.department.text.trim(),
          company: _d.company.text.trim(),
          password: _pw.first.text,
          roles: _roles.toList()..sort(),
          noRole: _roles.isEmpty,
          container: _container,
        ),
      );
      final note = _pw.generated != null && _pw.first.text == _pw.generated
          ? 'Utworzono konto ${res.user.username}. Hasło tymczasowe do przekazania: ${_pw.generated}'
          : 'Utworzono konto ${res.user.username} z hasłem tymczasowym.';
      widget.onCreated(res.user, note);
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = explain(e);
      });
    }
  }

  Widget _loginField() => AaField(
    label: 'Login *',
    controller: _login,
    error: _showErrors && _missing.contains('login'),
    help: [
      ?_loginNote,
      'podpowiadany według wzorca loginów (Źródło kont); można zmienić',
      widget.activeDirectory ? 'a-z, 0-9, „.”, „_”, „-”, najwyżej 20 znaków' : 'a-z, 0-9, „.”, „_”, „-”',
    ].join(' · '),
  );

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final roles = widget.roles;
    return Panel(
      title: 'Nowe konto',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FormHeading('Osoba'),
          ...(() {
            final name = '${_d.given.text.trim()} ${_d.surname.text.trim()}'.trim();
            final domain = widget.emailDomain;
            final login = _login.text.trim();
            final w = _d.widgets(
              required: true,
              errors: _showErrors ? _missing : const {},
              displayHint: name.isEmpty ? null : name,
              displayHelp: 'wypełnia się z imienia i nazwiska; można wpisać inną',
              emailHint: domain == null ? null : '${login.isEmpty ? 'login' : login}@$domain',
              emailHelp: domain == null ? null : 'puste pole – adres automatyczny; można wpisać inny',
            );
            return [w.first, const SizedBox(height: 14), _loginField(), ...w.skip(1)];
          })(),
          if (widget.activeDirectory) ...[
            const SizedBox(height: 14),
            AaSelect<String>(
              label: 'Jednostka (OU)',
              value: _container,
              options: [('', 'gałąź startowa'), for (final c in _containers) (c, c)],
              onChanged: _busy ? null : (v) => setState(() => _container = v),
              help: 'gdzie w Active Directory powstanie konto',
            ),
          ],
          const SizedBox(height: 8),
          const FormHeading('Hasło tymczasowe'),
          ..._pw.widgets(context, _policy, () => setState(() {}), errors: _showErrors ? _missing : const {}),
          const SizedBox(height: 8),
          const FormHeading('Role'),
          if (roles == null)
            Text(
              'Konto dostanie rolę AAUser (do wyboru ról potrzebne jest uprawnienie „Przeglądanie ról”).',
              style: AaText.body(p),
            )
          else ...[
            _roleChecks(
              widget.me,
              roles,
              _roles,
              _busy,
              (n, v) => setState(() => v ? _roles.add(n) : _roles.remove(n)),
            ),
            if (_roles.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Bez żadnej roli konto będzie tylko widoczne – ta osoba nie zaloguje się do AdminAxis.',
                  style: AaText.body(p).copyWith(color: AaPalette.warning),
                ),
              ),
          ],
          const SizedBox(height: 14),
          Text('* pole obowiązkowe', style: AaText.label(p).copyWith(fontSize: 12)),
          if (_error != null) ...[const SizedBox(height: 14), AaError(_error!)],
          const SizedBox(height: 20),
          AaButtonBar(
            children: [
              AaButton(label: 'Utwórz konto', busyLabel: 'Tworzenie…', busy: _busy, onPressed: _busy ? null : _create),
              AaButton(label: 'Anuluj', kind: AaButtonKind.secondary, onPressed: _busy ? null : widget.onCancel),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Zmień dane": UserService.UpdateUser with the changed fields only.
class EditUserForm extends StatefulWidget {
  const EditUserForm({
    super.key,
    required this.api,
    required this.user,
    required this.onSessionExpired,
    required this.onSaved,
    required this.onCancel,
  });

  final Api api;
  final User user;
  final VoidCallback onSessionExpired;
  final ValueChanged<User> onSaved;
  final VoidCallback onCancel;

  @override
  State<EditUserForm> createState() => _EditUserFormState();
}

class _EditUserFormState extends State<EditUserForm> {
  late final _d = _Details(widget.user);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _d.dispose();
    super.dispose();
  }

  String _old(String field) => switch (field) {
    'given_name' => widget.user.givenName,
    'surname' => widget.user.surname,
    'display_name' => widget.user.displayName,
    'email' => widget.user.email,
    'mobile' => widget.user.mobile,
    'title' => widget.user.title,
    'department' => widget.user.department,
    _ => widget.user.company,
  };

  Future<void> _save() async {
    final changed = [
      for (final (f, c) in _d.fields)
        if (c.text.trim() != _old(f)) f,
    ];
    if (changed.isEmpty) {
      widget.onCancel();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await widget.api.users.updateUser(
        UpdateUserRequest(
          username: widget.user.username,
          user: User(
            givenName: _d.given.text.trim(),
            surname: _d.surname.text.trim(),
            displayName: _d.display.text.trim(),
            email: _d.email.text.trim(),
            mobile: _d.mobile.text.trim(),
            title: _d.title.text.trim(),
            department: _d.department.text.trim(),
            company: _d.company.text.trim(),
          ),
          updateMask: FieldMask(paths: changed),
        ),
      );
      widget.onSaved(res.user);
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = explain(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const FormHeading('Zmiana danych'),
      ..._d.widgets(),
      if (_error != null) ...[const SizedBox(height: 14), AaError(_error!)],
      const SizedBox(height: 18),
      AaButtonBar(
        children: [
          AaButton(label: 'Zapisz dane', busyLabel: 'Zapisywanie…', busy: _busy, onPressed: _busy ? null : _save),
          AaButton(label: 'Anuluj', kind: AaButtonKind.secondary, onPressed: _busy ? null : widget.onCancel),
        ],
      ),
    ],
  );
}

/// "Hasło tymczasowe" / "Hasło stałe": UserService.ResetUserPassword. A
/// permanent password is typed by the person standing next to the
/// administrator and need not be changed.
class ResetPasswordForm extends StatefulWidget {
  const ResetPasswordForm({
    super.key,
    required this.api,
    required this.user,
    required this.onSessionExpired,
    required this.onDone,
    required this.onCancel,
    this.permanent = false,
  });

  final bool permanent;

  final Api api;
  final User user;
  final VoidCallback onSessionExpired;

  /// What to tell the person who reset it.
  final ValueChanged<String> onDone;
  final VoidCallback onCancel;

  @override
  State<ResetPasswordForm> createState() => _ResetPasswordFormState();
}

class _ResetPasswordFormState extends State<ResetPasswordForm> {
  late final _pw = _TempPassword(permanent: widget.permanent);
  GetPasswordPolicyResponse? _policy;
  bool _busy = false;
  bool _showErrors = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_pw.first, _pw.second]) {
      c.addListener(() {
        if (mounted && _showErrors) setState(() {});
      });
    }
    widget.api.auth.getPasswordPolicy(GetPasswordPolicyRequest()).then((p) {
      if (mounted) setState(() => _policy = p);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _pw.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    final problem = _pw.missing.isNotEmpty ? 'Wypełnij pola obowiązkowe.' : _pw.problem(_policy);
    if (problem != null) {
      setState(() {
        _showErrors = true;
        _error = problem;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.users.resetUserPassword(
        ResetUserPasswordRequest(username: widget.user.username, password: _pw.first.text, permanent: widget.permanent),
      );
      widget.onDone(
        widget.permanent
            ? 'Ustawiono hasło stałe.'
            : _pw.generated != null && _pw.first.text == _pw.generated
            ? 'Ustawiono hasło tymczasowe do przekazania: ${_pw.generated}'
            : 'Ustawiono hasło tymczasowe.',
      );
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = explain(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FormHeading(widget.permanent ? 'Nowe hasło stałe' : 'Nowe hasło tymczasowe'),
      ..._pw.widgets(context, _policy, () => setState(() {}), errors: _showErrors ? _pw.missing : const {}),
      if (_error != null) ...[const SizedBox(height: 14), AaError(_error!)],
      const SizedBox(height: 18),
      AaButtonBar(
        children: [
          AaButton(label: 'Ustaw hasło', busyLabel: 'Zapisywanie…', busy: _busy, onPressed: _busy ? null : _reset),
          AaButton(label: 'Anuluj', kind: AaButtonKind.secondary, onPressed: _busy ? null : widget.onCancel),
        ],
      ),
    ],
  );
}
