import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/directory.pb.dart';
import '../api.dart';
import '../file_pick.dart';
import '../theme.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/icons.dart';
import 'login_pattern.dart';

/// Tab "Źródło kont" of "Użytkownicy", for SuperAdmin (account 0): where the
/// accounts come from. Not configured: choose the built-in directory or
/// Active Directory (the mode is chosen once). Active Directory: the
/// connection, tested before it is saved (ConfigureDirectory with
/// validate_only), and its state later.
class DirectorySection extends StatefulWidget {
  const DirectorySection({super.key, required this.api, required this.onSessionExpired, required this.onConfigured});

  final Api api;
  final VoidCallback onSessionExpired;

  /// Called after a mode was saved.
  final ValueChanged<DirectorySettings> onConfigured;

  @override
  State<DirectorySection> createState() => _DirectorySectionState();
}

enum _View { overview, adForm }

class _DirectorySectionState extends State<DirectorySection> {
  DirectorySettings? _settings;
  DirectoryCheck? _check;
  String? _loadError;
  bool _loading = true;
  _View _view = _View.overview;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final res = await widget.api.directory.getDirectorySettings(GetDirectorySettingsRequest(checkConnection: true));
      if (!mounted) return;
      setState(() {
        _settings = res.settings;
        _check = res.hasCheck_2() ? res.check_2 : null;
        _loading = false;
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _loadError = explain(e);
        _loading = false;
      });
    }
  }

  void _patternSaved(DirectorySettings st) {
    setState(() => _settings = st);
    widget.onConfigured(st);
  }

  void _saved(ConfigureDirectoryResponse res) {
    setState(() {
      _settings = res.settings;
      _check = res.hasCheck_2() ? res.check_2 : null;
      _view = _View.overview;
    });
    widget.onConfigured(res.settings);
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final st = _settings;
    Widget body;
    if (_loading && st == null) {
      body = Text('Wczytywanie…', style: AaText.body(p));
    } else if (st == null) {
      body = AaError(_loadError ?? 'Nie udało się wczytać ustawień.');
    } else if (_view == _View.adForm) {
      final editing = st.mode == DirectoryMode.DIRECTORY_MODE_ACTIVE_DIRECTORY;
      body = _AdForm(
        api: widget.api,
        saved: editing ? st.activeDirectory : null,
        pattern: st.loginPattern,
        emailPattern: st.emailPattern,
        availableRoles: st.availableRoles,
        onSessionExpired: widget.onSessionExpired,
        onSaved: _saved,
        onCancel: () => setState(() => _view = _View.overview),
      );
    } else {
      body = switch (st.mode) {
        DirectoryMode.DIRECTORY_MODE_UNSPECIFIED => _SourceChoice(
          api: widget.api,
          onSessionExpired: widget.onSessionExpired,
          onChooseAd: () => setState(() => _view = _View.adForm),
          onSaved: _saved,
        ),
        DirectoryMode.DIRECTORY_MODE_ACTIVE_DIRECTORY => Column(
          children: [
            _AdOverview(
              settings: st,
              check: _check,
              checking: _loading,
              onRecheck: _load,
              onEdit: () => setState(() => _view = _View.adForm),
            ),
            const SizedBox(height: 24),
            _patternPanel(st),
            const SizedBox(height: 24),
            _emailPanel(st),
          ],
        ),
        DirectoryMode.DIRECTORY_MODE_INTERNAL => Column(
          children: [
            Panel(
              title: 'Źródło kont',
              child: Text(
                'Konta są w wbudowanym katalogu AdminAxis (tryb 1). Lista kont, zakładanie i role: zakładka „Konta”.',
                style: AaText.body(p),
              ),
            ),
            const SizedBox(height: 24),
            _patternPanel(st),
            const SizedBox(height: 24),
            _emailPanel(st),
          ],
        ),
        _ => Panel(
          title: 'Źródło kont',
          child: Text('Tryb ${st.mode.value} – ten panel go jeszcze nie obsługuje.', style: AaText.body(p)),
        ),
      };
    }

    return body;
  }

  Widget _emailPanel(DirectorySettings st) => EmailPatternPanel(
    key: ValueKey(st.emailPattern.writeToJson()),
    api: widget.api,
    settings: st,
    onSessionExpired: widget.onSessionExpired,
    onSaved: _patternSaved,
  );

  Widget _patternPanel(DirectorySettings st) => LoginPatternPanel(
    key: ValueKey(st.loginPattern.writeToJson()),
    api: widget.api,
    settings: st,
    onSessionExpired: widget.onSessionExpired,
    onSaved: _patternSaved,
  );
}

