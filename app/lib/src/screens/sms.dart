import 'package:fixnum/fixnum.dart';
import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/sms.pb.dart';

import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';

import '../api.dart';
import '../file_pick.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/icons.dart';
import '../widgets/motion.dart';

/// Limits from the server (backend/internal/sms); the server checks them.
const _maxMessage = 480;
const _maxRecipients = 30;

/// "SMS": sending (sms.send), the history (sms.history) and, for account 0,
/// the initialization: script, gateway, test message with a code.
class SmsScreen extends StatefulWidget {
  const SmsScreen({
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
  State<SmsScreen> createState() => _SmsScreenState();
}

class _SmsScreenState extends State<SmsScreen> {
  GetSmsStatusResponse? _status;
  String? _error;
  int _tab = 0;

  bool get _zero => widget.me.user.accountZero;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final st = await widget.api.sms.getSmsStatus(GetSmsStatusRequest());
      if (mounted) setState(() => _status = st);
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) setState(() => _error = explain(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final side = sidePadding(context);
    final st = _status;
    final tabs = <(String, Widget Function())>[
      if (_zero || widget.me.may(Perm.smsSend))
        (
          'Wyślij',
          () => _SendTab(api: widget.api, active: st!.active, zero: _zero, onSessionExpired: widget.onSessionExpired),
        ),
      if (_zero || widget.me.may(Perm.smsHistory))
        ('Historia', () => _HistoryTab(api: widget.api, onSessionExpired: widget.onSessionExpired)),
      if (_zero)
        (
          'Inicjalizacja',
          () => _SetupTab(api: widget.api, status: st!, onSessionExpired: widget.onSessionExpired, onChanged: _load),
        ),
    ];
    // Before the module works, account 0 starts on the initialization.
    final first = (_zero && st != null && !st.active && !_touched) ? tabs.length - 1 : 0;
    final tab = (_touched ? _tab : first).clamp(0, tabs.length - 1);

    Widget body;
    if (_error != null) {
      body = AaError(_error!);
    } else if (st == null) {
      body = Text('Wczytywanie…', style: AaText.body(p));
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tabs.length > 1) ...[
            AaTabs(
              tabs: [for (final t in tabs) t.$1],
              selected: tab,
              onSelect: (i) => setState(() {
                _tab = i;
                _touched = true;
              }),
            ),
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
                      Semantics(header: true, child: Text('SMS', style: AaText.h1(p))),
                    ],
                  ),
                  const SizedBox(width: 16),
                  if (st != null)
                    st.active
                        ? StatusPill(text: 'Aktywny', color: p.success)
                        : const StatusPill(text: 'Niezainicjalizowany', color: AaPalette.warning),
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

  bool _touched = false;
}

String _date(Timestamp t, {bool time = true}) {
  final d = t.toDateTime().toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  final day = '${two(d.day)}.${two(d.month)}.${d.year}';
  return time ? '$day ${two(d.hour)}:${two(d.minute)}' : day;
}

String _hour(Timestamp t) {
  final d = t.toDateTime().toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.hour)}:${two(d.minute)}';
}

/// Label and value in one line.
class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: Text(label, style: AaText.label(p).copyWith(height: 1.6))),
          Expanded(child: SelectableText(value, style: AaText.value(p))),
        ],
      ),
    );
  }
}

/// Two panels side by side on wide screens, one under the other on narrow.
Widget _twoPanels(Widget a, Widget b) => LayoutBuilder(
  builder: (context, box) => box.maxWidth < 1000
      ? Column(children: [a, const SizedBox(height: 24), b])
      : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: a),
            const SizedBox(width: 24),
            Expanded(child: b),
          ],
        ),
);

// --- sending ---------------------------------------------------------------------

class _SendTab extends StatefulWidget {
  const _SendTab({required this.api, required this.active, required this.zero, required this.onSessionExpired});

  final Api api;
  final bool active;
  final bool zero;
  final VoidCallback onSessionExpired;

  @override
  State<_SendTab> createState() => _SendTabState();
}

class _SendTabState extends State<_SendTab> {
  List<SmsContact> _contacts = const [];
  bool _loading = true;
  String? _loadError;
  final _chosen = <String>{}; // usernames
  final _search = TextEditingController();
  final _numbers = TextEditingController();
  final _message = TextEditingController();
  bool _busy = false;
  bool _tried = false;
  String? _error;
  SentSms? _result;

