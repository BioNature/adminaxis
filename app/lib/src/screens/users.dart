import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/directory.pb.dart';
import '../../gen/adminaxis/v1/password_reset.pb.dart';
import '../../gen/adminaxis/v1/role.pb.dart';
import '../../gen/adminaxis/v1/user.pb.dart';
import '../accounts_util.dart';
import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/motion.dart';
import '../widgets/brand.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/icons.dart';
import 'account_forms.dart';
import 'directory.dart';

/// "Użytkownicy": the accounts with their roles (users.view; roles are
/// changed with users.set_roles) and, for account 0, where the accounts come
/// from ("Źródło kont").
class UsersScreen extends StatefulWidget {
  const UsersScreen({
    super.key,
    required this.api,
    required this.me,
    required this.onSessionExpired,
    required this.onBack,
  });

  final Api api;
  final Me me;
  final VoidCallback onSessionExpired;
  final VoidCallback onBack;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  DirectoryMode? _mode;
  DirectorySettings? _settings;
  String? _error;
  int _tab = 0;

  bool get _zero => widget.me.user.accountZero;

  @override
  void initState() {
    super.initState();
    _loadMode();
  }

  Future<void> _loadMode() async {
    try {
      final res = await widget.api.directory.getDirectorySettings(GetDirectorySettingsRequest());
      if (mounted) {
        setState(() {
          _mode = res.settings.mode;
          _settings = res.settings;
        });
      }
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) setState(() => _error = explain(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final side = sidePadding(context);
    final mode = _mode;
    final configured = mode != null && mode != DirectoryMode.DIRECTORY_MODE_UNSPECIFIED;
    final tabs = <(String, Widget Function())>[
      if (configured && (_zero || widget.me.may(Perm.usersView)))
        (
          'Konta',
          () => _AccountsTab(
            api: widget.api,
            me: widget.me,
            mode: mode,
            emailPattern: _settings?.emailPattern,
            onSessionExpired: widget.onSessionExpired,
          ),
        ),
      if (_zero)
        (
          'Źródło kont',
          () => DirectorySection(
            api: widget.api,
            onSessionExpired: widget.onSessionExpired,
            onConfigured: (st) => setState(() {
              _mode = st.mode;
              _settings = st;
            }),
          ),
        ),
    ];
    final tab = tabs.isEmpty ? 0 : _tab.clamp(0, tabs.length - 1);

    Widget body;
    if (_error != null) {
      body = AaError(_error!);
    } else if (mode == null) {
      body = Text('Wczytywanie…', style: AaText.body(p));
    } else if (tabs.isEmpty) {
      body = Panel(
        title: 'Konta',
        child: Text(
          configured
              ? 'Nie masz uprawnienia do przeglądania kont.'
              : 'Baza użytkowników nie jest jeszcze wybrana. Wybiera ją konto 0 (admin).',
          style: AaText.body(p),
        ),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tabs.length > 1) ...[
            AaTabs(tabs: [for (final t in tabs) t.$1], selected: tab, onSelect: (i) => setState(() => _tab = i)),
            const SizedBox(height: 24),
          ],
          PanelSwitcher(
            child: KeyedSubtree(key: ValueKey(tabs[tab].$1), child: tabs[tab].$2()),
          ),
        ],
      );
    }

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
                      Semantics(header: true, child: Text('Użytkownicy', style: AaText.h1(p))),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              body,
            ],
          ),
        ),
      ),
    );
  }
}

/// The list of accounts and, for the chosen one, its details and roles.
class _AccountsTab extends StatefulWidget {
  const _AccountsTab({
    required this.api,
    required this.me,
    required this.mode,
    required this.emailPattern,
    required this.onSessionExpired,
  });

  /// The directory mode: accounts can be changed here only in the internal
  /// directory and in Active Directory.
  final DirectoryMode mode;

  /// How e-mail addresses of new accounts are made (null: not known).
  final EmailPattern? emailPattern;

