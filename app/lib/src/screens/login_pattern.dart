import 'dart:async';

import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/directory.pb.dart';
import '../api.dart';
import '../theme.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';

/// The pattern in words, e.g. "imię + „.” + nazwisko; powtórki: 2, 3, …".
String describeLoginPattern(LoginPattern p) {
  String part(String whole, String of, int n) => n == 0 ? whole : '$n ${_letters(n)} $of';
  final g = part('imię', 'z imienia', p.givenNameLetters);
  final s = part('nazwisko', 'z nazwiska', p.surnameLetters);
  final parts = p.order == LoginOrder.LOGIN_ORDER_SURNAME_FIRST ? [s, g] : [g, s];
  final sep = p.separator.isEmpty ? ' + ' : ' + „${p.separator}” + ';
  final first = p.firstNumber == 0 ? 2 : p.firstNumber;
  final digits = p.numberDigits == 0 ? 1 : p.numberDigits;
  final nums = [for (var i = 0; i < 3; i++) (first + i).toString().padLeft(digits, '0')];
  var out = '${parts.join(sep)}; powtórki: ${nums.join(', ')}, …';
  if (p.extendGivenName && p.givenNameLetters > 0) out += ' (najpierw więcej liter imienia)';
  return out;
}

String _letters(int n) {
  if (n == 1) return 'litera';
  if (n % 10 >= 2 && n % 10 <= 4 && (n % 100 < 10 || n % 100 >= 20)) return 'litery';
  return 'liter';
}

/// The pattern with unset numbers filled in (the server's defaults).
LoginPattern normalizedPattern(LoginPattern p) => LoginPattern(
  order: p.order == LoginOrder.LOGIN_ORDER_UNSPECIFIED ? LoginOrder.LOGIN_ORDER_GIVEN_NAME_FIRST : p.order,
  givenNameLetters: p.givenNameLetters,
  surnameLetters: p.surnameLetters,
  separator: p.separator,
  numberDigits: p.numberDigits == 0 ? 1 : p.numberDigits,
  firstNumber: p.firstNumber == 0 ? 2 : p.firstNumber,
  extendGivenName: p.extendGivenName,
);

bool samePattern(LoginPattern a, LoginPattern b) {
  final x = normalizedPattern(a), y = normalizedPattern(b);
  return x.order == y.order &&
      x.givenNameLetters == y.givenNameLetters &&
      x.surnameLetters == y.surnameLetters &&
      x.separator == y.separator &&
      x.numberDigits == y.numberDigits &&
      x.firstNumber == y.firstNumber &&
      x.extendGivenName == y.extendGivenName;
}

/// Options of the pattern with a live preview: the server makes the
/// examples (UpdateLoginPattern with validate_only), nothing is saved here.
class LoginPatternEditor extends StatefulWidget {
  const LoginPatternEditor({
    super.key,
    required this.api,
    required this.initial,
    required this.onChanged,
    this.enabled = true,
  });

  final Api api;
  final LoginPattern initial;
  final ValueChanged<LoginPattern> onChanged;
  final bool enabled;

  @override
  State<LoginPatternEditor> createState() => _LoginPatternEditorState();
}

