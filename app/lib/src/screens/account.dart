import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:protobuf/well_known_types/google/protobuf/field_mask.pb.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';

import '../../gen/adminaxis/v1/auth.pb.dart';
import '../../gen/adminaxis/v1/change_request.pb.dart';
import '../../gen/adminaxis/v1/user.pb.dart';
import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/icons.dart';
import '../widgets/password_rules.dart';

/// "Moje konto": own data (WhoAmI), own mobile (UserService.UpdateMyProfile),
/// own password (AuthService.ChangePassword) and change requests for name,
/// surname and job title (ChangeRequestService). Sections the person has no
/// permission for are not shown; the server checks every call anyway.
class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.api,
    required this.me,
    required this.onMeChanged,
    required this.onSessionExpired,
    required this.onBack,
  });

  final Api api;
  final Me me;
  final ValueChanged<Me> onMeChanged;
  final VoidCallback onSessionExpired;
  final VoidCallback onBack;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Fresh data and permissions: an administrator may have changed them.
  Future<void> _refresh() async {
    try {
      final who = await widget.api.auth.whoAmI(WhoAmIRequest());
      widget.onMeChanged(Me.fromWhoAmI(who));
    } catch (e) {
      if (isUnauthenticated(e)) widget.onSessionExpired();
    }
  }

  /// Runs an API call; an expired session goes back to the login screen.
  Future<T?> _call<T>(Future<T> Function() f, void Function(String) onError, {bool passwordChange = false}) async {
    try {
      return await f();
    } catch (e) {
      if (isUnauthenticated(e) && !passwordChange) {
        widget.onSessionExpired();
      } else {
        onError(explain(e, passwordChange: passwordChange));
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final me = widget.me;
    final zero = me.user.accountZero;
    final side = sidePadding(context);

    final left = <Widget>[
      _DataPanel(me: me),
      if (!zero && me.may(Perm.selfEditMobile))
        _MobilePanel(me: me, call: _call, api: widget.api, onSaved: (u) => widget.onMeChanged(me.withUser(u))),
    ];
    final right = <Widget>[
      _PasswordPanel(me: me, api: widget.api, call: _call),
      if (!zero && me.may(Perm.selfRequestChanges))
        _RequestsPanel(me: me, api: widget.api, call: _call, onDecided: _refresh),
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, 24, side, 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AaIconButton(icon: LineIcon.back, tooltip: 'Menu główne', onPressed: widget.onBack),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AccentBar(),
                      const SizedBox(height: 8),
                      Semantics(header: true, child: Text('Moje konto', style: AaText.h1(p))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, box) {
                  if (box.maxWidth < 1000) {
                    return Column(children: _spaced([...left, ...right]));
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Column(children: _spaced(left))),
                      const SizedBox(width: 24),
                      Expanded(child: Column(children: _spaced(right))),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<Widget> _spaced(List<Widget> items) => [
    for (var i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(height: 24), items[i]],
  ];
}

typedef _Caller = Future<T?> Function<T>(Future<T> Function() f, void Function(String) onError, {bool passwordChange});

String _orDash(String s) => s.trim().isEmpty ? '—' : s;

String roleLabel(User u) {
  if (u.accountZero) return 'SuperAdmin (konto 0)';
  if (u.roles.isEmpty) return '—';
  return u.roles.join(', ');
}

class _DataPanel extends StatelessWidget {
  const _DataPanel({required this.me});

  final Me me;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final u = me.user;
    final rows = <(String, String)>[
      ('Login', u.username),
      if (u.accountZero) ('Nazwa', _orDash(u.displayName)),
      if (!u.accountZero) ...[
        ('Imię', _orDash(u.givenName)),
        ('Nazwisko', _orDash(u.surname)),
        ('Stanowisko', _orDash(u.title)),
        ('Dział', _orDash(u.department)),
        ('Firma', _orDash(u.company)),
        ('Komórka', _orDash(u.mobile)),
      ],
      ('E-mail', _orDash(u.email)),
      ('Role', roleLabel(u)),
    ];
    final hints = <String>[
      if (!u.accountZero && me.may(Perm.selfRequestChanges))
        'Zmianę imienia, nazwiska lub stanowiska zgłaszasz – zatwierdza ją uprawniona osoba.',
      if (!u.accountZero) 'Dział, firmę i e-mail ustawia osoba z uprawnieniem.',
      if (u.accountZero) 'Konto 0 (SuperAdmin) nie ma danych osobowych.',
    ];
    return Panel(
      title: 'Dane',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 130, child: Text(label, style: AaText.label(p).copyWith(height: 1.6))),
                  Expanded(child: SelectableText(value, style: AaText.value(p))),
                ],
              ),
            ),
          for (final h in hints) ...[const SizedBox(height: 6), Text(h, style: AaText.label(p).copyWith(height: 1.45))],
        ],
      ),
    );
  }
}