/// First configuration: where do the accounts come from?
class _SourceChoice extends StatefulWidget {
  const _SourceChoice({
    required this.api,
    required this.onSessionExpired,
    required this.onChooseAd,
    required this.onSaved,
  });

  final Api api;
  final VoidCallback onSessionExpired;
  final VoidCallback onChooseAd;
  final ValueChanged<ConfigureDirectoryResponse> onSaved;

  @override
  State<_SourceChoice> createState() => _SourceChoiceState();
}

class _SourceChoiceState extends State<_SourceChoice> {
  bool _confirmInternal = false;
  bool _busy = false;
  String? _error;

  Future<void> _chooseInternal() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await widget.api.directory.configureDirectory(
        ConfigureDirectoryRequest(internal: InternalDirectory()),
      );
      widget.onSaved(res);
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) {
        setState(() {
          _busy = false;
          _error = explain(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final options = [
      _Option(
        title: 'Active Directory',
        text:
            'Ludzie logują się kontami z domeny Windows. AdminAxis łączy się z kontrolerem domeny przez LDAPS '
            '(albo, gdy kontroler nie ma certyfikatu, przez LDAP bez szyfrowania) i widzi tylko wskazaną gałąź (OU).',
        action: AaButton(label: 'Podłącz Active Directory', onPressed: widget.onChooseAd),
      ),
      _Option(
        title: 'Wbudowany katalog',
        text: 'Konta zakłada się w AdminAxis (katalog OpenLDAP na tym serwerze). Dla firm bez domeny Windows.',
        action: _confirmInternal
            ? Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  AaButton(label: 'Potwierdzam', busyLabel: 'Zapisywanie…', busy: _busy, onPressed: _chooseInternal),
                  AaButton(
                    label: 'Anuluj',
                    kind: AaButtonKind.secondary,
                    onPressed: _busy ? null : () => setState(() => _confirmInternal = false),
                  ),
                ],
              )
            : AaButton(
                label: 'Wybierz',
                kind: AaButtonKind.secondary,
                onPressed: () => setState(() => _confirmInternal = true),
              ),
        note: _confirmInternal ? 'Na pewno? Tego wyboru nie da się później zmienić bez migracji.' : null,
      ),
    ];
    return Panel(
      title: 'Źródło kont',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skąd mają pochodzić konta osób, które logują się do AdminAxis? Wybiera się raz; późniejsza zmiana '
            'to osobna migracja. Konto 0 (admin) działa zawsze, niezależnie od wyboru.',
            style: AaText.body(p),
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth < 760) {
                return Column(children: [options[0], const SizedBox(height: 16), options[1]]);
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: options[0]),
                    const SizedBox(width: 16),
                    Expanded(child: options[1]),
                  ],
                ),
              );
            },
          ),
          if (_error != null) ...[const SizedBox(height: 16), AaError(_error!)],
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.title, required this.text, required this.action, this.note});

  final String title;
  final String text;
  final Widget action;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AaText.h2(p)),
          const SizedBox(height: 10),
          Text(text, style: AaText.body(p)),
          const SizedBox(height: 20),
          if (note != null) ...[
            Text(note!, style: AaText.body(p).copyWith(color: AaPalette.warning)),
            const SizedBox(height: 12),
          ],
          action,
        ],
      ),
    );
  }
}

/// Active Directory configured: the saved connection and a live test.
class _AdOverview extends StatelessWidget {
  const _AdOverview({
    required this.settings,
    required this.check,
    required this.checking,
    required this.onRecheck,
    required this.onEdit,
  });

