import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/mail.pb.dart';
import '../api.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/icons.dart';

/// "Poczta" (account 0): the company's SMTP server through which AdminAxis
/// sends links to set a new password (MailService). Saving checks the
/// connection and the login first; a test message checks the sending.
class MailScreen extends StatefulWidget {
  const MailScreen({super.key, required this.api, required this.onSessionExpired, required this.onBack});

  final Api api;
  final VoidCallback onSessionExpired;
  final VoidCallback onBack;

  @override
  State<MailScreen> createState() => _MailScreenState();
}

const _defaultPorts = {
  MailSecurity.MAIL_SECURITY_STARTTLS: 587,
  MailSecurity.MAIL_SECURITY_TLS: 465,
  MailSecurity.MAIL_SECURITY_NONE: 25,
};

class _MailScreenState extends State<MailScreen> {
  final _host = TextEditingController();
  final _port = TextEditingController(text: '587');
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _from = TextEditingController();
  final _fromName = TextEditingController();
  final _panel = TextEditingController(text: Uri.base.origin.startsWith('https') ? Uri.base.origin : '');
  final _testTo = TextEditingController();
  MailSecurity _security = MailSecurity.MAIL_SECURITY_STARTTLS;
  GetMailSettingsResponse? _state;
  bool _saving = false, _testing = false, _tried = false;
  String? _error, _ok, _testError, _testOk, _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_host, _port, _login, _password, _from, _fromName, _panel, _testTo]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final res = await widget.api.mail.getMailSettings(GetMailSettingsRequest());
      if (!mounted) return;
      setState(() {
        _state = res;
        if (res.configured) _fill(res.settings);
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) setState(() => _loadError = explain(e));
    }
  }

  void _fill(MailSettings s) {
    _host.text = s.host;
    _port.text = '${s.port}';
    _security = s.security;
    _login.text = s.username;
    _password.clear();
    _from.text = s.fromAddress;
    _fromName.text = s.fromName;
    _panel.text = s.panelUrl;
  }

  bool get _passwordSaved => _state?.settings.passwordSet == true && _login.text.trim() == _state?.settings.username;

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final port = int.tryParse(_port.text.trim());
    final missing =
        _host.text.trim().isEmpty ||
        port == null ||
        _from.text.trim().isEmpty ||
        _panel.text.trim().isEmpty ||
        (_login.text.trim().isNotEmpty && _password.text.isEmpty && !_passwordSaved);
    if (missing) {
      setState(() {
        _tried = true;
        _error = 'Wypełnij pola obowiązkowe.';
        _ok = null;
      });
      return;
    }
    setState(() {
      _saving = true;
      _error = _ok = null;
    });
    try {
      final res = await widget.api.mail.updateMailSettings(
        UpdateMailSettingsRequest(
          settings: MailSettings(
            host: _host.text.trim(),
            port: port,
            security: _security,
            username: _login.text.trim(),
            fromAddress: _from.text.trim(),
            fromName: _fromName.text.trim(),
            panelUrl: _panel.text.trim(),
          ),
          password: _password.text,
          keepPassword: _password.text.isEmpty,
        ),
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _tried = false;
        _state = GetMailSettingsResponse(configured: true, settings: res.settings);
        _fill(res.settings);
        _ok = 'Zapisano. Połączenie z serwerem i logowanie działają – wyślij jeszcze wiadomość testową.';
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = explain(e);
      });
    }
  }

  Future<void> _test() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final to = _testTo.text.trim();
    if (to.isEmpty) {
      setState(() => _testError = 'Wpisz adres odbiorcy.');
      return;
    }
    setState(() {
      _testing = true;
      _testError = _testOk = null;
    });
    try {
      await widget.api.mail.sendTestMail(SendTestMailRequest(to: to));
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testOk = 'Wysłano wiadomość testową na adres $to. Sprawdź skrzynkę (także folder spamu).';
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (!mounted) return;
      setState(() {
        _testing = false;
        _testError = explain(e);
      });
    }
  }

  Widget _form(AaPalette p) {
    final busy = _saving;
    final noLogin = _security == MailSecurity.MAIL_SECURITY_NONE;
    return Panel(
      title: 'Serwer SMTP',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Serwer pocztowy firmy, przez który AdminAxis wysyła linki do ustawienia nowego hasła. '
              'Przed zapisem AdminAxis łączy się z nim i loguje, niczego nie wysyłając.',
              style: AaText.body(p),
            ),
            const SizedBox(height: 18),
            AaField(
              label: 'Serwer SMTP *',
              controller: _host,
              enabled: !busy,
              error: _tried && _host.text.trim().isEmpty,
              help: 'Nazwa albo adres, np. smtp.firma.pl.',
            ),
            const SizedBox(height: 14),
            AaSelect<MailSecurity>(
              label: 'Szyfrowanie',
              value: _security,
              options: const [
                (MailSecurity.MAIL_SECURITY_STARTTLS, 'STARTTLS (zwykle port 587)'),
                (MailSecurity.MAIL_SECURITY_TLS, 'TLS (zwykle port 465)'),
                (MailSecurity.MAIL_SECURITY_NONE, 'Bez szyfrowania (port 25, bez logowania)'),
              ],
              onChanged: busy
                  ? null
                  : (v) => setState(() {
                      // A default port follows the choice; a typed one stays.
                      if (_defaultPorts.values.contains(int.tryParse(_port.text.trim()))) {
                        _port.text = '${_defaultPorts[v]}';
                      }
                      _security = v;
                    }),
              help: noLogin ? 'Tylko przekaźnik w sieci firmy, który nie wymaga logowania.' : null,
            ),
            const SizedBox(height: 14),
            AaField(
              label: 'Port *',
              controller: _port,
              enabled: !busy,
              keyboardType: TextInputType.number,
              maxLength: 5,
              error: _tried && int.tryParse(_port.text.trim()) == null,
            ),
            if (!noLogin) ...[
              const SizedBox(height: 14),
              AaField(
                label: 'Login',
                controller: _login,
                enabled: !busy,
                autofillHints: const [],
                help: 'Puste – serwer bez logowania.',
              ),
              const SizedBox(height: 14),
              AaField(
                label: 'Hasło',
                controller: _password,
                obscure: true,
                enabled: !busy,
                autofillHints: const [],
                error: _tried && _login.text.trim().isNotEmpty && _password.text.isEmpty && !_passwordSaved,
                help: _passwordSaved ? 'Puste – zostaje zapisane hasło.' : 'Zapisywane zaszyfrowane.',
              ),
            ],
            const SizedBox(height: 14),
            AaField(
              label: 'Adres nadawcy *',
              controller: _from,
              enabled: !busy,
              keyboardType: TextInputType.emailAddress,
              error: _tried && _from.text.trim().isEmpty,
              help: 'Np. adminaxis@firma.pl – serwer musi pozwalać wysyłać z tego adresu.',
            ),
            const SizedBox(height: 14),
            AaField(label: 'Nazwa nadawcy', controller: _fromName, enabled: !busy, hint: 'AdminAxis'),
            const SizedBox(height: 14),
            AaField(
              label: 'Adres panelu w linkach *',
              controller: _panel,
              enabled: !busy,
              keyboardType: TextInputType.url,
              error: _tried && _panel.text.trim().isEmpty,
              help: 'Np. https://adminaxis.firma.lan:8443 – musi się otwierać na komputerach pracowników.',
            ),
            if (_error != null) ...[const SizedBox(height: 16), AaError(_error!)],
            if (_ok != null) ...[const SizedBox(height: 16), AaSuccess(_ok!)],
            const SizedBox(height: 20),
            AaButtonBar(
              children: [
                AaButton(
                  label: 'Sprawdź i zapisz',
                  busyLabel: 'Łączenie z serwerem…',
                  busy: busy,
                  onPressed: busy ? null : _save,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _testPanel(AaPalette p) {
    final ready = _state?.configured == true;
    return Panel(
      title: 'Wiadomość testowa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            ready
                ? 'Sprawdź, czy wiadomości dochodzą: wyślij krótki e-mail na swój adres.'
                : 'Najpierw zapisz ustawienia serwera.',
            style: AaText.body(p),
          ),
          const SizedBox(height: 14),
          AaField(
            label: 'Adres odbiorcy',
            controller: _testTo,
            enabled: ready && !_testing,
            keyboardType: TextInputType.emailAddress,
            onSubmitted: (_) => _test(),
          ),
          if (_testError != null) ...[const SizedBox(height: 14), AaError(_testError!)],
          if (_testOk != null) ...[const SizedBox(height: 14), AaSuccess(_testOk!)],
          const SizedBox(height: 18),
          AaButtonBar(
            children: [
              AaButton(
                label: 'Wyślij wiadomość testową',
                busyLabel: 'Wysyłanie…',
                busy: _testing,
                kind: AaButtonKind.secondary,
                onPressed: ready && !_testing ? _test : null,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Gdy poczta działa, w szczegółach konta (Użytkownicy) jest przycisk „Wyślij link do hasła”: '
            'osoba dostaje e-mailem link, którym sama ustawia nowe hasło (działa raz, przez godzinę).',
            style: AaText.label(p),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final side = sidePadding(context);
    final state = _state;
    final pill = state == null
        ? null
        : state.configured
        ? StatusPill(text: 'Ustawiona', color: p.success)
        : const StatusPill(text: 'Nieustawiona', color: AaPalette.warning);
    Widget body;
    if (_loadError != null) {
      body = AaError(_loadError!);
    } else if (state == null) {
      body = Text('Wczytywanie…', style: AaText.body(p));
    } else {
      body = LayoutBuilder(
        builder: (context, box) => box.maxWidth < 1000
            ? Column(children: [_form(p), const SizedBox(height: 24), _testPanel(p)])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _form(p)),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: _testPanel(p)),
                ],
              ),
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
                      Semantics(header: true, child: Text('Poczta', style: AaText.h1(p))),
                    ],
                  ),
                  const SizedBox(width: 16),
                  ?pill,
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
