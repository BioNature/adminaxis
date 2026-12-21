import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:protobuf/well_known_types/google/protobuf/timestamp.pb.dart';

import '../../gen/adminaxis/v1/certificate.pb.dart';
import '../api.dart';
import '../file_pick.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets/brand.dart';
import '../widgets/chrome.dart';
import '../widgets/controls.dart';
import '../widgets/icons.dart';
import '../widgets/motion.dart';

/// Shortest root key password (the server checks it too).
const _minPassword = 12;

/// "Certyfikaty": the company certificate authority (step-ca). Before it is
/// active only account 0's "Inicjalizacja" exists (two steps: create and
/// download the root key, then confirm the saved copy); afterwards
/// "Certyfikat główny" (download and how to install it) and, for account 0,
/// "Konfiguracja".
class CertificatesScreen extends StatefulWidget {
  const CertificatesScreen({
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
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen> {
  CertificateAuthority? _ca;
  String? _error;
  String? _sel; // id of the chosen tab: root, setup
  String? _notice; // shown on the setup tab after activation

  bool get _zero => widget.me.user.accountZero;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await widget.api.certificates.getCertificateAuthority(GetCertificateAuthorityRequest());
      if (!mounted) return;
      setState(() {
        _ca = res.authority;
        _error = null;
      });
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) setState(() => _error = explain(e));
    }
  }

  void _activated(CertificateAuthority ca) => setState(() {
    _ca = ca;
    _sel = 'root';
    _notice =
        'Urząd certyfikacji działa, a panel dostał certyfikat od niego. Zainstaluj teraz certyfikat główny na tym '
        'komputerze i odśwież stronę (F5) – do tego czasu przeglądarka może jeszcze raz ostrzec o certyfikacie.';
  });

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final side = sidePadding(context);
    final ca = _ca;
    final active = ca?.state == CertificateAuthorityState.CERTIFICATE_AUTHORITY_STATE_ACTIVE;
    final tabs = <(String, String, Widget Function())>[
      if (active) ('root', 'Certyfikat główny', () => _RootTab(ca: ca!, notice: _notice)),
      if (_zero)
        (
          'setup',
          active ? 'Konfiguracja' : 'Inicjalizacja',
          () => active
              ? _ConfigTab(ca: ca!, onRefresh: _load)
              : _SetupTab(
                  api: widget.api,
                  ca: ca!,
                  onSessionExpired: widget.onSessionExpired,
                  onChanged: (c) => setState(() => _ca = c),
                  onActivated: _activated,
                ),
        ),
    ];
    final ids = [for (final t in tabs) t.$1];
    final tab = ids.contains(_sel) ? ids.indexOf(_sel!) : 0;

    Widget body;
    if (_error != null) {
      body = AaError(_error!);
    } else if (ca == null) {
      body = Text('Wczytywanie…', style: AaText.body(p));
    } else if (tabs.isEmpty) {
      body = Panel(
        title: 'Moduł nieaktywny',
        child: Text(
          'Urząd certyfikacji nie jest jeszcze zainicjalizowany. Inicjalizuje go konto 0 (admin).',
          style: AaText.body(p),
        ),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AaTabs(tabs: [for (final t in tabs) t.$2], selected: tab, onSelect: (i) => setState(() => _sel = ids[i])),
          const SizedBox(height: 24),
          PanelSwitcher(
            child: KeyedSubtree(key: ValueKey(tabs[tab].$1), child: tabs[tab].$3()),
          ),
        ],
      );
    }

    final pill = switch (ca?.state) {
      CertificateAuthorityState.CERTIFICATE_AUTHORITY_STATE_ACTIVE => StatusPill(text: 'Aktywny', color: p.success),
      CertificateAuthorityState.CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP => const StatusPill(
        text: 'Czeka na potwierdzenie',
        color: AaPalette.warning,
      ),
      null => null,
      _ => const StatusPill(text: 'Niezainicjalizowany', color: AaPalette.warning),
    };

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
                      Semantics(header: true, child: Text('Certyfikaty', style: AaText.h1(p))),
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

String _date(Timestamp t, {bool time = false}) {
  final d = t.toDateTime().toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  final day = '${two(d.day)}.${two(d.month)}.${d.year}';
  return time ? '$day ${two(d.hour)}:${two(d.minute)}' : day;
}