  @override
  void initState() {
    super.initState();
    if (widget.active) _loadContacts();
  }

  @override
  void dispose() {
    _search.dispose();
    _numbers.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _loadContacts() async {
    try {
      final res = await widget.api.sms.listSmsContacts(ListSmsContactsRequest());
      final list = [...res.contacts]
        ..sort(
          (a, b) => (a.displayName.isEmpty ? a.username : a.displayName).toLowerCase().compareTo(
            (b.displayName.isEmpty ? b.username : b.displayName).toLowerCase(),
          ),
        );
      if (mounted) {
        setState(() {
          _contacts = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) {
        setState(() {
          _loadError = explain(e);
          _loading = false;
        });
      }
    }
  }

  /// Typed numbers: separated by commas, semicolons or new lines.
  List<String> get _typed => [
    for (final n in _numbers.text.split(RegExp(r'[,;\n]')))
      if (n.trim().isNotEmpty) n.trim(),
  ];

  int get _count => _chosen.length + _typed.length;

  Future<void> _send() async {
    setState(() {
      _tried = true;
      _error = null;
      _result = null;
    });
    if (_message.text.trim().isEmpty || _count == 0) {
      setState(() => _error = 'Wypełnij pola obowiązkowe.');
      return;
    }
    setState(() => _busy = true);
    try {
      final res = await widget.api.sms.sendSms(
        SendSmsRequest(
          message: _message.text,
          recipients: [
            for (final u in _chosen) SmsRecipient(username: u),
            for (final n in _typed) SmsRecipient(phone: n),
          ],
        ),
      );
      final sms = res.sms;
      final allSent = sms.deliveries.every((d) => d.sent);
      setState(() {
        _result = sms;
        _tried = false;
        if (allSent) {
          _message.clear();
          _numbers.clear();
          _chosen.clear();
        }
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      setState(() => _error = explain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    if (!widget.active) {
      return Panel(
        title: 'Wysyłanie',
        child: Text(
          widget.zero
              ? 'Moduł SMS nie jest jeszcze zainicjalizowany. Zrób to w zakładce „Inicjalizacja”.'
              : 'Moduł SMS nie jest jeszcze zainicjalizowany. Inicjalizuje go konto 0 (admin).',
          style: AaText.body(p),
        ),
      );
    }
    final q = _search.text.trim().toLowerCase();
    final shown = [
      for (final c in _contacts)
        if (q.isEmpty ||
            c.displayName.toLowerCase().contains(q) ||
            c.username.toLowerCase().contains(q) ||
            c.mobile.contains(q))
          c,
    ];
    final recipients = Panel(
      title: 'Odbiorcy',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loading)
            Text('Wczytywanie osób…', style: AaText.body(p))
          else if (_loadError != null)
            AaError(_loadError!)
          else if (_contacts.isEmpty)
            Text('Nikt w katalogu nie ma wpisanego numeru komórki.', style: AaText.body(p))
          else ...[
            AaField(label: 'Szukaj osoby', controller: _search, hint: 'imię, nazwisko, login lub numer'),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in shown)
                    AaCheck(
                      value: _chosen.contains(c.username),
                      label: c.displayName.isEmpty ? c.username : c.displayName,
                      note: '${c.username} · ${c.mobile}',
                      onChanged: (v) => setState(() => v ? _chosen.add(c.username) : _chosen.remove(c.username)),
                    ),
                  if (shown.isEmpty) Text('Nikogo nie znaleziono.', style: AaText.label(p)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          AaTextArea(
            label: 'Inne numery',
            controller: _numbers,
            lines: 2,
            onChanged: (_) => setState(() {}),
            hint: '+48 600 100 200, 500 100 200',
            help: 'Oddziel numery przecinkami albo w osobnych liniach.',
          ),
        ],
      ),
    );

    final text = _message.text;
    final unicode = text.runes.any((r) => r > 127);
    final len = text.runes.length;
    final perPart = unicode ? (len > 70 ? 67 : 70) : (len > 160 ? 153 : 160);
    final parts = len == 0 ? 0 : (len / perPart).ceil();
    final r = _result;
    final message = Panel(
      title: 'Wiadomość',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AaTextArea(
            label: 'Treść *',
            controller: _message,
            lines: 6,
            maxLength: _maxMessage,
            error: _tried && text.trim().isEmpty,
            onChanged: (_) => setState(() {}),
            help:
                'Znaków: $len/$_maxMessage · SMS-ów: $parts'
                '${unicode ? ' (polskie znaki: 70 znaków w jednym SMS-ie)' : ''}',
          ),
          const SizedBox(height: 14),
          Text(
            _count == 0
                ? 'Nie wybrano odbiorców.'
                : 'Odbiorców: $_count${_count > _maxRecipients ? ' – najwyżej $_maxRecipients naraz' : ''}',
            style: AaText.body(p).copyWith(color: _tried && _count == 0 ? AaPalette.err : null),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: AaButton(label: 'Wyślij SMS', busy: _busy, busyLabel: 'Wysyłanie…', onPressed: _busy ? null : _send),
          ),
          if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
          if (r != null) ...[const SizedBox(height: 16), _ResultView(sms: r)],
        ],
      ),
    );
    return _twoPanels(recipients, message);
  }
}

/// The result of one message: how many were sent and why the others not.
class _ResultView extends StatelessWidget {
  const _ResultView({required this.sms});

  final SentSms sms;

  @override
  Widget build(BuildContext context) {
    final sent = sms.deliveries.where((d) => d.sent).length;
    final all = sms.deliveries.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sent == all)
          AaSuccess(all == 1 ? 'Wiadomość wysłana.' : 'Wysłano wszystkie wiadomości ($all).')
        else
          AaError('Wysłano $sent z $all. Nie wysłano:'),
        for (final d in sms.deliveries)
          if (!d.sent) AaError('• ${_who(d)} – ${d.error}'),
      ],
    );
  }
}