  final DirectorySettings settings;
  final DirectoryCheck? check;
  final bool checking;
  final VoidCallback onRecheck;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final ad = settings.activeDirectory;
    final rows = <(String, String)>[
      ('Tryb', 'Active Directory'),
      ('Kontroler', ad.address),
      ('Połączenie', ad.plainLdap ? 'LDAP – bez szyfrowania' : 'LDAPS – szyfrowane'),
      if (!ad.plainLdap) ('Nazwa w certyfikacie', ad.serverName),
      ('Gałąź startowa', ad.baseDn),
      ('Konto serwisowe', ad.bindUser),
      if (!ad.plainLdap) ('Certyfikat CA', ad.caCertPem.isEmpty ? 'zaufane CA systemu' : 'zapisany w AdminAxis'),
      if (settings.hasConfigureTime()) ('Ustawiono', _date(settings.configureTime.toDateTime().toLocal())),
    ];
    final connection = Panel(
      title: 'Połączenie z Active Directory',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (k, v) in rows) _Row(k, v),
          if (ad.plainLdap) ...[const SizedBox(height: 10), const PlainLdapWarning()],
          const SizedBox(height: 14),
          AaButton(label: 'Zmień ustawienia', kind: AaButtonKind.secondary, onPressed: onEdit),
        ],
      ),
    );
    final state = Panel(
      title: 'Stan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(checking ? 'Sprawdzanie połączenia…' : 'Wynik ostatniego testu', style: AaText.label(p)),
              ),
              AaIconButton(icon: LineIcon.refresh, tooltip: 'Sprawdź ponownie', onPressed: onRecheck),
            ],
          ),
          const SizedBox(height: 6),
          if (check != null) CheckView(check: check!, availableRoles: settings.availableRoles, plainLdap: ad.plainLdap),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 1000
          ? Column(children: [connection, const SizedBox(height: 24), state])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: connection),
                const SizedBox(width: 24),
                Expanded(child: state),
              ],
            ),
    );
  }
}

/// What plain LDAP means, shown with the connection settings.
class PlainLdapWarning extends StatelessWidget {
  const PlainLdapWarning({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: LineIconView(LineIcon.warning, size: 20, color: AaPalette.warning),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Połączenie bez szyfrowania: hasło konta serwisowego i hasła osób przy logowaniu idą przez sieć jawnym '
            'tekstem. Domena nie przyjmuje też przez nie haseł – zakładanie kont, reset i zmiana hasła w AdminAxis '
            'nie działają. Zalecane: certyfikat na kontrolerze i LDAPS.',
            style: AaText.body(p).copyWith(color: AaPalette.warning),
          ),
        ),
      ],
    );
  }
}

String _date(DateTime d, {bool seconds = false}) {
  String two(int v) => v.toString().padLeft(2, '0');
  final s = seconds ? ':${two(d.second)}' : '';
  return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}$s';
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AaInfoRow(label: label, value: value.isEmpty ? '—' : value, labelWidth: 200);
  }
}

/// What a test of Active Directory found (same facts as the CLI prints).
class CheckView extends StatelessWidget {
  const CheckView({
    super.key,
    required this.check,
    required this.availableRoles,
    this.showContact = true,
    this.plainLdap = false,
  });

  /// The connection is plain LDAP: AD sets no passwords over it.
  final bool plainLdap;

  final DirectoryCheck check;
  final List<String> availableRoles;