/// The fingerprint in groups of four, easier to compare by eye.
String _grouped(String hex) =>
    [for (var i = 0; i < hex.length; i += 4) hex.substring(i, i + 4 > hex.length ? hex.length : i + 4)].join(' ');

void _downloadRoot(CertificateAuthority ca) => saveFile(
  '${ca.domain}-root-ca.crt',
  Uint8List.fromList(utf8.encode(ca.rootCertPem)),
  mime: 'application/x-pem-file',
);

/// A command to type or paste: field background, selectable, copy button.
class _Command extends StatelessWidget {
  const _Command(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6, bottom: 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: p.field,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: SelectableText(text, style: AaText.body(p).copyWith(fontSize: 13, color: p.ftext)),
            ),
          ),
          AaIconButton(
            icon: LineIcon.copy,
            tooltip: 'Kopiuj',
            onPressed: () => Clipboard.setData(ClipboardData(text: text)),
          ),
        ],
      ),
    );
  }
}

/// A titled piece of instructions.
class _HowTo extends StatelessWidget {
  const _HowTo(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

/// "Certyfikat główny": download and installation.
class _RootTab extends StatelessWidget {
  const _RootTab({required this.ca, this.notice});

  final CertificateAuthority ca;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final file = '${ca.domain}-root-ca.crt';
    final url = '${Uri.base.origin}/ca.crt';
    Text t(String s) => Text(s, style: AaText.body(p));
    final cert = Panel(
      title: 'Certyfikat główny firmy',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notice != null) ...[AaSuccess(notice!), const SizedBox(height: 16)],
          t(
            'Komputer, który ufa temu certyfikatowi, nie pokazuje ostrzeżeń przy panelu AdminAxis ani przy innych '
            'usługach z certyfikatem od urzędu certyfikacji firmy. Zainstaluj go raz na każdym komputerze.',
          ),
          const SizedBox(height: 16),
          AaInfoRow(label: 'Domena', value: ca.domain, labelWidth: 150),
          AaInfoRow(label: 'Ważny do', value: _date(ca.rootExpireTime), labelWidth: 150),
          AaInfoRow(label: 'Odcisk SHA-256', value: _grouped(ca.rootFingerprint), labelWidth: 150),
          const SizedBox(height: 16),
          AaButton(label: 'Pobierz certyfikat', onPressed: () => _downloadRoot(ca)),
          const SizedBox(height: 14),
          t('Ten sam plik bez logowania (np. do skryptu):'),
          _Command(url),
        ],
      ),
    );
    final install = Panel(
      title: 'Instalacja',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HowTo('Windows – jeden komputer', [
            t(
              'Dwuklik na pliku > „Zainstaluj certyfikat” > „Komputer lokalny” > „Umieść wszystkie certyfikaty w '
              'następującym magazynie” > „Zaufane główne urzędy certyfikacji”. Albo PowerShell jako administrator:',
            ),
            _Command('Import-Certificate -FilePath .\\$file -CertStoreLocation Cert:\\LocalMachine\\Root'),
          ]),
          _HowTo('Windows – wszystkie komputery w domenie (GPO)', [
            t(
              'Na kontrolerze domeny: „Zarządzanie zasadami grupy” > zasada domeny (np. „Default Domain Policy”) > '
              'Edytuj > Konfiguracja komputera > Zasady > Ustawienia systemu Windows > Ustawienia zabezpieczeń > '
              'Zasady kluczy publicznych > „Zaufane główne urzędy certyfikacji” > Importuj > plik certyfikatu. '
              'Komputery dostaną go przy następnym odświeżeniu zasad (albo od razu: gpupdate /force).',
            ),
          ]),
          _HowTo('macOS', [
            t('Dwuklik na pliku (Pęk kluczy > System), potem w certyfikacie „Ufaj” > „Zawsze ufaj”. Albo w Terminalu:'),
            _Command('sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain $file'),
          ]),
          _HowTo('Linux', [
            t('Rocky Linux, RHEL, Fedora:'),
            _Command('sudo cp $file /etc/pki/ca-trust/source/anchors/ && sudo update-ca-trust'),
            t('Debian, Ubuntu:'),
            _Command('sudo cp $file /usr/local/share/ca-certificates/ && sudo update-ca-certificates'),
          ]),
          _HowTo('Firefox', [
            t(
              'Na Windows i macOS Firefox zwykle korzysta z certyfikatów systemu. Jeśli nadal ostrzega: Ustawienia > '
              'Prywatność i bezpieczeństwo > Certyfikaty > Wyświetl certyfikaty > Organizacje > Importuj.',
            ),
          ]),
          t('Sprawdź odcisk SHA-256 po instalacji – musi być taki sam jak obok.'),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 1000
          ? Column(children: [cert, const SizedBox(height: 24), install])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 2, child: cert),
                const SizedBox(width: 24),
                Expanded(flex: 3, child: install),
              ],
            ),
    );
  }
}