  final Api api;
  final Me me;
  final VoidCallback onSessionExpired;

  @override
  State<_AccountsTab> createState() => _AccountsTabState();
}

class _AccountsTabState extends State<_AccountsTab> {
  List<User> _users = const [];
  List<Role>? _roles; // null: roles.view missing or not loaded
  bool _loading = true, _unavailable = false;
  String? _error;
  String? _selected; // username
  bool _creating = false;
  String? _notice; // after creating or deleting an account
  final _search = TextEditingController();
  final _detailKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final users = await widget.api.users.listUsers(ListUsersRequest());
      List<Role>? roles;
      if (widget.me.user.accountZero || widget.me.may(Perm.rolesView)) {
        roles = (await widget.api.roles.listRoles(ListRolesRequest())).roles;
      }
      if (!mounted) return;
      setState(() {
        _users = users.users;
        _unavailable = users.directoryUnavailable;
        _roles = roles;
        _loading = false;
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = explain(e);
      });
    }
  }

  void _updated(User u) {
    setState(() {
      _users = [for (final x in _users) x.username == u.username ? u : x];
    });
  }

  bool get _managedHere =>
      widget.mode == DirectoryMode.DIRECTORY_MODE_INTERNAL ||
      widget.mode == DirectoryMode.DIRECTORY_MODE_ACTIVE_DIRECTORY;

  bool get _mayCreate => _managedHere && (widget.me.user.accountZero || widget.me.may(Perm.usersCreate));

  void _created(User u, String note) {
    setState(() {
      _users = [..._users, u]
        ..sort((a, b) {
          if (a.accountZero != b.accountZero) return a.accountZero ? -1 : 1;
          return a.username.compareTo(b.username);
        });
      _creating = false;
      _selected = u.username;
      _notice = note;
    });
  }

  void _deleted(String username) {
    setState(() {
      _users = [
        for (final x in _users)
          if (x.username != username) x,
      ];
      _selected = null;
      _notice = 'Usunięto konto $username.';
    });
  }

  void _startCreating() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _creating = true;
      _selected = null;
      _notice = null;
    });
    _showDetail();
  }

  void _select(String username) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _selected = username;
      _creating = false;
      _notice = null;
    });
    _showDetail();
  }

  void _showDetail() {
    // Narrow screens show the details above the list: bring them into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _detailKey.currentContext;
      if (c != null && c.mounted) {
        Scrollable.ensureVisible(
          c,
          duration: const Duration(milliseconds: 250),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
      }
    });
  }

  List<User> get _visible {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) return _users;
    bool hit(String s) => s.toLowerCase().contains(q);
    return [
      for (final u in _users)
        if (hit(u.username) ||
            hit(u.displayName) ||
            hit(u.email) ||
            hit(u.title) ||
            hit(u.department) ||
            u.roles.any(hit))
          u,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final visible = _visible;
    final sel = _users.where((u) => u.username == _selected).firstOrNull;

    final list = Panel(
      title: 'Lista kont',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final search = AaField(label: 'Szukaj (login, nazwisko, stanowisko, rola)', controller: _search);
              // Next to the field the button starts with the cut, tucked
              // under the field's; at the start of a line it is straight.
              List<Widget> actions({required bool afterField}) => [
                if (_mayCreate) ...[
                  if (afterField)
                    Transform.translate(
                      offset: const Offset(-14, 0),
                      child: AaButton(
                        label: 'Nowe konto',
                        leadingCut: true,
                        onPressed: _creating ? null : _startCreating,
                      ),
                    )
                  else
                    AaButton(label: 'Nowe konto', onPressed: _creating ? null : _startCreating),
                  SizedBox(width: afterField ? 0 : 8),
                ],
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: AaIconButton(
                    icon: LineIcon.refresh,
                    tooltip: 'Odśwież listę',
                    onPressed: () {
                      if (!_loading) _load();
                    },
                  ),
                ),
              ];
              // Narrow: the search gets its own line above the buttons.
              if (box.maxWidth < 520) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    search,
                    const SizedBox(height: 12),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: actions(afterField: false)),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: search),
                  ),
                  SizedBox(width: _mayCreate ? AaButton.gapFor(false) : 12),
                  ...actions(afterField: true),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          if (_notice != null) ...[SelectionArea(child: AaSuccess(_notice!)), const SizedBox(height: 12)],
          if (_unavailable) ...[
            const AaError('Katalog użytkowników nie odpowiada – na liście jest tylko konto 0. Sprawdź „Źródło kont”.'),
            const SizedBox(height: 12),
          ],
          if (_error != null) AaError(_error!),
          if (_loading && _users.isEmpty) Text('Wczytywanie…', style: AaText.body(p)),
          if (!_loading || _users.isNotEmpty) ...[
            const _HeaderRow(),
            for (final u in visible)
              _UserRow(user: u, selected: u.username == _selected, onTap: () => _select(u.username)),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.line)),
              ),
              child: Text(
                _search.text.trim().isEmpty
                    ? 'Kont: ${_users.length}'
                    : 'Znaleziono: ${visible.length} z ${_users.length}',
                style: AaText.label(p),
              ),
            ),
          ],
        ],
      ),
    );

    final detail = _creating
        ? NewUserPanel(
            api: widget.api,
            me: widget.me,
            roles: _roles,
            activeDirectory: widget.mode == DirectoryMode.DIRECTORY_MODE_ACTIVE_DIRECTORY,
            emailDomain: widget.emailPattern?.scheme == EmailScheme.EMAIL_SCHEME_LOGIN_AT_DOMAIN
                ? widget.emailPattern!.domain
                : null,
            onSessionExpired: widget.onSessionExpired,
            onCreated: _created,
            onCancel: () => setState(() => _creating = false),
          )
        : sel == null
        ? null
        : _UserDetail(
            key: ValueKey(sel.username),
            api: widget.api,
            me: widget.me,
            user: sel,
            roles: _roles,
            managedHere: _managedHere,
            onSessionExpired: widget.onSessionExpired,
            onUpdated: _updated,
            onDeleted: _deleted,
            onClose: () => setState(() => _selected = null),
          );

    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 1000) {
          // Narrow: the chosen account above the list.
          return Column(
            children: [
              if (detail != null) ...[KeyedSubtree(key: _detailKey, child: detail), const SizedBox(height: 24)],
              list,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: list),
            const SizedBox(width: 24),
            Expanded(
              flex: 2,
              child: PanelSwitcher(
                child: KeyedSubtree(
                  key: ValueKey(_creating ? '+new' : sel?.username ?? ''),
                  child:
                      detail ??
                      Panel(
                        title: 'Szczegóły',
                        child: Text('Wybierz osobę z listy, żeby zobaczyć jej dane i role.', style: AaText.body(p)),
                      ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Column names over the list; the same widths as _UserRow. On narrow
/// rows (one column) there are none.
class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final style = AaText.label(p).copyWith(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.4);
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth - 24 < _UserRow.wide) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
          child: Row(
            children: [
              Expanded(flex: 4, child: Text('Osoba', style: style)),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: Text('Stanowisko · dział', style: style)),
              const SizedBox(width: 12),
              Expanded(flex: 3, child: Text('Role', style: style)),
            ],
          ),
        );
      },
    );
  }
}