class _LoginPatternEditorState extends State<LoginPatternEditor> {
  late LoginPattern _p = normalizedPattern(widget.initial);
  List<LoginExample> _examples = const [];
  String? _error;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _preview();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _set(void Function(LoginPattern p) change) {
    final next = _p.deepCopy();
    change(next);
    if (next.givenNameLetters == 0) next.extendGivenName = false;
    setState(() => _p = next);
    widget.onChanged(next);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), _preview);
  }

  Future<void> _preview() async {
    final asked = _p;
    try {
      final res = await widget.api.directory.updateLoginPattern(
        UpdateLoginPatternRequest(loginPattern: asked, validateOnly: true),
      );
      if (!mounted || asked != _p) return;
      setState(() {
        _examples = res.examples;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = explain(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final on = widget.enabled;
    List<(int, String)> letters(String whole) => [(0, whole), for (var n = 1; n <= 8; n++) (n, '$n ${_letters(n)}')];
    Widget pair(Widget a, Widget b) => LayoutBuilder(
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        pair(
          AaSelect<LoginOrder>(
            label: 'Kolejność',
            value: _p.order,
            options: const [
              (LoginOrder.LOGIN_ORDER_GIVEN_NAME_FIRST, 'najpierw imię'),
              (LoginOrder.LOGIN_ORDER_SURNAME_FIRST, 'najpierw nazwisko'),
            ],
            onChanged: on ? (v) => _set((x) => x.order = v) : null,
          ),
          AaSelect<String>(
            label: 'Między imieniem a nazwiskiem',
            value: _p.separator,
            options: const [('.', 'kropka „.”'), ('_', 'podkreślenie „_”'), ('-', 'łącznik „-”'), ('', 'nic')],
            onChanged: on ? (v) => _set((x) => x.separator = v) : null,
          ),
        ),
        const SizedBox(height: 14),
        pair(
          AaSelect<int>(
            label: 'Z imienia',
            value: _p.givenNameLetters,
            options: letters('całe imię'),
            onChanged: on ? (v) => _set((x) => x.givenNameLetters = v) : null,
          ),
          AaSelect<int>(
            label: 'Z nazwiska',
            value: _p.surnameLetters,
            options: letters('całe nazwisko'),
            onChanged: on ? (v) => _set((x) => x.surnameLetters = v) : null,
          ),
        ),
        const SizedBox(height: 14),
        pair(
          AaSelect<int>(
            label: 'Numer przy powtórce',
            value: _p.numberDigits,
            options: const [(1, 'jedna cyfra (2, 3 … 10)'), (2, 'dwie cyfry (02, 03 …)')],
            onChanged: on ? (v) => _set((x) => x.numberDigits = v) : null,
          ),
          AaSelect<int>(
            label: 'Pierwsza powtórka',
            value: _p.firstNumber,
            options: const [(1, 'z numerem 1'), (2, 'z numerem 2')],
            onChanged: on ? (v) => _set((x) => x.firstNumber = v) : null,
          ),
        ),
        const SizedBox(height: 12),
        AaCheck(
          value: _p.extendGivenName,
          label: 'Przy powtórce najpierw więcej liter imienia',
          note: 'np. jkowalski, jakowalski, jankowalski, dopiero potem numer – tylko gdy imię jest skrócone',
          onChanged: on && _p.givenNameLetters > 0 ? (v) => _set((x) => x.extendGivenName = v) : null,
        ),
        const SizedBox(height: 14),
        Text('Przykłady', style: AaText.label(p)),
        const SizedBox(height: 6),
        if (_error != null) AaError(_error!),
        for (final e in _examples)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${e.givenName} ${e.surname}: ', style: AaText.body(p)),
                  TextSpan(
                    text: e.usernames.isEmpty ? '' : e.usernames.first,
                    style: AaText.body(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
                  ),
                  if (e.usernames.length > 1)
                    TextSpan(text: ', kolejne: ${e.usernames.skip(1).join(', ')}', style: AaText.body(p)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          'Polskie litery tracą ogonki. Zajęty login (w Active Directory – w całej domenie) dostaje numer. '
          'Login podpowiedziany w „Nowym koncie” można zawsze zmienić.',
          style: AaText.label(p).copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

/// "Wzorzec loginów" in Źródło kont: the pattern in force and changing it
/// (SuperAdmin).
class LoginPatternPanel extends StatefulWidget {
  const LoginPatternPanel({
    super.key,
    required this.api,
    required this.settings,
    required this.onSessionExpired,
    required this.onSaved,
  });

  final Api api;
  final DirectorySettings settings;
  final VoidCallback onSessionExpired;
  final ValueChanged<DirectorySettings> onSaved;

  @override
  State<LoginPatternPanel> createState() => _LoginPatternPanelState();
}

class _LoginPatternPanelState extends State<LoginPatternPanel> {
  bool _editing = false, _saving = false;
  late LoginPattern _draft = normalizedPattern(widget.settings.loginPattern);
  String? _error, _ok;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = _ok = null;
    });
    try {
      final res = await widget.api.directory.updateLoginPattern(UpdateLoginPatternRequest(loginPattern: _draft));
      if (!mounted) return;
      setState(() {
        _saving = false;
        _editing = false;
        _ok = 'Zapisano wzorzec loginów.';
      });
      widget.onSaved(res.settings);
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
    final cur = widget.settings.loginPattern;
    return Panel(
      title: 'Wzorzec loginów',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jak z imienia i nazwiska powstaje login nowego konta.', style: AaText.body(p)),
          const SizedBox(height: 12),
          if (!_editing) ...[
            Text(
              describeLoginPattern(cur),
              style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
            ),
            if (_ok != null) ...[const SizedBox(height: 12), AaSuccess(_ok!)],
            const SizedBox(height: 14),
            AaButton(
              label: 'Zmień wzorzec',
              kind: AaButtonKind.secondary,
              onPressed: () => setState(() {
                _draft = normalizedPattern(cur);
                _editing = true;
                _ok = null;
              }),
            ),
          ] else ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: LoginPatternEditor(
                api: widget.api,
                initial: cur,
                enabled: !_saving,
                onChanged: (v) => setState(() => _draft = v),
              ),
            ),
            if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AaButton(
                  label: 'Zapisz wzorzec',
                  busyLabel: 'Zapisywanie…',
                  busy: _saving,
                  onPressed: _saving || samePattern(_draft, cur) ? null : _save,
                ),
                AaButton(
                  label: 'Anuluj',
                  kind: AaButtonKind.secondary,
                  onPressed: _saving ? null : () => setState(() => _editing = false),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The Active Directory domain from the start branch, e.g. firma.lan (shown
/// as the default e-mail domain; the server takes the same when the domain
/// is left empty).
String adDomain(DirectorySettings st) => [
  for (final part in st.activeDirectory.baseDn.split(','))
    if (part.trim().toUpperCase().startsWith('DC=')) part.trim().substring(3).toLowerCase(),
].join('.');

/// "Adresy e-mail nowych kont": not made, or login@domain.
class EmailPatternEditor extends StatefulWidget {
  const EmailPatternEditor({
    super.key,
    required this.initial,
    required this.defaultDomain,
    required this.onChanged,
    this.enabled = true,
  });

  final EmailPattern initial;

  /// The domain used when the field stays empty ('' when there is none).
  final String defaultDomain;
  final ValueChanged<EmailPattern> onChanged;
  final bool enabled;

  @override
  State<EmailPatternEditor> createState() => _EmailPatternEditorState();
}

class _EmailPatternEditorState extends State<EmailPatternEditor> {
  late EmailScheme _scheme = widget.initial.scheme;
  late final _domain = TextEditingController(
    text: widget.initial.domain == widget.defaultDomain ? '' : widget.initial.domain,
  );

  @override
  void initState() {
    super.initState();
    _domain.addListener(_changed);
  }

  @override
  void dispose() {
    _domain.dispose();
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onChanged(EmailPattern(scheme: _scheme, domain: _domain.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final on = _scheme == EmailScheme.EMAIL_SCHEME_LOGIN_AT_DOMAIN;
    final domain = _domain.text.trim().isEmpty ? widget.defaultDomain : _domain.text.trim().replaceFirst('@', '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AaSelect<EmailScheme>(
          label: 'Adresy e-mail nowych kont',
          value: _scheme,
          options: const [
            (EmailScheme.EMAIL_SCHEME_UNSPECIFIED, 'wpisywane ręcznie'),
            (EmailScheme.EMAIL_SCHEME_LOGIN_AT_DOMAIN, 'tworzone automatycznie: login@domena'),
          ],
          onChanged: widget.enabled
              ? (v) {
                  _scheme = v;
                  _changed();
                }
              : null,
        ),
        if (on) ...[
          const SizedBox(height: 14),
          AaField(
            label: 'Domena',
            controller: _domain,
            enabled: widget.enabled,
            hint: widget.defaultDomain.isEmpty ? null : widget.defaultDomain,
            help: widget.defaultDomain.isEmpty
                ? 'np. firma.pl'
                : 'puste pole – domena Active Directory (${widget.defaultDomain}); np. firma.pl',
          ),
          const SizedBox(height: 8),
          Text(domain.isEmpty ? '' : 'Przykład: jan.kowalski@$domain', style: AaText.body(p)),
        ],
      ],
    );
  }
}

/// "Adresy e-mail" in Źródło kont (SuperAdmin).
class EmailPatternPanel extends StatefulWidget {
  const EmailPatternPanel({
    super.key,
    required this.api,
    required this.settings,
    required this.onSessionExpired,
    required this.onSaved,
  });

  final Api api;
  final DirectorySettings settings;
  final VoidCallback onSessionExpired;
  final ValueChanged<DirectorySettings> onSaved;

  @override
  State<EmailPatternPanel> createState() => _EmailPatternPanelState();
}

class _EmailPatternPanelState extends State<EmailPatternPanel> {
  bool _editing = false, _saving = false;
  late EmailPattern _draft = widget.settings.emailPattern;
  String? _error, _ok;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = _ok = null;
    });
    try {
      final res = await widget.api.directory.updateEmailPattern(UpdateEmailPatternRequest(emailPattern: _draft));
      if (!mounted) return;
      setState(() {
        _saving = false;
        _editing = false;
        _ok = 'Zapisano.';
      });
      widget.onSaved(res.settings);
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
    final cur = widget.settings.emailPattern;
    final on = cur.scheme == EmailScheme.EMAIL_SCHEME_LOGIN_AT_DOMAIN;
    return Panel(
      title: 'Adresy e-mail',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_editing) ...[
            Text(
              on ? 'Tworzone automatycznie: login@${cur.domain}' : 'Wpisywane ręcznie przy zakładaniu konta.',
              style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
            ),
            if (_ok != null) ...[const SizedBox(height: 12), AaSuccess(_ok!)],
            const SizedBox(height: 14),
            AaButton(
              label: 'Zmień',
              kind: AaButtonKind.secondary,
              onPressed: () => setState(() {
                _draft = cur;
                _editing = true;
                _ok = null;
              }),
            ),
          ] else ...[
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: EmailPatternEditor(
                initial: cur,
                defaultDomain: adDomain(widget.settings),
                enabled: !_saving,
                onChanged: (v) => setState(() => _draft = v),
              ),
            ),
            if (_error != null) ...[const SizedBox(height: 12), AaError(_error!)],
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AaButton(label: 'Zapisz', busyLabel: 'Zapisywanie…', busy: _saving, onPressed: _saving ? null : _save),
                AaButton(
                  label: 'Anuluj',
                  kind: AaButtonKind.secondary,
                  onPressed: _saving ? null : () => setState(() => _editing = false),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