/// "Konfiguracja" (account 0, active CA): the CA, step-ca and the panel's
/// certificate.
class _ConfigTab extends StatelessWidget {
  const _ConfigTab({required this.ca, required this.onRefresh});

  final CertificateAuthority ca;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final pc = ca.panelCertificate;
    Widget row(String l, String v) => AaInfoRow(label: l, value: v, labelWidth: 220);
    final authority = Panel(
      title: 'Urząd certyfikacji',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row('Domena', ca.domain),
          row('Certyfikat główny ważny do', _date(ca.rootExpireTime)),
          row('Pośredni ważny do', _date(ca.intermediateExpireTime)),
          row('Zainicjalizował', '${ca.initializedBy}, ${_date(ca.initializeTime, time: true)}'),
          row('Aktywny od', _date(ca.activateTime, time: true)),
          const SizedBox(height: 14),
          Text(
            'Klucz główny jest tylko w Twojej kopii offline. Będzie potrzebny do wymiany certyfikatu pośredniego '
            '(przed ${_date(ca.intermediateExpireTime)}) – zapisz tę datę.',
            style: AaText.body(p),
          ),
        ],
      ),
    );
    final service = Panel(
      title: 'Stan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('step-ca i certyfikat panelu', style: AaText.label(p))),
              AaIconButton(icon: LineIcon.refresh, tooltip: 'Sprawdź ponownie', onPressed: onRefresh),
            ],
          ),
          const SizedBox(height: 6),
          AaInfoRow(
            label: 'step-ca',
            labelWidth: 220,
            valueWidget: ca.serviceError.isEmpty
                ? Text('działa', style: AaText.value(p).copyWith(color: p.success))
                : Text(
                    '${ca.serviceError} – na serwerze: sudo adminaxis ca deploy',
                    style: AaText.value(p).copyWith(color: AaPalette.err),
                  ),
          ),
          if (ca.hasPanelCertificate()) ...[
            AaInfoRow(
              label: 'Certyfikat panelu',
              labelWidth: 220,
              valueWidget: Text(
                pc.issuedByAuthority ? 'z urzędu certyfikacji' : 'samopodpisany (tymczasowy)',
                style: AaText.value(p).copyWith(color: pc.issuedByAuthority ? p.success : AaPalette.warning),
              ),
            ),
            if (pc.hasExpireTime()) row('Ważny do', '${_date(pc.expireTime)} (odnawiany automatycznie)'),
            row('Nazwy', [...pc.dnsNames, ...pc.ipAddresses].join(', ')),
            if (pc.error.isNotEmpty) ...[
              const SizedBox(height: 8),
              AaError('Ostatnie odnowienie nieudane: ${pc.error}'),
            ],
          ],
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 1000
          ? Column(children: [authority, const SizedBox(height: 24), service])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: authority),
                const SizedBox(width: 24),
                Expanded(child: service),
              ],
            ),
    );
  }
}

/// "Inicjalizacja" (account 0): create the CA and download the root key,
/// then confirm the saved copy.
class _SetupTab extends StatefulWidget {
  const _SetupTab({
    required this.api,
    required this.ca,
    required this.onSessionExpired,
    required this.onChanged,
    required this.onActivated,
  });

  final Api api;
  final CertificateAuthority ca;
  final VoidCallback onSessionExpired;
  final ValueChanged<CertificateAuthority> onChanged;
  final ValueChanged<CertificateAuthority> onActivated;