String _who(SmsDelivery d) =>
    d.username.isEmpty ? d.phone : '${d.displayName.isEmpty ? d.username : d.displayName} (${d.phone})';

// --- history -----------------------------------------------------------------------

class _HistoryTab extends StatefulWidget {
  const _HistoryTab({required this.api, required this.onSessionExpired});

  final Api api;
  final VoidCallback onSessionExpired;

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> {
  final _messages = <SentSms>[];
  Int64 _next = Int64.ZERO;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.api.sms.listSentSms(
        ListSentSmsRequest(pageSize: 30, beforeId: reset ? Int64.ZERO : _next),
      );
      if (!mounted) return;
      setState(() {
        if (reset) _messages.clear();
        _messages.addAll(res.messages);
        _next = res.nextBeforeId;
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) setState(() => _error = explain(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Panel(
      title: 'Wysłane wiadomości',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Najnowsze na górze.', style: AaText.label(p))),
              AaIconButton(icon: LineIcon.refresh, tooltip: 'Odśwież', onPressed: () => _load(reset: true)),
            ],
          ),
          const SizedBox(height: 8),
          if (_error != null) AaError(_error!),
          if (_messages.isEmpty && !_loading && _error == null)
            Text('Nie wysłano jeszcze żadnego SMS-a.', style: AaText.body(p)),
          for (final m in _messages) _HistoryEntry(sms: m),
          if (_loading)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Wczytywanie…', style: AaText.body(p)),
            ),
          if (!_loading && _next != Int64.ZERO) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: AaButton(
                label: 'Pokaż starsze',
                kind: AaButtonKind.secondary,
                compact: true,
                onPressed: () => _load(reset: false),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HistoryEntry extends StatelessWidget {
  const _HistoryEntry({required this.sms});

  final SentSms sms;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final sent = sms.deliveries.where((d) => d.sent).length;
    final all = sms.deliveries.length;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(_date(sms.sendTime), style: AaText.value(p).copyWith(fontWeight: FontWeight.w600)),
              Text(sms.sender, style: AaText.label(p)),
              StatusPill(
                text: 'wysłano $sent z $all',
                color: sent == all ? p.success : (sent == 0 ? AaPalette.err : AaPalette.warning),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SelectableText(sms.message, style: AaText.body(p)),
          const SizedBox(height: 8),
          for (final d in sms.deliveries)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: d.sent
                        ? LineIconView(LineIcon.check, size: 16, color: p.success)
                        : const LineIconView(LineIcon.close, size: 16, color: AaPalette.err),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      d.sent ? _who(d) : '${_who(d)} – ${d.error}',
                      style: AaText.label(p).copyWith(color: d.sent ? null : AaPalette.err),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// --- initialization (account 0) -----------------------------------------------

class _SetupTab extends StatefulWidget {
  const _SetupTab({required this.api, required this.status, required this.onSessionExpired, required this.onChanged});

  final Api api;
  final GetSmsStatusResponse status;
  final VoidCallback onSessionExpired;

  /// Reloads the status after a change.
  final Future<void> Function() onChanged;

  @override
  State<_SetupTab> createState() => _SetupTabState();
}

class _SetupTabState extends State<_SetupTab> {
  final _address = TextEditingController();
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();
  PickedFile? _script;
  bool _keepScript = false, _keepPassword = false;
  bool _busy = false, _tried = false;
  String? _error, _notice;
  bool _editing = false;

  SmsGateway? get _active => widget.status.hasGateway() ? widget.status.gateway : null;

  @override
  void initState() {
    super.initState();
    final a = _active;
    if (a != null) {
      _address.text = a.address;
      _login.text = a.login;
      _keepScript = true;
      _keepPassword = a.passwordSet;
    }
  }

  @override
  void dispose() {
    for (final c in [_address, _login, _password, _phone, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final f = await pickFile(accept: '.py');
    if (f != null) {
      setState(() {
        _script = f;
        _keepScript = false;
      });
    }
  }

  Future<void> _start() async {
    setState(() {
      _tried = true;
      _error = null;
      _notice = null;
    });
    if (_address.text.trim().isEmpty || _phone.text.trim().isEmpty || (!_keepScript && _script == null)) {
      setState(() => _error = 'Wypełnij pola obowiązkowe.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.api.sms.startSmsSetup(
        StartSmsSetupRequest(
          script: _keepScript ? null : _script!.bytes,
          scriptName: _keepScript ? null : _script!.name,
          keepScript: _keepScript,
          address: _address.text.trim(),
          login: _login.text.trim(),
          password: _keepPassword ? null : _password.text,
          keepPassword: _keepPassword,
          testPhone: _phone.text.trim(),
        ),
      );
      _password.clear();
      _code.clear();
      setState(() {
        _tried = false;
        _editing = false;
      });
      await widget.onChanged();
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      setState(() => _error = explain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    setState(() {
      _error = null;
      _notice = null;
    });
    if (_code.text.trim().isEmpty) {
      setState(() => _error = 'Wpisz kod z SMS-a.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.api.sms.confirmSmsSetup(ConfirmSmsSetupRequest(code: _code.text.trim()));
      _code.clear();
      setState(() => _notice = 'Kod prawidłowy – moduł SMS jest aktywny.');
      await widget.onChanged();
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      _code.clear();
      setState(() => _error = explain(e));
      await widget.onChanged(); // attempts left, or the setup was dropped
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    setState(() => _busy = true);
    try {
      await widget.api.sms.cancelSmsSetup(CancelSmsSetupRequest());
      setState(() {
        _error = null;
        _notice = 'Inicjalizacja przerwana.';
      });
      await widget.onChanged();
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      setState(() => _error = explain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final active = _active;
    final pending = widget.status.hasPending() ? widget.status.pending : null;
    final messages = [
      if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
      if (_notice != null) ...[const SizedBox(height: 12), AaSuccess(_notice!)],
    ];

    if (pending != null) {
      final g = pending.gateway;
      return Panel(
        title: 'Potwierdzenie kodem',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Skrypt wysłał SMS z 6-cyfrowym kodem na numer ${pending.testPhone}. '
              'Wpisz kod z wiadomości – dopiero wtedy moduł zacznie działać z nowym ustawieniem'
              '${active != null ? ' (do tego czasu działa dotychczasowe)' : ''}.',
              style: AaText.body(p),
            ),
            const SizedBox(height: 12),
            _Row('Bramka', g.address),
            _Row('Skrypt', g.scriptName),
            _Row('Kod ważny do', _hour(pending.expireTime)),
            _Row('Pozostało prób', '${pending.attemptsLeft}'),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 260,
                child: AaField(
                  label: 'Kod z SMS-a',
                  controller: _code,
                  autofocus: true,
                  maxLength: 9,
                  keyboardType: TextInputType.number,
                  onSubmitted: (_) => _confirm(),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                AaButton(
                  label: 'Potwierdź',
                  busy: _busy,
                  busyLabel: 'Sprawdzanie…',
                  onPressed: _busy ? null : _confirm,
                ),
                AaButton(label: 'Przerwij', kind: AaButtonKind.secondary, onPressed: _busy ? null : _cancel),
              ],
            ),
            ...messages,
          ],
        ),
      );
    }

    final current = active == null
        ? null
        : Panel(
            title: 'Obecne ustawienie',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Row('Skrypt', active.scriptName),
                _Row('SHA-256', active.scriptSha256.substring(0, 16)),
                _Row('Adres bramki', active.address),
                _Row('Login', active.login.isEmpty ? '—' : active.login),
                _Row('Hasło', active.passwordSet ? 'zapisane (zaszyfrowane)' : 'brak'),
                _Row('Zainicjalizował', '${active.configuredBy}, ${_date(active.configureTime)}'),
                if (active.hasActivateTime()) _Row('Aktywny od', _date(active.activateTime)),
                if (!_editing) ...[
                  const SizedBox(height: 14),
                  AaButton(
                    label: 'Zainicjalizuj ponownie',
                    kind: AaButtonKind.secondary,
                    onPressed: () => setState(() {
                      _editing = true;
                      _notice = null;
                    }),
                  ),
                ],
                if (!_editing) ...messages,
              ],
            ),
          );
    if (current != null && !_editing) return current;

    final form = Panel(
      title: active == null ? 'Inicjalizacja modułu' : 'Ponowna inicjalizacja',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Skrypt w Pythonie wysyła SMS-y przez Twoją bramkę (np. router LTE). Musi spełniać standard skryptów '
            'SMS AdminAxis: dostaje --address, --message i --phone, login i hasło w zmiennych SMS_LOGIN i '
            'SMS_PASSWORD, a dla każdego numeru wypisuje „OK numer” albo „FAIL numer powód”. '
            'Na podany numer przyjdzie SMS z kodem – moduł zacznie działać po jego wpisaniu.',
            style: AaText.body(p),
          ),
          const SizedBox(height: 18),
          Text('Skrypt *', style: AaText.label(p)),
          const SizedBox(height: 6),
          if (active != null)
            AaCheck(
              value: _keepScript,
              label: 'Zostaw obecny skrypt',
              note: active.scriptName,
              onChanged: (v) => setState(() => _keepScript = v),
            ),
          if (!_keepScript)
            Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AaButton(label: 'Wybierz plik .py', kind: AaButtonKind.secondary, compact: true, onPressed: _pick),
                Text(
                  _script?.name ?? 'Nie wybrano pliku.',
                  style: AaText.body(p).copyWith(color: _tried && _script == null ? AaPalette.err : null),
                ),
              ],
            ),
          const SizedBox(height: 16),
          AaField(
            label: 'Adres bramki *',
            controller: _address,
            error: _tried && _address.text.trim().isEmpty,
            help: 'Adres IP albo nazwa, np. adres routera w sieci firmy.',
          ),
          const SizedBox(height: 16),
          AaField(label: 'Login', controller: _login, help: 'Opcjonalny – jeśli bramka go wymaga.'),
          const SizedBox(height: 16),
          if (active != null && active.passwordSet)
            AaCheck(
              value: _keepPassword,
              label: 'Zostaw zapisane hasło',
              onChanged: (v) => setState(() => _keepPassword = v),
            ),
          if (!_keepPassword)
            AaField(
              label: 'Hasło',
              controller: _password,
              obscure: true,
              help: 'Opcjonalne (albo klucz API). Zapisywane w bazie w postaci zaszyfrowanej.',
            ),
          const SizedBox(height: 16),
          AaField(
            label: 'Numer do testu *',
            controller: _phone,
            keyboardType: TextInputType.phone,
            error: _tried && _phone.text.trim().isEmpty,
            help: 'Na ten numer przyjdzie SMS z 6-cyfrowym kodem.',
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              AaButton(
                label: 'Wyślij SMS z kodem',
                busy: _busy,
                busyLabel: 'Wysyłanie…',
                onPressed: _busy ? null : _start,
              ),
              if (active != null)
                AaButton(
                  label: 'Anuluj',
                  kind: AaButtonKind.secondary,
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _editing = false;
                          _error = null;
                          _tried = false;
                        }),
                ),
            ],
          ),
          ...messages,
        ],
      ),
    );
    return current == null ? form : _twoPanels(current, form);
  }
}