class _MobilePanel extends StatefulWidget {
  const _MobilePanel({required this.me, required this.api, required this.call, required this.onSaved});

  final Me me;
  final Api api;
  final _Caller call;
  final ValueChanged<User> onSaved;

  @override
  State<_MobilePanel> createState() => _MobilePanelState();
}

class _MobilePanelState extends State<_MobilePanel> {
  late final _mobile = TextEditingController(text: widget.me.user.mobile);
  String? _error, _ok;
  bool _busy = false;

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _mobile.text.trim();
    if (value == widget.me.user.mobile) {
      setState(() {
        _error = null;
        _ok = 'Bez zmian.';
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = _ok = null;
    });
    final res = await widget.call(
      () => widget.api.users.updateMyProfile(
        UpdateMyProfileRequest(
          user: User(mobile: value),
          updateMask: FieldMask(paths: ['mobile']),
        ),
      ),
      (msg) => _error = msg,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (res != null) {
      _mobile.text = res.user.mobile;
      _ok = 'Zapisano.';
      widget.onSaved(res.user);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Panel(
      title: 'Telefon komórkowy',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: AaField(
              label: 'Komórka',
              controller: _mobile,
              keyboardType: TextInputType.phone,
              maxLength: 32,
              onSubmitted: (_) => _save(),
            ),
          ),
          const SizedBox(height: 8),
          Text('Np. +48 600 100 200. Puste pole usuwa numer.', style: AaText.label(p)),
          if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
          if (_ok != null) ...[const SizedBox(height: 12), AaSuccess(_ok!)],
          const SizedBox(height: 18),
          AaButton(label: 'Zapisz', busyLabel: 'Zapisywanie…', busy: _busy, onPressed: _save),
        ],
      ),
    );
  }
}

class _PasswordPanel extends StatefulWidget {
  const _PasswordPanel({required this.me, required this.api, required this.call});

  final Me me;
  final Api api;
  final _Caller call;

  @override
  State<_PasswordPanel> createState() => _PasswordPanelState();
}