  @override
  State<_SetupTab> createState() => _SetupTabState();
}

class _SetupTabState extends State<_SetupTab> {
  late final _domain = TextEditingController(text: widget.ca.directoryDomain);
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  final _confirmPw = TextEditingController();
  String? _keyPem, _keyName; // the downloaded key, kept until the page is left
  String? _pickedName, _pickedPem;
  String? _error;
  bool _busy = false;
  bool _tried = false;

  bool get _pending => widget.ca.state == CertificateAuthorityState.CERTIFICATE_AUTHORITY_STATE_PENDING_BACKUP;

  @override
  void dispose() {
    for (final c in [_domain, _pw, _pw2, _confirmPw]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() f) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } catch (e) {
      if (isUnauthenticated(e)) return widget.onSessionExpired();
      if (mounted) setState(() => _error = explain(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? get _pwProblem {
    if (_pw.text.length < _minPassword) return 'Hasło musi mieć co najmniej $_minPassword znaków.';
    if (_pw.text != _pw2.text) return 'Hasła się różnią.';
    return null;
  }

  Future<void> _create() async {
    setState(() => _tried = true);
    final problem = _pwProblem;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    await _run(() async {
      final res = await widget.api.certificates.initializeCertificateAuthority(
        InitializeCertificateAuthorityRequest(domain: _domain.text.trim(), rootKeyPassword: _pw.text),
      );
      _keyPem = res.rootKeyPem;
      _keyName = res.rootKeyFileName;
      _pw.clear();
      _pw2.clear();
      _tried = false;
      _save();
      widget.onChanged(res.authority);
    });
  }

  void _save() {
    if (_keyPem != null) saveFile(_keyName!, Uint8List.fromList(utf8.encode(_keyPem!)), mime: 'application/x-pem-file');
  }

  Future<void> _pick() async {
    final f = await pickFile(accept: '.key,.pem');
    if (f == null || !mounted) return;
    setState(() {
      _pickedName = f.name;
      _pickedPem = latin1.decode(f.bytes);
    });
  }

  Future<void> _confirm() async {
    if (_pickedPem == null || _confirmPw.text.isEmpty) {
      setState(() => _error = 'Wskaż plik z kluczem głównym i wpisz jego hasło.');
      return;
    }
    await _run(() async {
      final res = await widget.api.certificates.confirmCertificateAuthority(
        ConfirmCertificateAuthorityRequest(rootKeyPem: _pickedPem, rootKeyPassword: _confirmPw.text),
      );
      _confirmPw.clear();
      _keyPem = null;
      widget.onActivated(res.authority);
    });
  }

  Future<void> _cancel() => _run(() async {
    final res = await widget.api.certificates.cancelCertificateAuthority(CancelCertificateAuthorityRequest());
    _keyPem = null;
    _pickedName = _pickedPem = null;
    widget.onChanged(res.authority);
  });

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    Text t(String s) => Text(s, style: AaText.body(p));
    Widget step(String n, String title) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        '$n. $title',
        style: AaText.value(p).copyWith(fontWeight: FontWeight.w600, color: p.head),
      ),
    );
    const fieldWidth = BoxConstraints(maxWidth: 420);
    final fromAd = widget.ca.directoryDomain.isNotEmpty;

    final about = Panel(
      title: 'Jak to działa',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          t(
            'Urząd certyfikacji firmy wystawia certyfikaty dla nazw w domenie firmy – na początek certyfikat HTTPS '
            'panelu AdminAxis, później dla kontrolera domeny i innych serwerów.',
          ),
          const SizedBox(height: 10),
          t(
            'Ma dwa poziomy. Certyfikat główny (root) jest ważny 20 lat; jego klucz prywatny NIE zostaje na serwerze – '
            'dostajesz go raz, zaszyfrowany Twoim hasłem, i przechowujesz offline (pendrive, sejf). Certyfikat '
            'pośredni (5 lat) zostaje na serwerze i nim step-ca wystawia certyfikaty – tylko dla nazw w domenie firmy.',
          ),
          const SizedBox(height: 10),
          t(
            'Klucz główny i hasło będą potrzebne za kilka lat, do wymiany certyfikatu pośredniego. Ich utrata oznacza '
            'nowy urząd i ponowną instalację certyfikatu głównego na wszystkich komputerach.',
          ),
        ],
      ),
    );

    final Widget form;
    if (!_pending) {
      form = Panel(
        title: 'Inicjalizacja urzędu certyfikacji',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            step('1', 'Domena firmy'),
            ConstrainedBox(
              constraints: fieldWidth,
              child: fromAd
                  ? AaInfoRow(
                      label: 'Domena',
                      value: '${widget.ca.directoryDomain} (z Active Directory)',
                      labelWidth: 90,
                    )
                  : AaField(
                      label: 'Domena',
                      controller: _domain,
                      enabled: !_busy,
                      help: 'np. firma.lan – urząd wystawi certyfikaty tylko dla nazw w tej domenie',
                    ),
            ),
            const SizedBox(height: 20),
            step('2', 'Hasło do klucza głównego'),
            ConstrainedBox(
              constraints: fieldWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AaField(
                    label: 'Hasło',
                    controller: _pw,
                    obscure: true,
                    enabled: !_busy,
                    autofillHints: const [],
                    error: _tried && _pw.text.length < _minPassword,
                    help: 'co najmniej $_minPassword znaków; zapisz je w bezpiecznym miejscu – serwer go nie zna',
                  ),
                  const SizedBox(height: 16),
                  AaField(
                    label: 'Powtórz hasło',
                    controller: _pw2,
                    obscure: true,
                    enabled: !_busy,
                    autofillHints: const [],
                    error: _tried && _pw.text != _pw2.text,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AaButton(label: 'Utwórz i pobierz klucz główny', busyLabel: 'Tworzenie…', busy: _busy, onPressed: _create),
            if (_error != null) ...[const SizedBox(height: 16), AaError(_error!)],
          ],
        ),
      );
    } else {
      form = Panel(
        title: 'Potwierdzenie kopii klucza głównego',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            step('3', 'Przechowaj klucz offline'),
            t(
              _keyPem != null
                  ? 'Przeglądarka pobrała plik $_keyName (folder „Pobrane”). Skopiuj go na pendrive albo do sejfu i '
                        'zapamiętaj hasło. Po potwierdzeniu usuń plik z tego komputera.'
                  : 'Klucz główny pobrano wcześniej (plik ${widget.ca.domain}-root-ca.key). Jeśli go nie masz, zacznij '
                        'od nowa – serwer nie przechowuje klucza.',
            ),
            if (_keyPem != null) ...[
              const SizedBox(height: 12),
              AaButton(label: 'Pobierz ponownie', kind: AaButtonKind.secondary, compact: true, onPressed: _save),
            ],
            const SizedBox(height: 20),
            step('4', 'Potwierdź zapisaną kopię'),
            t(
              'Wskaż zapisany plik (najlepiej już z nośnika offline) i wpisz hasło. Urząd zacznie działać dopiero, gdy '
              'kopia się zgadza.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AaButton(
                  label: 'Wybierz plik',
                  kind: AaButtonKind.secondary,
                  compact: true,
                  onPressed: _busy ? null : _pick,
                ),
                Text(
                  _pickedName ?? 'nie wybrano pliku',
                  style: AaText.body(p).copyWith(color: _pickedName == null ? p.muted : p.body),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ConstrainedBox(
              constraints: fieldWidth,
              child: AaField(
                label: 'Hasło do klucza głównego',
                controller: _confirmPw,
                obscure: true,
                enabled: !_busy,
                autofillHints: const [],
                onSubmitted: (_) => _confirm(),
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                AaButton(
                  label: 'Sprawdź i uruchom',
                  busyLabel: 'Uruchamianie step-ca… (do 2 minut)',
                  busy: _busy,
                  onPressed: _confirm,
                ),
                AaButton(label: 'Zacznij od nowa', kind: AaButtonKind.secondary, onPressed: _busy ? null : _cancel),
              ],
            ),
            if (_error != null) ...[const SizedBox(height: 16), AaError(_error!)],
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 1000
          ? Column(children: [form, const SizedBox(height: 24), about])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: form),
                const SizedBox(width: 24),
                Expanded(flex: 2, child: about),
              ],
            ),
    );
  }
}