/// States worth seeing at a glance, as pills.
List<Widget> _statePills(User u, AaPalette p) => [
  if (u.accountZero) StatusPill(text: 'konto 0', color: p.acc),
  if (u.disabled) const StatusPill(text: 'wyłączone', color: AaPalette.err),
  if (u.passwordMustChange) const StatusPill(text: 'hasło tymczasowe', color: AaPalette.warning),
  if (!u.accountZero && u.roles.isEmpty) StatusPill(text: 'bez roli – nie zaloguje się', color: p.muted),
];

class _UserRow extends StatefulWidget {
  const _UserRow({required this.user, required this.selected, required this.onTap});

  /// Narrower rows show one column.
  static const double wide = 560;

  final User user;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_UserRow> createState() => _UserRowState();
}

class _UserRowState extends State<_UserRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final u = widget.user;
    final roles = u.accountZero ? ['SuperAdmin'] : u.roles;
    final job = [u.title, u.department].where((s) => s.isNotEmpty).join(' · ');
    final bg = widget.selected
        ? p.acc.withValues(alpha: 0.14)
        : _hover
        ? p.acc.withValues(alpha: 0.06)
        : null;
    return Semantics(
      button: true,
      selected: widget.selected,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: bg,
              border: Border(top: BorderSide(color: p.line)),
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final who = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u.displayName.isEmpty ? u.username : u.displayName,
                      style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
                    ),
                    const SizedBox(height: 2),
                    Text(u.username, style: AaText.label(p)),
                    if (_statePills(u, p).isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 4, children: _statePills(u, p)),
                    ],
                  ],
                );
                final roleWrap = Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final r in roles) StatusPill(text: r, color: p.acc),
                    if (roles.isEmpty) Text('—', style: AaText.label(p)),
                  ],
                );
                if (box.maxWidth < _UserRow.wide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [who, const SizedBox(height: 8), roleWrap],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: who),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: Text(job.isEmpty ? '' : job, style: AaText.body(p))),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: roleWrap),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// One account: its details and its roles.