class _PasswordPanelState extends State<_PasswordPanel> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  GetPasswordPolicyResponse? _policy;
  String? _error, _ok;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (!widget.me.user.accountZero) {
      widget.api.auth.getPasswordPolicy(GetPasswordPolicyRequest()).then((p) {
        if (mounted) setState(() => _policy = p);
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (_busy) return;
    String? problem;
    if (_current.text.isEmpty || _new.text.isEmpty || _repeat.text.isEmpty) {
      problem = 'Wypełnij wszystkie trzy pola.';
    } else if (_new.text != _repeat.text) {
      problem = 'Nowe hasła się różnią.';
    }
    if (problem != null) {
      setState(() {
        _error = problem;
        _ok = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = _ok = null;
    });
    final res = await widget.call(
      () => widget.api.auth.changePassword(
        ChangePasswordRequest(
          username: widget.me.user.username,
          currentPassword: _current.text,
          newPassword: _new.text,
        ),
      ),
      (msg) => _error = msg,
      passwordChange: true,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (res != null) {
        _ok = 'Hasło zmienione. Bieżąca sesja działa dalej.';
        _current.clear();
        _new.clear();
        _repeat.clear();
        TextInput.finishAutofillContext();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    if (widget.me.user.accountZero) {
      return Panel(
        title: 'Hasło',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hasło konta 0 zmienia się na serwerze, poleceniem:', style: AaText.body(p)),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: p.field,
                border: Border.all(color: p.line),
                borderRadius: BorderRadius.circular(6),
              ),
              child: SelectableText(
                'sudo adminaxis ldap reset-admin-password',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: p.dark ? const Color(0xFF22D3EE) : const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Panel(
      title: 'Hasło',
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PasswordRules(policy: _policy),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AaField(
                    label: 'Obecne hasło',
                    controller: _current,
                    obscure: true,
                    autofillHints: const [AutofillHints.password],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AaField(
                    label: 'Nowe hasło',
                    controller: _new,
                    obscure: true,
                    autofillHints: const [AutofillHints.newPassword],
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 16),
                  AaField(
                    label: 'Powtórz nowe hasło',
                    controller: _repeat,
                    obscure: true,
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmitted: (_) => _change(),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
            if (_ok != null) ...[const SizedBox(height: 12), AaSuccess(_ok!)],
            const SizedBox(height: 18),
            AaButton(label: 'Zmień hasło', busyLabel: 'Zmienianie…', busy: _busy, onPressed: _change),
          ],
        ),
      ),
    );
  }
}

const _fieldNames = {'given_name': 'Imię', 'surname': 'Nazwisko', 'title': 'Stanowisko'};

class _RequestsPanel extends StatefulWidget {
  const _RequestsPanel({required this.me, required this.api, required this.call, required this.onDecided});

  final Me me;
  final Api api;
  final _Caller call;

  /// Called when a request turned out approved: the data may have changed.
  final VoidCallback onDecided;

  @override
  State<_RequestsPanel> createState() => _RequestsPanelState();
}

class _RequestsPanelState extends State<_RequestsPanel> {
  late final _given = TextEditingController(text: widget.me.user.givenName);
  late final _surname = TextEditingController(text: widget.me.user.surname);
  late final _title = TextEditingController(text: widget.me.user.title);
  final _comment = TextEditingController();
  List<ChangeRequest>? _list;
  String? _error, _ok, _listError;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_given, _surname, _title, _comment]) {
      c.dispose();
    }
    super.dispose();
  }

  /// After an approval the data changed: the form starts from the new values.
  @override
  void didUpdateWidget(_RequestsPanel old) {
    super.didUpdateWidget(old);
    final (a, b) = (old.me.user, widget.me.user);
    if (a.givenName != b.givenName || a.surname != b.surname || a.title != b.title) {
      _given.text = b.givenName;
      _surname.text = b.surname;
      _title.text = b.title;
    }
  }

  bool get _hasPending => _list?.any((r) => r.state == ChangeRequestState.CHANGE_REQUEST_STATE_PENDING) ?? false;

  Future<void> _load() async {
    final res = await widget.call(
      () => widget.api.requests.listChangeRequests(ListChangeRequestsRequest(mine: true)),
      (msg) => _listError = msg,
    );
    if (!mounted) return;
    setState(() {
      if (res != null) {
        final hadApproved = _list?.where((r) => r.state == ChangeRequestState.CHANGE_REQUEST_STATE_APPROVED).length;
        _list = [...res.changeRequests]..sort((a, b) => b.id.compareTo(a.id));
        _listError = null;
        final nowApproved = _list!.where((r) => r.state == ChangeRequestState.CHANGE_REQUEST_STATE_APPROVED).length;
        if (hadApproved != null && nowApproved != hadApproved) widget.onDecided();
      }
    });
  }

  Future<void> _send() async {
    final u = widget.me.user;
    final paths = <String>[
      if (_given.text.trim() != u.givenName) 'given_name',
      if (_surname.text.trim() != u.surname) 'surname',
      if (_title.text.trim() != u.title) 'title',
    ];
    if (paths.isEmpty) {
      setState(() {
        _error = 'Zmień co najmniej jedno pole.';
        _ok = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = _ok = null;
    });
    final res = await widget.call(
      () => widget.api.requests.createChangeRequest(
        CreateChangeRequestRequest(
          user: User(givenName: _given.text.trim(), surname: _surname.text.trim(), title: _title.text.trim()),
          updateMask: FieldMask(paths: paths),
          comment: _comment.text.trim(),
        ),
      ),
      (msg) => _error = msg,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (res != null) {
        _ok = 'Zgłoszenie wysłane. Zmiana nastąpi po zatwierdzeniu.';
        _comment.clear();
      }
    });
    if (res != null) await _load();
  }

  Future<void> _cancel(ChangeRequest r) async {
    setState(() => _error = _ok = null);
    final res = await widget.call(
      () => widget.api.requests.cancelChangeRequest(CancelChangeRequestRequest(id: r.id)),
      (msg) => _error = msg,
    );
    if (!mounted) return;
    if (res != null) {
      _ok = 'Zgłoszenie nr ${r.id} wycofane.';
      final u = widget.me.user;
      _given.text = u.givenName;
      _surname.text = u.surname;
      _title.text = u.title;
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final list = _list;
    return Panel(
      title: 'Zgłoszenia zmian',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (list != null && !_hasPending) ...[
            Text(
              'Zmień imię, nazwisko lub stanowisko. Zmiana wejdzie po zatwierdzeniu przez uprawnioną osobę.',
              style: AaText.body(p),
            ),
            const SizedBox(height: 18),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AaField(label: 'Imię', controller: _given, maxLength: 64),
                  const SizedBox(height: 16),
                  AaField(label: 'Nazwisko', controller: _surname, maxLength: 64),
                  const SizedBox(height: 16),
                  AaField(label: 'Stanowisko', controller: _title, maxLength: 128),
                  const SizedBox(height: 16),
                  AaField(
                    label: 'Komentarz dla zatwierdzającego (opcjonalnie)',
                    controller: _comment,
                    maxLength: 500,
                    onSubmitted: (_) => _send(),
                  ),
                ],
              ),
            ),
          ],
          if (_hasPending)
            Text(
              'Masz zgłoszenie czekające na decyzję. Żeby złożyć nowe, najpierw wycofaj obecne.',
              style: AaText.body(p),
            ),
          if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
          if (_ok != null) ...[const SizedBox(height: 12), AaSuccess(_ok!)],
          if (list != null && !_hasPending) ...[
            const SizedBox(height: 18),
            AaButton(label: 'Wyślij zgłoszenie', busyLabel: 'Wysyłanie…', busy: _busy, onPressed: _send),
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(child: Text('Moje zgłoszenia', style: AaText.label(p))),
              AaIconButton(icon: LineIcon.refresh, tooltip: 'Odśwież', onPressed: _load),
            ],
          ),
          const SizedBox(height: 4),
          if (_listError != null) AaError(_listError!),
          if (list != null && list.isEmpty) Text('Brak zgłoszeń.', style: AaText.body(p)),
          if (list != null)
            for (final r in list.take(10)) _RequestTile(request: r, onCancel: () => _cancel(r)),
        ],
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request, required this.onCancel});

  final ChangeRequest request;
  final VoidCallback onCancel;

  static String _date(Timestamp t) {
    final d = t.toDateTime().toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final r = request;
    final (label, color) = switch (r.state) {
      ChangeRequestState.CHANGE_REQUEST_STATE_PENDING => ('Czeka na decyzję', AaPalette.warning),
      ChangeRequestState.CHANGE_REQUEST_STATE_APPROVED => ('Zatwierdzone', p.success),
      ChangeRequestState.CHANGE_REQUEST_STATE_REJECTED => ('Odrzucone', AaPalette.err),
      ChangeRequestState.CHANGE_REQUEST_STATE_CANCELLED => ('Wycofane', p.muted),
      _ => ('Nieznany stan', p.muted),
    };
    final small = AaText.label(p).copyWith(height: 1.45);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Nr ${r.id}', style: AaText.value(p).copyWith(fontWeight: FontWeight.w600)),
              if (r.hasCreateTime()) Text(_date(r.createTime), style: small),
              StatusPill(text: label, color: color),
            ],
          ),
          const SizedBox(height: 8),
          for (final c in r.changes)
            Text.rich(
              TextSpan(
                style: AaText.body(p),
                children: [
                  TextSpan(
                    text: '${_fieldNames[c.field_1] ?? c.field_1}: ',
                    style: TextStyle(color: p.muted),
                  ),
                  TextSpan(text: _orDash(c.oldValue)),
                  // Sora has no arrow glyph: drawn instead.
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: LineIconView(LineIcon.forward, size: 14, color: p.acc),
                    ),
                  ),
                  TextSpan(text: _orDash(c.newValue)),
                ],
              ),
            ),
          if (r.comment.isNotEmpty) ...[const SizedBox(height: 6), Text('Komentarz: ${r.comment}', style: small)],
          if (r.decidedBy.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              [
                'Decyzja: ${r.decidedBy}',
                if (r.hasDecideTime()) _date(r.decideTime),
                if (r.decisionComment.isNotEmpty) '„${r.decisionComment}”',
              ].join(' · '),
              style: small,
            ),
          ],
          if (r.state == ChangeRequestState.CHANGE_REQUEST_STATE_PENDING) ...[
            const SizedBox(height: 12),
            AaButton(label: 'Wycofaj', kind: AaButtonKind.secondary, compact: true, onPressed: onCancel),
          ],
        ],
      ),
    );
  }
}
