import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/directory.pb.dart';
import '../../gen/adminaxis/v1/role.pb.dart';
import '../../gen/adminaxis/v1/user.pb.dart';
import '../api.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/icons.dart';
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
      if (mounted) setState(() => _mode = res.settings.mode);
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
        ('Konta', () => _AccountsTab(api: widget.api, me: widget.me, onSessionExpired: widget.onSessionExpired)),
      if (_zero)
        (
          'Źródło kont',
          () => DirectorySection(
            api: widget.api,
            onSessionExpired: widget.onSessionExpired,
            onConfigured: (st) => setState(() => _mode = st.mode),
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
          KeyedSubtree(key: ValueKey(tabs[tab].$1), child: tabs[tab].$2()),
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
  const _AccountsTab({required this.api, required this.me, required this.onSessionExpired});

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

  void _select(String username) {
    setState(() => _selected = username);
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: AaField(label: 'Szukaj (login, nazwisko, stanowisko, rola)', controller: _search),
                ),
              ),
              const SizedBox(width: 12),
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
            ],
          ),
          const SizedBox(height: 16),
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

    final detail = sel == null
        ? null
        : _UserDetail(
            key: ValueKey(sel.username),
            api: widget.api,
            me: widget.me,
            user: sel,
            roles: _roles,
            onSessionExpired: widget.onSessionExpired,
            onUpdated: _updated,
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
              child:
                  detail ??
                  Panel(
                    title: 'Szczegóły',
                    child: Text('Wybierz osobę z listy, żeby zobaczyć jej dane i role.', style: AaText.body(p)),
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
    required this.onSessionExpired,
    required this.onUpdated,
    required this.onClose,
  });

  final Api api;
  final Me me;
  final User user;
  final List<Role>? roles;
  final VoidCallback onSessionExpired;
  final ValueChanged<User> onUpdated;
  final VoidCallback onClose;

  @override
  State<_UserDetail> createState() => _UserDetailState();
}

class _UserDetailState extends State<_UserDetail> {
  late Set<String> _chosen = {...widget.user.roles};
  bool _saving = false;
  String? _error, _ok;

  @override
  void didUpdateWidget(_UserDetail old) {
    super.didUpdateWidget(old);
    if (old.user != widget.user && !_saving) _chosen = {...widget.user.roles};
  }

  bool get _changed {
    final now = {...widget.user.roles};
    return now.length != _chosen.length || !now.containsAll(_chosen);
  }

  /// Why the caller may not give or take away role r (null: they may).
  /// The same rule as the server's (rbac.Access.MayGrant).
  String? _cannotGrant(Role r) {
    if (widget.me.user.accountZero) return null;
    if (r.name.toLowerCase() == 'aaadmin' || r.allPermissions) {
      return 'nadaje i odbiera tylko konto 0 (admin)';
    }
    if (!r.permissions.every(widget.me.may)) return 'ma uprawnienia, których nie masz';
    return null;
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

    return Panel(
      title: u.displayName.isEmpty ? u.username : u.displayName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pills.isNotEmpty) ...[Wrap(spacing: 6, runSpacing: 4, children: pills), const SizedBox(height: 14)],
          for (final (k, v) in rows)
            if (v.isNotEmpty) _Field(k, v),
          const SizedBox(height: 12),
          Text(
            'Role',
            style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
          ),
          const SizedBox(height: 8),
          ..._roles(p, mayEdit),
          if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
          if (_ok != null) ...[const SizedBox(height: 12), AaSuccess(_ok!)],
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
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
      ),
    );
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
        final why = _cannotGrant(r);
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
    final p = AaTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(label, style: AaText.label(p).copyWith(height: 1.6))),
          Expanded(child: SelectableText(value, style: AaText.value(p))),
        ],
      ),
    );
  }
}

String _date(DateTime d) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}