class _UserDetail extends StatefulWidget {
  const _UserDetail({
    super.key,
    required this.api,
    required this.me,
    required this.user,
    required this.roles,
    required this.managedHere,
    required this.onSessionExpired,
    required this.onUpdated,
    required this.onDeleted,
    required this.onClose,
  });

  final Api api;
  final Me me;
  final User user;
  final List<Role>? roles;
  final bool managedHere;
  final VoidCallback onSessionExpired;
  final ValueChanged<User> onUpdated;
  final ValueChanged<String> onDeleted;
  final VoidCallback onClose;

  @override
  State<_UserDetail> createState() => _UserDetailState();
}

class _UserDetailState extends State<_UserDetail> {
  late Set<String> _chosen = {...widget.user.roles};
  bool _saving = false;
  String? _error, _ok;
  _Action _action = _Action.none;

  /// Outgoing mail is set up, so links can be sent (null: not known yet).
  bool? _mailReady;

  @override
  void initState() {
    super.initState();
    widget.api.passwordReset.getPasswordResetOptions(GetPasswordResetOptionsRequest()).then((o) {
      if (mounted) setState(() => _mailReady = o.emailAvailable);
    }, onError: (_) {});
  }

  @override
  void didUpdateWidget(_UserDetail old) {
    super.didUpdateWidget(old);
    if (old.user != widget.user && !_saving) _chosen = {...widget.user.roles};
  }