  /// Show when the saved settings last worked (not for a test of a form).
  final bool showContact;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final contact = _Fact(
      'Ostatnie udane połączenie',
      Text(
        check.hasLastContactTime()
            ? _date(check.lastContactTime.toDateTime().toLocal(), seconds: true)
            : 'brak od uruchomienia serwera',
        style: AaText.value(p),
      ),
    );
    if (check.error.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AaError(explainMessage('active directory test failed: ${check.error}')),
          if (showContact) ...[const SizedBox(height: 12), contact],
        ],
      );
    }
    bool has(List<String> xs, String x) => xs.any((g) => g.toLowerCase() == x.toLowerCase());
    final withRole = [
      for (final g in check.roleGroups)
        if (has(availableRoles, g)) g,
    ];
    final undefined = [
      for (final g in check.roleGroups)
        if (!has(availableRoles, g)) g,
    ];
    final missing = [
      for (final r in availableRoles)
        if (!has(check.roleGroups, r)) r,
    ];
    final ok = TextStyle(color: p.success);
    const warn = TextStyle(color: AaPalette.warning);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Fact('Połączenie', Text('działa', style: AaText.value(p).merge(ok))),
        if (showContact) contact,
        _Fact('Kont w gałęzi startowej', Text('${check.userCount}', style: AaText.value(p))),
        _Fact(
          'Zapis kont',
          check.writable && plainLdap
              ? Text(
                  'częściowo – zmiany danych, wyłączanie, usuwanie i role. Zakładanie kont i hasła wymagają LDAPS.',
                  style: AaText.value(p).merge(warn),
                )
              : check.writable
              ? Text('tak – zakładanie, zmiany, hasła, wyłączanie', style: AaText.value(p).merge(ok))
              : Text(
                  'nie – AdminAxis tylko czyta katalog. Żeby zakładać i zmieniać konta, uruchom na kontrolerze '
                  'skrypt delegacji uprawnień ad-delegation.ps1 (katalog scripts w repozytorium AdminAxis).',
                  style: AaText.value(p).merge(warn),
                ),
        ),
        _Fact('Grupy ról w AD', Text(withRole.isEmpty ? '—' : withRole.join(', '), style: AaText.value(p))),
        for (final r in missing)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              'Rola $r nie ma grupy w gałęzi startowej – utwórz w AD grupę $r i dodaj do niej osoby.',
              style: AaText.body(p).merge(warn),
            ),
          ),
        if (undefined.isNotEmpty)
          Text(
            'Grupy ${undefined.join(', ')} mają przedrostek AA, ale w AdminAxis nie ma takich ról – nic nie dają.',
            style: AaText.label(p),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 200, child: Text(label, style: AaText.label(p).copyWith(height: 1.6))),
          Expanded(child: value),
        ],
      ),
    );
  }
}

/// The Active Directory connection form: test first, then save.
class _AdForm extends StatefulWidget {
  const _AdForm({
    required this.api,
    required this.saved,
    required this.pattern,
    required this.emailPattern,
    required this.availableRoles,
    required this.onSessionExpired,
    required this.onSaved,
    required this.onCancel,
  });

  final Api api;

  /// The login pattern in force (set together with the first connection).
  final LoginPattern pattern;

  /// How e-mail addresses are made (set together with the first connection).
  final EmailPattern emailPattern;

  /// The saved connection when changing it; null the first time.
  final ActiveDirectory? saved;
  final List<String> availableRoles;
  final VoidCallback onSessionExpired;
  final ValueChanged<ConfigureDirectoryResponse> onSaved;
  final VoidCallback onCancel;

  @override
  State<_AdForm> createState() => _AdFormState();
}

class _AdFormState extends State<_AdForm> {
  late final _address = TextEditingController(text: widget.saved?.address ?? '');
  late final _serverName = TextEditingController(text: widget.saved?.serverName ?? '');
  late final _bindUser = TextEditingController(text: widget.saved?.bindUser ?? '');
  final _password = TextEditingController();
  late final _baseDn = TextEditingController(text: widget.saved?.baseDn ?? '');
  String? _caName, _caPem;
  late bool _plain = widget.saved?.plainLdap ?? false;
  DirectoryCheck? _check;
  String? _checkedFor; // the values the last successful test used
  String? _error;
  bool _testing = false, _saving = false;
  late LoginPattern _pattern = normalizedPattern(widget.pattern);
  late EmailPattern _email = widget.emailPattern;

  bool get _editing => widget.saved != null;

  @override
  void initState() {
    super.initState();
    for (final c in [_address, _serverName, _bindUser, _password, _baseDn]) {
      c.addListener(_changed);
    }
  }

  @override
  void dispose() {
    for (final c in [_address, _serverName, _bindUser, _password, _baseDn]) {
      c.dispose();
    }
    super.dispose();
  }

  void _changed() {
    if (_checkedFor != null && _checkedFor != _values) setState(() {});
  }

  String get _values => [
    _address.text,
    _serverName.text,
    _bindUser.text,
    _password.text,
    _baseDn.text,
    _caPem ?? '',
    '$_plain',
  ].join('\u0000');

