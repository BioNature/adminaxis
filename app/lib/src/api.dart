import 'package:connectrpc/connect.dart';
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as protocol;

import '../gen/adminaxis/v1/auth.connect.client.dart';
import '../gen/adminaxis/v1/change_request.connect.client.dart';
import '../gen/adminaxis/v1/directory.connect.client.dart';
import '../gen/adminaxis/v1/role.connect.client.dart';
import '../gen/adminaxis/v1/user.connect.client.dart';
import 'http_io.dart' if (dart.library.js_interop) 'http_web.dart' as http;

/// The panel's only way to the Control Plane: the same Connect API the CLI
/// uses. The browser keeps the session in an HttpOnly cookie set by Login,
/// so the panel never sees the token.
class Api {
  Api([String? baseUrl])
    : _transport = protocol.Transport(
        baseUrl: baseUrl ?? http.defaultBaseUrl(),
        codec: const ProtoCodec(),
        httpClient: http.createClient(),
      );

  final Transport _transport;

  AuthServiceClient get auth => AuthServiceClient(_transport);
  UserServiceClient get users => UserServiceClient(_transport);
  ChangeRequestServiceClient get requests => ChangeRequestServiceClient(_transport);
  DirectoryServiceClient get directory => DirectoryServiceClient(_transport);
  RoleServiceClient get roles => RoleServiceClient(_transport);
}

/// Server message for a temporary password (Login → failed_precondition).
const passwordChangeRequired = 'password_change_required';

bool isPasswordChangeRequired(Object e) =>
    e is ConnectException && e.code == Code.failedPrecondition && e.message == passwordChangeRequired;

bool isUnauthenticated(Object e) => e is ConnectException && e.code == Code.unauthenticated;

/// Turns an API error into a sentence for the person at the screen. The API
/// speaks English, like for the CLI (cmd/adminaxis/client.go: explain).
String explain(Object e, {bool passwordChange = false}) {
  if (e is! ConnectException) {
    return 'Nieoczekiwany błąd: $e';
  }
  final msg = e.message;
  switch (e.code) {
    case Code.unauthenticated:
      if (msg == 'invalid username or password') {
        return passwordChange ? 'Obecne hasło jest nieprawidłowe.' : 'Nieprawidłowy login lub hasło.';
      }
      return 'Sesja wygasła. Zaloguj się ponownie.';
    case Code.permissionDenied:
      if (msg.contains('only account 0 can log in')) {
        return 'Baza użytkowników nie jest jeszcze skonfigurowana – na razie może się logować tylko konto 0 (admin).';
      }
      switch (msg) {
        case 'account disabled':
          return 'Konto jest wyłączone.';
        case 'account locked':
          return 'Konto jest zablokowane po zbyt wielu błędnych hasłach. Spróbuj później albo poproś administratora o odblokowanie.';
        case 'account has no AdminAxis role':
          return 'To konto nie ma roli AdminAxis, więc nie może się logować. Rolę nadaje administrator.';
      }
      return _translate(msg) ?? 'Brak uprawnień.';
    case Code.unavailable:
    case Code.deadlineExceeded:
      switch (msg) {
        case 'external directory unavailable':
          return 'Katalog użytkowników (Active Directory) nie odpowiada. Spróbuj za chwilę.';
        case 'user directory unavailable':
          return 'Katalog użytkowników nie odpowiada. Spróbuj za chwilę.';
        case 'session store unavailable':
        case 'role store unavailable':
        case 'change request store unavailable':
          return 'Baza danych AdminAxis nie odpowiada. Spróbuj za chwilę.';
      }
      return 'Brak połączenia z serwerem AdminAxis. Sprawdź sieć i spróbuj ponownie.';
    case Code.unknown:
    case Code.internal:
      return 'Błąd serwera AdminAxis. Spróbuj ponownie.';
    default:
      return _translate(msg) ?? msg;
  }
}