  bool get _changed {
    final now = {...widget.user.roles};
    return now.length != _chosen.length || !now.containsAll(_chosen);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = _ok = null;
    });
    try {
      final res = await widget.api.users.updateUserRoles(
        UpdateUserRolesRequest(username: widget.user.username, roles: _chosen.toList()..sort()),
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _chosen = {...res.user.roles};
        _ok = 'Zapisano role.';
      });
      widget.onUpdated(res.user);
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = explain(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final u = widget.user;
    final rows = <(String, String)>[
      ('Login', u.username),
      ('Imię i nazwisko', u.displayName),
      ('E-mail', u.email),
      ('Komórka', u.mobile),
      ('Stanowisko', u.title),
      ('Dział', u.department),
      ('Firma', u.company),
      if (u.hasCreateTime()) ('Utworzono', _date(u.createTime.toDateTime().toLocal())),
    ];
    final pills = _statePills(u, p);
    final mayEdit = widget.me.user.accountZero || widget.me.may(Perm.usersSetRoles);
    final editing = _action == _Action.edit;

    return Panel(
      title: u.displayName.isEmpty ? u.username : u.displayName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pills.isNotEmpty) ...[Wrap(spacing: 6, runSpacing: 4, children: pills), const SizedBox(height: 14)],
          if (editing)
            EditUserForm(
              api: widget.api,
              user: u,
              onSessionExpired: widget.onSessionExpired,
              onSaved: (nu) {
                setState(() {
                  _action = _Action.none;
                  _error = null;
                  _ok = 'Zapisano dane.';
                });
                widget.onUpdated(nu);
              },
              onCancel: () => setState(() => _action = _Action.none),
            )
          else
            for (final (k, v) in rows)
              if (v.isNotEmpty) _Field(k, v),
          const SizedBox(height: 12),
          Text(
            'Role',
            style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
          ),
          const SizedBox(height: 8),
          ..._roles(p, mayEdit),
          ..._accountActions(p),
          if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
          if (_ok != null) ...[const SizedBox(height: 12), SelectionArea(child: AaSuccess(_ok!))],
          if (_action == _Action.none) ...[
            const SizedBox(height: 16),
            AaButtonBar(
              children: [
                if (mayEdit && !u.accountZero && widget.roles != null)
                  AaButton(
                    label: 'Zapisz role',
                    busyLabel: 'Zapisywanie…',
                    busy: _saving,
                    onPressed: _changed && !_saving ? _save : null,
                  ),
                AaButton(label: 'Zamknij', kind: AaButtonKind.secondary, onPressed: widget.onClose),
              ],
            ),
          ],
        ],
      ),
    );
  }

  bool _may(String perm) => widget.me.user.accountZero || widget.me.may(perm);

  /// Change data, temporary password, disable or enable, delete: what the
  /// person logged in may do to this account (the server checks it again).
  List<Widget> _accountActions(AaPalette p) {
    final u = widget.user;
    if (!widget.managedHere || u.accountZero) return const [];
    final edit = _may(Perm.usersEdit), reset = _may(Perm.usersResetPassword);
    final disable = _may(Perm.usersDisable), delete = _may(Perm.usersDelete);
    if (!edit && !reset && !disable && !delete) return const [];
    final whyData = cannotChange(widget.me, u, selfAllowed: true);
    final why = cannotChange(widget.me, u);
    final busy = _saving || _action != _Action.none;
    final whyNoLink = switch (_mailReady) {
      false => 'link do hasła: poczta wychodząca nie jest ustawiona (konto 0, kafelek Poczta)',
      _ when u.email.isEmpty => 'link do hasła: konto nie ma adresu e-mail',
      _ when u.disabled => 'link do hasła: konto jest wyłączone',
      _ => null,
    };

    void start(_Action a) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _action = a;
        _error = _ok = null;
      });
    }

    final out = <Widget>[
      const SizedBox(height: 20),
      Text(
        'Konto',
        style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
      ),
      const SizedBox(height: 10),
      AaButtonBar(
        runSpacing: 10,
        children: [
          if (edit)
            AaButton(
              label: 'Zmień dane',
              kind: AaButtonKind.secondary,
              compact: true,
              onPressed: busy || whyData != null ? null : () => start(_Action.edit),
            ),
          if (reset)
            AaButton(
              label: 'Wyślij link do hasła',
              kind: AaButtonKind.secondary,
              compact: true,
              onPressed: busy || why != null || whyNoLink != null ? null : () => start(_Action.link),
            ),
          if (reset)
            AaButton(
              label: 'Hasło stałe',
              kind: AaButtonKind.secondary,
              compact: true,
              onPressed: busy || why != null ? null : () => start(_Action.permanent),
            ),
          if (disable)
            AaButton(
              label: u.disabled ? 'Włącz' : 'Wyłącz',
              kind: AaButtonKind.secondary,
              compact: true,
              onPressed: busy || why != null ? null : () => u.disabled ? _setDisabled(false) : start(_Action.disable),
            ),
          if (delete)
            AaButton(
              label: 'Usuń',
              kind: AaButtonKind.secondary,
              compact: true,
              onPressed: busy || why != null || !u.disabled ? null : () => start(_Action.delete),
            ),
        ],
      ),
    ];
    final notes = [
      if (why != null && (reset || disable || delete || (edit && whyData != null))) whyData ?? why,
      if (why == null && reset && whyNoLink != null) whyNoLink,
      if (why == null && delete && !u.disabled) 'usunąć można tylko wyłączone konto',
    ];
    if (notes.isNotEmpty) {
      out.add(const SizedBox(height: 8));
      out.add(Text(notes.join(' · '), style: AaText.label(p)));
    }
    switch (_action) {
      case _Action.link:
        out.add(const SizedBox(height: 12));
        out.add(
          _Confirm(
            text:
                'Wysłać na adres ${u.email} link do ustawienia nowego hasła? Link działa raz, przez godzinę; '
                'wcześniej wysłany link przestanie działać. Obecne hasło działa, dopóki osoba nie ustawi nowego.',
            label: 'Wyślij link',
            busy: _saving,
            onConfirm: _sendLink,
            onCancel: () => setState(() => _action = _Action.none),
          ),
        );
      case _Action.permanent:
        out.add(const SizedBox(height: 12));
        out.add(
          ResetPasswordForm(
            key: ValueKey(_action),
            permanent: true,
            api: widget.api,
            user: u,
            onSessionExpired: widget.onSessionExpired,
            onDone: (note) {
              setState(() {
                _action = _Action.none;
                _ok = note;
              });
              _refresh();
            },
            onCancel: () => setState(() => _action = _Action.none),
          ),
        );
      case _Action.disable:
        out.add(const SizedBox(height: 12));
        out.add(
          _Confirm(
            text:
                'Wyłączyć konto ${u.username}? Ta osoba nie zaloguje się ani do AdminAxis, ani do domeny. '
                'Konto można potem włączyć z powrotem.',
            label: 'Wyłącz konto',
            busy: _saving,
            onConfirm: () => _setDisabled(true),
            onCancel: () => setState(() => _action = _Action.none),
          ),
        );
      case _Action.delete:
        out.add(const SizedBox(height: 12));
        out.add(
          _Confirm(
            text: 'Usunąć konto ${u.username} z katalogu? Tego nie da się cofnąć.',
            label: 'Usuń na stałe',
            danger: true,
            busy: _saving,
            onConfirm: _delete,
            onCancel: () => setState(() => _action = _Action.none),
          ),
        );
      case _Action.none || _Action.edit:
        break;
    }
    return out;
  }

  Future<void> _run(Future<void> Function() call) async {
    setState(() {
      _saving = true;
      _error = _ok = null;
    });
    try {
      await call();
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = explain(e);
      });
    }
  }

  Future<void> _setDisabled(bool disabled) => _run(() async {
    final name = widget.user.username;
    final u = disabled
        ? (await widget.api.users.disableUser(DisableUserRequest(username: name))).user
        : (await widget.api.users.enableUser(EnableUserRequest(username: name))).user;
    if (!mounted) return;
    setState(() {
      _saving = false;
      _action = _Action.none;
      _ok = disabled ? 'Wyłączono konto.' : 'Włączono konto.';
    });
    widget.onUpdated(u);
  });

  Future<void> _sendLink() => _run(() async {
    final res = await widget.api.passwordReset.sendPasswordResetLink(
      SendPasswordResetLinkRequest(username: widget.user.username),
    );
    if (!mounted) return;
    final until = res.expireTime.toDateTime().toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    setState(() {
      _saving = false;
      _action = _Action.none;
      _ok = 'Wysłano link na adres ${res.email} (ważny do ${two(until.hour)}:${two(until.minute)}).';
    });
  });

  Future<void> _delete() => _run(() async {
    final name = widget.user.username;
    await widget.api.users.deleteUser(DeleteUserRequest(username: name));
    widget.onDeleted(name);
  });

  /// Reads the account again (e.g. "hasło tymczasowe" after a reset).
  Future<void> _refresh() async {
    try {
      final res = await widget.api.users.getUser(GetUserRequest(username: widget.user.username));
      if (mounted) widget.onUpdated(res.user);
    } catch (_) {}
  }

  List<Widget> _roles(AaPalette p, bool mayEdit) {
    final u = widget.user;
    if (u.accountZero) {
      return [
        Text('SuperAdmin – konto 0 ma zawsze wszystkie uprawnienia; jego ról się nie zmienia.', style: AaText.body(p)),
      ];
    }
    final roles = widget.roles;
    final out = <Widget>[];
    if (roles == null || !mayEdit) {
      out.add(
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final r in u.roles) StatusPill(text: r, color: p.acc),
            if (u.roles.isEmpty) Text('brak – ta osoba nie zaloguje się do AdminAxis', style: AaText.body(p)),
          ],
        ),
      );
      if (mayEdit && roles == null) {
        out.add(const SizedBox(height: 8));
        out.add(Text('Do zmiany ról potrzebne jest też uprawnienie „Przeglądanie ról”.', style: AaText.label(p)));
      }
    } else {
      for (final r in roles.where((r) => r.name != 'SuperAdmin')) {
        final why = cannotGrant(widget.me, r);
        final has = _chosen.contains(r.name);
        final notes = [
          if (r.description.isNotEmpty) r.description,
          if (r.groupState == RoleGroupState.ROLE_GROUP_STATE_MISSING) 'w AD nie ma grupy ${r.name} – rola nic nie da',
          ?why,
        ];
        out.add(
          AaCheck(
            value: has,
            label: r.name,
            note: notes.isEmpty ? null : notes.join(' · '),
            onChanged: why != null || _saving
                ? null
                : (v) => setState(() {
                    _ok = null;
                    v ? _chosen.add(r.name) : _chosen.remove(r.name);
                  }),
          ),
        );
      }
      if (_chosen.isEmpty) {
        out.add(const SizedBox(height: 6));
        out.add(
          Text(
            'Bez żadnej roli ta osoba nie zaloguje się do AdminAxis.',
            style: AaText.body(p).copyWith(color: AaPalette.warning),
          ),
        );
      }
    }
    if (u.undefinedRoleGroups.isNotEmpty) {
      out.add(const SizedBox(height: 8));
      out.add(
        Text(
          'Grupy ${u.undefinedRoleGroups.join(', ')} mają przedrostek AA, ale w AdminAxis nie ma takich ról – nic nie dają '
          '(zmiana ról ich nie rusza).',
          style: AaText.label(p),
        ),
      );
    }
    return out;
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AaInfoRow(label: label, value: value, labelWidth: 140, gap: 8);
  }
}

String _date(DateTime d) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}

enum _Action { none, edit, link, permanent, disable, delete }

/// A question before an operation: the text, the confirming button and
/// "Anuluj".
class _Confirm extends StatelessWidget {
  const _Confirm({
    required this.text,
    required this.label,
    required this.busy,
    required this.onConfirm,
    required this.onCancel,
    this.danger = false,
  });

  final String text, label;
  final bool busy, danger;
  final VoidCallback onConfirm, onCancel;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final color = danger ? AaPalette.err : AaPalette.warning;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: AaText.body(p)),
          const SizedBox(height: 12),
          AaButtonBar(
            runSpacing: 10,
            children: [
              AaButton(
                label: label,

                compact: true,
                busy: busy,
                busyLabel: 'Chwileczkę…',
                onPressed: busy ? null : onConfirm,
              ),
              AaButton(label: 'Anuluj', kind: AaButtonKind.secondary, compact: true, onPressed: busy ? null : onCancel),
            ],
          ),
        ],
      ),
    );
  }
}