  ConfigureDirectoryRequest _request({required bool validateOnly}) => ConfigureDirectoryRequest(
    activeDirectory: ActiveDirectory(
      address: _address.text.trim(),
      serverName: _serverName.text.trim(),
      bindUser: _bindUser.text.trim(),
      bindPassword: _password.text,
      baseDn: _baseDn.text.trim(),
      caCertPem: _plain ? '' : _caPem ?? '',
      plainLdap: _plain,
    ),
    validateOnly: validateOnly,
  );

  /// Switches LDAP / LDAPS; a default port typed in the address follows.
  void _setPlain(bool v) {
    final (from, to) = v ? (':636', ':389') : (':389', ':636');
    final a = _address.text.trim();
    setState(() {
      _plain = v;
      if (a.endsWith(from)) _address.text = a.substring(0, a.length - from.length) + to;
    });
  }

  Future<void> _pickCa() async {
    final f = await pickFile(accept: '.cer,.crt,.pem,.der');
    if (f == null || !mounted) return;
    setState(() {
      _caName = f.name;
      _caPem = certificatePem(f.bytes);
    });
  }

  Future<void> _test() async {
    final values = _values;
    setState(() {
      _testing = true;
      _error = null;
      _check = null;
    });
    try {
      final res = await widget.api.directory.configureDirectory(_request(validateOnly: true));
      if (!mounted) return;
      setState(() {
        _testing = false;
        _check = res.check_2;
        _checkedFor = values;
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _testing = false;
        _checkedFor = null;
        _error = explain(e);
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final res = await widget.api.directory.configureDirectory(_request(validateOnly: false));
      if (!_editing && !samePattern(_pattern, widget.pattern)) {
        try {
          final up = await widget.api.directory.updateLoginPattern(UpdateLoginPatternRequest(loginPattern: _pattern));
          res.settings = up.settings;
        } catch (e) {
          // The connection is saved; the pattern can be set in Źródło kont.
          if (isUnauthenticated(e)) return widget.onSessionExpired();
        }
      }
      if (!_editing && _email.writeToJson() != widget.emailPattern.writeToJson()) {
        try {
          final up = await widget.api.directory.updateEmailPattern(UpdateEmailPatternRequest(emailPattern: _email));
          res.settings = up.settings;
        } catch (e) {
          if (isUnauthenticated(e)) return widget.onSessionExpired();
        }
      }
      widget.onSaved(res);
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
    final tested = _checkedFor != null && _checkedFor == _values && _check != null;
    Widget step(String n, String title) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        '$n. $title',
        style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
      ),
    );
    const fieldWidth = BoxConstraints(maxWidth: 420);

    final form = Panel(
      title: _editing ? 'Zmiana połączenia z Active Directory' : 'Podłączenie Active Directory',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          step('1', 'Kontroler domeny'),
          ConstrainedBox(
            constraints: fieldWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AaField(
                  label: 'Adres',
                  controller: _address,
                  autofocus: !_editing,
                  help: _plain
                      ? 'nazwa DNS kontrolera, np. DC01.firma.lan, albo IP; port domyślnie 389 (LDAP)'
                      : 'nazwa DNS kontrolera, np. DC01.firma.lan (zalecane) albo IP; port domyślnie 636 (LDAPS)',
                ),
                if (!_plain) ...[
                  const SizedBox(height: 16),
                  AaField(
                    label: 'Nazwa w certyfikacie (opcjonalnie)',
                    controller: _serverName,
                    help: 'potrzebna tylko, gdy adres to IP – wtedy nazwa z certyfikatu kontrolera, np. DC01.firma.lan',
                  ),
                ],
                const SizedBox(height: 16),
                AaCheck(
                  value: _plain,
                  label: 'Kontroler nie ma certyfikatu – połącz bez szyfrowania (LDAP)',
                  onChanged: _testing || _saving ? null : _setPlain,
                ),
              ],
            ),
          ),
          if (_plain) ...[const SizedBox(height: 14), const PlainLdapWarning()],
          if (!_plain) ...[
            const SizedBox(height: 20),
            step('2', 'Certyfikat urzędu certyfikacji (CA)'),
            Text(
              'Plik certyfikatu CA, które wystawiło certyfikat kontrolera. Na kontrolerze z usługą certyfikatów '
              '(PowerShell jako administrator): certutil -ca.cert C:\\firma-ca.cer',
              style: AaText.body(p).copyWith(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AaButton(label: 'Wybierz plik', kind: AaButtonKind.secondary, compact: true, onPressed: _pickCa),
                Text(
                  _caName ??
                      (_editing && widget.saved!.caCertPem.isNotEmpty
                          ? 'bez zmian – zostaje zapisany certyfikat'
                          : 'nie wybrano pliku'),
                  style: AaText.body(p).copyWith(color: _caName == null ? p.muted : p.body),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          step(_plain ? '2' : '3', 'Konto serwisowe'),
          ConstrainedBox(
            constraints: fieldWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AaField(
                  label: 'Login',
                  controller: _bindUser,
                  help:
                      'np. svc-adminaxis – domenę AdminAxis bierze z gałęzi startowej; zwykłe konto domenowe wystarczy',
                ),
                const SizedBox(height: 16),
                AaField(
                  label: 'Hasło',
                  controller: _password,
                  obscure: true,
                  autofillHints: const [],
                  help: _editing ? 'puste pole – zostaje zapisane hasło' : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          step(_plain ? '3' : '4', 'Gałąź startowa'),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: AaField(
              label: 'Jednostka organizacyjna (DN)',
              controller: _baseDn,
              help: 'np. OU=Biuro,OU=Firma,DC=firma,DC=lan – AdminAxis widzi tylko konta i grupy w niej i niżej',
            ),
          ),
          if (!_editing) ...[
            const SizedBox(height: 20),
            step(_plain ? '4' : '5', 'Wzorzec loginów nowych kont'),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: LoginPatternEditor(
                api: widget.api,
                initial: widget.pattern,
                enabled: !_saving,
                onChanged: (v) => _pattern = v,
              ),
            ),
            const SizedBox(height: 20),
            step(_plain ? '5' : '6', 'Adresy e-mail nowych kont'),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: EmailPatternEditor(
                initial: widget.emailPattern,
                defaultDomain: [
                  for (final part in _baseDn.text.split(','))
                    if (part.trim().toUpperCase().startsWith('DC=')) part.trim().substring(3).toLowerCase(),
                ].join('.'),
                enabled: !_saving,
                onChanged: (v) => _email = v,
              ),
            ),
          ],
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              AaButton(
                label: 'Sprawdź połączenie',
                busyLabel: 'Sprawdzanie…',
                busy: _testing,
                kind: tested ? AaButtonKind.secondary : AaButtonKind.primary,
                onPressed: _saving ? null : _test,
              ),
              AaButton(
                label: 'Anuluj',
                kind: AaButtonKind.secondary,
                onPressed: _testing || _saving ? null : widget.onCancel,
              ),
            ],
          ),
          if (_error != null) ...[const SizedBox(height: 16), AaError(_error!)],
        ],
      ),
    );

    final result = Panel(
      title: 'Wynik testu',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_check == null)
            Text(
              'Najpierw sprawdź połączenie. Test łączy się z kontrolerem, loguje kontem serwisowym i czyta gałąź '
              'startową – niczego nie zapisuje.',
              style: AaText.body(p),
            ),
          if (_check != null) ...[
            CheckView(check: _check!, availableRoles: widget.availableRoles, showContact: false, plainLdap: _plain),
            if (!tested) ...[
              const SizedBox(height: 10),
              Text(
                'Dane w formularzu zmieniły się od testu – sprawdź ponownie.',
                style: AaText.body(p).copyWith(color: AaPalette.warning),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              _editing
                  ? 'Zapis zmienia ustawienia połączenia. Serwer sprawdzi je jeszcze raz.'
                  : 'Zapis wybiera tryb 2 (konto 0 + Active Directory) – raz na stałe. Konto 0 (admin) działa dalej.',
              style: AaText.body(p),
            ),
            const SizedBox(height: 14),
            AaButton(
              label: _editing ? 'Zapisz zmiany' : 'Zapisz i włącz',
              busyLabel: 'Zapisywanie…',
              busy: _saving,
              onPressed: tested && !_testing ? _save : null,
            ),
          ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 1000
          ? Column(children: [form, const SizedBox(height: 24), result])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: form),
                const SizedBox(width: 24),
                Expanded(flex: 2, child: result),
              ],
            ),
    );
  }
}