/// A server message in Polish (the message itself when unknown).
String explainMessage(String msg) => _translate(msg) ?? msg;

String? _translate(String msg) {
  for (final (re, pl) in _messages) {
    final m = re.firstMatch(msg);
    if (m != null) {
      return pl.replaceAllMapped(RegExp(r'\$(\d)'), (g) => m.group(int.parse(g.group(1)!)) ?? '');
    }
  }
  return null;
}

final _messages = <(RegExp, String)>[
  // Managing accounts (UserService).
  (
    RegExp(r'^e-mail domain is not a valid domain name.*'),
    'Domena adresów e-mail musi być nazwą domeny, np. firma.pl.',
  ),
  (RegExp(r'^given_name, surname and email are required$'), 'Imię, nazwisko i e-mail są obowiązkowe.'),
  (
    RegExp(r'^the name has no letters to make a login of$'),
    'Z tego imienia i nazwiska nie da się zrobić loginu – wpisz login.',
  ),
  (RegExp(r'^no free login found for this name.*'), 'Nie znaleziono wolnego loginu dla tej osoby – wpisz login.'),
  (RegExp(r'^separator must be .*'), 'Znak między częściami loginu: kropka, podkreślenie, łącznik albo nic.'),
  (
    RegExp(r'^letters of a name part must be 0 \(whole\) to (\d+)$'),
    r'Liczba liter imienia lub nazwiska: od 1 do $1 albo całe.',
  ),
  (RegExp(r'^number digits must be 1 or 2$'), 'Numer powtórki: jedna albo dwie cyfry.'),
  (RegExp(r'^first number must be 1 or 2$'), 'Pierwsza powtórka: z numerem 1 albo 2.'),
  (RegExp(r'^user "(.*)" already exists$'), r'Konto „$1” już istnieje – wybierz inny login.'),
  (
    RegExp(r'^username must start .*'),
    'Login musi zaczynać się małą literą i zawierać tylko a-z, 0-9, „.”, „_” lub „-” (najwyżej 32 znaki).',
  ),
  (
    RegExp(r'^username in Active Directory has at most 20 characters$'),
    'Login w Active Directory może mieć najwyżej 20 znaków.',
  ),
  (RegExp(r'^username is required$'), 'Podaj login.'),
  (RegExp(r'^email is not a valid address$'), 'Nieprawidłowy adres e-mail.'),
  (RegExp(r'^display_name cannot be empty$'), 'Nazwa wyświetlana nie może być pusta.'),
  (
    RegExp(r'^account "(.*)" is protected.*'),
    r'Konto „$1” jest chronione – AdminAxis nie zmienia konta 0, konta serwisowego ani uprzywilejowanych kont domeny (np. administratorów).',
  ),
  (
    RegExp(r'^account "(.*)" must be disabled before it is deleted$'),
    r'Konto „$1” jest włączone – najpierw je wyłącz.',
  ),
  (RegExp(r'^no such organizational unit in the start branch$'), 'Nie ma takiej jednostki (OU) w gałęzi startowej.'),
  (
    RegExp(r'^group (.*) does not exist in the directory.*'),
    r'W domenie nie ma grupy $1 – trzeba ją założyć w gałęzi startowej (robi to skrypt ad-delegation.ps1).',
  ),
  (
    RegExp(r'^department must be one line of at most (\d+) characters$'),
    r'Dział – najwyżej $1 znaków, w jednej linii.',
  ),
  (RegExp(r'^company must be one line of at most (\d+) characters$'), r'Firma – najwyżej $1 znaków, w jednej linii.'),
  (
    RegExp(r'^display_name must be one line of at most (\d+) characters$'),
    r'Nazwa wyświetlana – najwyżej $1 znaków, w jednej linii.',
  ),
  (RegExp(r'^email must be one line of at most (\d+) characters$'), r'E-mail – najwyżej $1 znaków.'),
  (RegExp(r'^you cannot do this to your own account$'), 'Tego nie możesz zrobić własnemu kontu.'),
  (RegExp(r'^account 0 is not changed here.*'), 'Konta 0 nie zmienia się w panelu.'),
  (
    RegExp(r'^accounts with role AAAdmin can be changed only by SuperAdmin.*'),
    'Konta z rolą AAAdmin zmienia tylko konto 0 (admin).',
  ),
  (
    RegExp(r'^(.*) has permissions you do not have; you cannot change this account$'),
    r'$1 ma uprawnienia, których nie masz – nie możesz zmieniać tego konta.',
  ),
  (
    RegExp(r'^role AAAdmin can be granted or taken away only by SuperAdmin.*'),
    'Rolę AAAdmin nadaje i odbiera tylko konto 0 (admin).',
  ),
  (
    RegExp(r'^you may not grant or take away role "(.*)": .*'),
    r'Nie możesz nadać ani odebrać roli „$1” – ma uprawnienia, których nie masz.',
  ),
  (RegExp(r'^unknown role "(.*)".*'), r'Nie ma roli „$1”.'),
  // Connecting Active Directory (DirectoryService.ConfigureDirectory).
  (
    RegExp(r'^active directory test failed: certificate of (.*) was issued by "(.*)", which is not trusted.*'),
    r'Certyfikat kontrolera $1 wystawiło CA „$2”, któremu AdminAxis nie ufa. Dodaj plik certyfikatu tego CA.',
  ),
  (
    RegExp(r'^active directory test failed: certificate of (.*) is for (.*), not "(.*)".*'),
    r'Certyfikat kontrolera $1 jest wystawiony na $2, a nie na „$3”. Wpisz jedną z tych nazw w polu „Nazwa w certyfikacie”.',
  ),
  (
    RegExp(r'^active directory test failed: certificate of (.*) not accepted: (.*)'),
    r'Certyfikat kontrolera $1 nie został przyjęty: $2',
  ),
  (
    RegExp(r'^active directory test failed: service account login refused.*'),
    'Kontroler odrzucił logowanie konta serwisowego. Sprawdź login i hasło.',
  ),
  (
    RegExp(r'^active directory test failed: start branch "(.*)" not found$'),
    r'Nie ma gałęzi startowej „$1”. Sprawdź jej zapis.',
  ),
  (
    RegExp(r'^active directory test failed: cannot search the start branch: (.*)'),
    r'Nie da się przeszukać gałęzi startowej: $1',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS\): no answer.*'),
    r'Kontroler $1 nie odpowiada (wyłączony, zły adres albo blokuje go zapora).',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS\): connection refused.*'),
    r'Kontroler $1 odrzuca połączenie: serwer działa, ale usługa LDAPS na tym porcie nie odpowiada.',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS\): unknown host name'),
    r'Nieznana nazwa kontrolera $1. Sprawdź adres albo DNS.',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS\): no route.*'),
    r'Brak drogi do kontrolera $1. Sprawdź sieć.',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS\): (.*)'),
    r'Nie mogę połączyć się z kontrolerem $1 przez LDAPS: $2',
  ),
  (RegExp(r'^active directory test failed: (.*)'), r'Test połączenia z Active Directory nie powiódł się: $1'),
  (
    RegExp(r'^active directory: start branch must be a DN.*'),
    'Gałąź startowa musi być zapisana jako DN, np. OU=Biuro,OU=Firma,DC=firma,DC=lan.',
  ),
  (RegExp(r'^active directory: service account and its password are required$'), 'Podaj konto serwisowe i jego hasło.'),
  (RegExp(r'^active directory: address is required$'), 'Podaj adres kontrolera domeny.'),
  (RegExp(r'^active directory: address "(.*)" has no host$'), r'Adres „$1” nie zawiera nazwy ani IP kontrolera.'),
  (RegExp(r'^active directory: CA certificate.*'), 'Wybrany plik nie jest certyfikatem (oczekiwany PEM albo DER).'),
  (RegExp(r'^active directory: (.*)'), r'Active Directory: $1'),
  (
    RegExp(r'^user directory already configured.*'),
    'Baza użytkowników jest już wybrana. Zmiana trybu to osobna migracja.',
  ),
  (RegExp(r'^username and password are required$'), 'Wpisz login i hasło.'),
  (RegExp(r'^username, current and new password are required$'), 'Wypełnij wszystkie pola.'),
  (RegExp(r'^new password must differ from the current one$'), 'Nowe hasło musi być inne niż obecne.'),
  (RegExp(r'^password must have at least (\d+) characters$'), r'Hasło musi mieć co najmniej $1 znaków.'),
  (
    RegExp(r'^password does not meet the domain password policy$'),
    'Hasło nie spełnia zasad haseł domeny: jest za krótkie, za proste albo było już używane. '
        'Jeśli hasło zmieniono niedawno, domena może jeszcze nie pozwalać na kolejną zmianę – wtedy poproś administratora o reset.',
  ),
  (RegExp(r'^current password is wrong$'), 'Obecne hasło jest nieprawidłowe.'),
  (RegExp(r'^this password cannot be changed in AdminAxis$'), 'Tego hasła nie zmienia się w AdminAxis.'),
  (
    RegExp(r'^the directory refused the change$'),
    'Katalog użytkowników odrzucił zmianę. Poproś administratora o sprawdzenie.',
  ),
  (
    RegExp(r'^mobile may contain only digits.*$'),
    'Numer komórki może zawierać tylko cyfry, spacje, „+”, „-” i nawiasy.',
  ),
  (RegExp(r'^mobile must be one line of at most (\d+) characters$'), r'Numer komórki – najwyżej $1 znaków.'),
  (RegExp(r'^given_name must be one line of at most (\d+) characters$'), r'Imię – najwyżej $1 znaków, w jednej linii.'),
  (
    RegExp(r'^surname must be one line of at most (\d+) characters$'),
    r'Nazwisko – najwyżej $1 znaków, w jednej linii.',
  ),
  (
    RegExp(r'^title must be one line of at most (\d+) characters$'),
    r'Stanowisko – najwyżej $1 znaków, w jednej linii.',
  ),
  (RegExp(r'^permission "(.*)" required$'), r'Brak uprawnienia „$1” – poproś administratora o odpowiednią rolę.'),
  (RegExp(r'^field "(.*)" cannot be changed by yourself$'), 'Tego pola nie zmieniasz sam – zgłoś zmianę.'),
  (RegExp(r'^field "(.*)" cannot be requested.*'), 'Zgłoszenie dotyczy tylko imienia, nazwiska i stanowiska.'),
  (RegExp(r'^nothing to change: .*'), 'Nic się nie zmienia – podane wartości są już takie same.'),
  (
    RegExp(r'^you already have a pending change request; .*'),
    'Masz już zgłoszenie czekające na decyzję. Możesz je wycofać i złożyć nowe.',
  ),
  (RegExp(r'^change request not found$'), 'Nie ma takiego zgłoszenia.'),
  (RegExp(r'^change request is no longer pending$'), 'To zgłoszenie jest już rozpatrzone albo wycofane.'),
  (RegExp(r'^comment is longer than (\d+) characters$'), r'Komentarz może mieć najwyżej $1 znaków.'),
  (RegExp(r'^account 0 has no profile to change$'), 'Konto 0 nie ma danych osobowych do zmiany.'),
  (
    RegExp(r'^accounts are managed in the external directory.*'),
    'Konta są zarządzane w katalogu zewnętrznym, nie w AdminAxis.',
  ),
  (RegExp(r'^user directory not configured$'), 'Baza użytkowników nie jest jeszcze skonfigurowana.'),
  (
    RegExp(r'^the service account may not make this change.*'),
    'Konto serwisowe AdminAxis nie ma prawa do tej zmiany w katalogu. Poproś administratora o sprawdzenie.',
  ),
];
