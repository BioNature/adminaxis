import 'package:connectrpc/connect.dart';
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as protocol;

import '../gen/adminaxis/v1/auth.connect.client.dart';
import '../gen/adminaxis/v1/change_request.connect.client.dart';
import '../gen/adminaxis/v1/certificate.connect.client.dart';
import '../gen/adminaxis/v1/directory.connect.client.dart';
import '../gen/adminaxis/v1/mail.connect.client.dart';
import '../gen/adminaxis/v1/password_reset.connect.client.dart';
import '../gen/adminaxis/v1/role.connect.client.dart';
import '../gen/adminaxis/v1/sms.connect.client.dart';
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
  SmsServiceClient get sms => SmsServiceClient(_transport);
  CertificateServiceClient get certificates => CertificateServiceClient(_transport);
  MailServiceClient get mail => MailServiceClient(_transport);
  PasswordResetServiceClient get passwordReset => PasswordResetServiceClient(_transport);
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
        case 'sms runner not deployed on this server':
          return 'Na serwerze nie ma kontenera modułu SMS. Zainstaluj AdminAxis ponownie albo uruchom na serwerze: sudo adminaxis sms deploy.';
        case 'sms runner unavailable':
          return 'Kontener modułu SMS nie odpowiada. Sprawdź serwer AdminAxis i spróbuj ponownie.';
        case 'session store unavailable':
        case 'role store unavailable':
        case 'change request store unavailable':
        case 'sms store unavailable':
        case 'password reset store unavailable':
        case 'mail settings store unavailable':
          return 'Baza danych AdminAxis nie odpowiada. Spróbuj za chwilę.';
      }
      if (msg == 'sending e-mail failed') return 'Wysłanie e-maila się nie udało. Spróbuj ponownie.';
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
  // Password reset (PasswordResetService) and outgoing mail (MailService).
  (
    RegExp(r'^temporary passwords were replaced by links sent by e-mail.*'),
    'Haseł tymczasowych już nie ma – wyślij link do hasła albo ustaw hasło stałe, które wpisze sama osoba.',
  ),
  (
    RegExp(r'^outgoing mail is not set up.*'),
    'Poczta wychodząca nie jest ustawiona – robi to konto 0 (kafelek Poczta).',
  ),
  (
    RegExp(r'^the account has no e-mail address: fill it in first$'),
    'Konto nie ma adresu e-mail – najpierw go uzupełnij.',
  ),
  (RegExp(r'^the account is disabled: enable it first$'), 'Konto jest wyłączone – najpierw je włącz.'),
  (
    RegExp(r'^AdminAxis may not change the password of this account$'),
    'AdminAxis nie może zmieniać hasła tego konta (np. administratora domeny).',
  ),
  (
    RegExp(r'^at most (\d+) links an hour for one account.*'),
    r'Najwyżej $1 linków na godzinę dla jednego konta – spróbuj później.',
  ),
  (RegExp(r'^too many attempts; try again later$'), 'Za dużo prób. Spróbuj później.'),
  (RegExp(r'^password reset by SMS is not available$'), 'Ustawienie hasła kodem SMS nie jest teraz dostępne.'),
  (RegExp(r'^wrong or expired code$'), 'Zły albo nieważny kod.'),
  (RegExp(r'^username and code are required$'), 'Wpisz login i kod.'),
  (
    RegExp(r'^the link has expired or was already used$'),
    'Link wygasł albo został już użyty. Poproś administratora o nowy.',
  ),
  (RegExp(r'^choose the encryption: .*'), 'Wybierz szyfrowanie.'),
  (RegExp(r'^SMTP server must be a name or an address.*'), 'Serwer SMTP to nazwa albo adres, np. smtp.firma.pl.'),
  (RegExp(r'^port must be between 1 and 65535$'), 'Port musi być liczbą od 1 do 65535.'),
  (RegExp(r'^sender address is not valid.*'), 'Nieprawidłowy adres nadawcy, np. adminaxis@firma.pl.'),
  (RegExp(r'^sender name or login is too long.*'), 'Nazwa nadawcy albo login są za długie.'),
  (
    RegExp(r'^a login needs an encrypted connection.*'),
    'Logowanie wymaga szyfrowanego połączenia (STARTTLS albo TLS).',
  ),
  (RegExp(r'^SMTP password is required with a login$'), 'Wpisz hasło do serwera SMTP.'),
  (
    RegExp(r'^the saved SMTP password cannot be decrypted.*'),
    'Nie da się odszyfrować zapisanego hasła SMTP – wpisz je ponownie.',
  ),
  (RegExp(r'^panel address must look like .*'), 'Adres panelu musi wyglądać tak: https://adminaxis.firma.lan:8443.'),
  (
    RegExp(r'^cannot connect to the SMTP server.*'),
    'Nie można połączyć się z serwerem SMTP. Sprawdź nazwę, port i szyfrowanie.',
  ),
  (
    RegExp(r'^encrypted connection with the SMTP server failed.*'),
    'Szyfrowane połączenie z serwerem SMTP się nie udało. Sprawdź szyfrowanie i certyfikat serwera.',
  ),
  (RegExp(r'^the SMTP server refused the login.*'), 'Serwer SMTP odrzucił logowanie. Sprawdź login i hasło.'),
  (
    RegExp(r'^the SMTP server refused the message.*'),
    'Serwer SMTP odrzucił wiadomość. Sprawdź adres nadawcy i odbiorcy.',
  ),
  (RegExp(r'^recipient address is not valid$'), 'Nieprawidłowy adres odbiorcy.'),
  // SMS module (SmsService).
  (RegExp(r'^sms test failed: (.*)'), r'Testowy SMS nie został wysłany: $1'),
  (RegExp(r'^gateway address is required$'), 'Podaj adres bramki.'),
  (
    RegExp(r'^gateway address must be .*'),
    'Adres bramki to jedno słowo (IP, nazwa albo adres URL), najwyżej 255 znaków.',
  ),
  (RegExp(r'^login must be one line of at most (\d+) characters$'), r'Login – najwyżej $1 znaków, w jednej linii.'),
  (RegExp(r'^password must be one line of at most (\d+) characters$'), r'Hasło – najwyżej $1 znaków, w jednej linii.'),
  (RegExp(r'^test phone number is not valid$'), 'Nieprawidłowy numer telefonu do testu.'),
  (
    RegExp(r'^there is no active setup to keep the script or password from$'),
    'Moduł nie był jeszcze zainicjalizowany – wybierz plik skryptu i wpisz hasło.',
  ),
  (RegExp(r'^the script file is required$'), 'Wybierz plik skryptu (.py).'),
  (RegExp(r'^the script is larger than 256 KiB$'), 'Skrypt jest większy niż 256 KiB.'),
  (RegExp(r'^the script must be a Python text file \(UTF-8\)$'), 'Skrypt musi być plikiem tekstowym Pythona (UTF-8).'),
  (RegExp(r'^the script must be a \.py file$'), 'Skrypt musi być plikiem .py.'),
  (RegExp(r'^the script file name is too long$'), 'Za długa nazwa pliku skryptu.'),
  (RegExp(r'^no sms setup is waiting for a code$'), 'Żadna inicjalizacja nie czeka na kod – zacznij od nowa.'),
  (RegExp(r'^the sms code has expired; .*'), 'Kod wygasł – zacznij inicjalizację od nowa.'),
  (RegExp(r'^too many wrong codes; .*'), 'Za dużo błędnych kodów – inicjalizacja przerwana. Zacznij od nowa.'),
  (RegExp(r'^wrong sms code \((\d+) attempts left\)$'), r'Błędny kod. Pozostało prób: $1.'),
  (
    RegExp(r'^the stored gateway password cannot be decrypted; .*'),
    'Nie da się odszyfrować zapisanego hasła bramki – zainicjalizuj moduł SMS ponownie.',
  ),
  (RegExp(r'^the sms module is not initialized$'), 'Moduł SMS nie jest zainicjalizowany – robi to konto 0 (admin).'),
  (RegExp(r'^the message is empty$'), 'Wpisz treść wiadomości.'),
  (RegExp(r'^the message is longer than (\d+) characters$'), r'Treść może mieć najwyżej $1 znaków.'),
  (RegExp(r'^the message contains control characters$'), 'Treść zawiera niedozwolone znaki.'),
  (RegExp(r'^user "(.*)" has no mobile number$'), r'„$1” nie ma wpisanego numeru komórki.'),
  (RegExp(r'^mobile number of "(.*)" is not valid$'), r'Numer komórki „$1” w katalogu jest nieprawidłowy.'),
  (RegExp(r'^"(.*)" is not a valid phone number$'), r'„$1” to nieprawidłowy numer telefonu.'),
  (RegExp(r'^no recipients$'), 'Wybierz odbiorców albo wpisz numery.'),
  (RegExp(r'^at most (\d+) recipients at once$'), r'Najwyżej $1 odbiorców naraz.'),
  (RegExp(r'^another SMS is being sent; try again$'), 'Trwa wysyłanie innego SMS-a – spróbuj za chwilę.'),
  (RegExp(r'^user "(.*)" not found$'), r'Nie ma konta „$1”.'),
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
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS?\): no answer.*'),
    r'Kontroler $1 nie odpowiada (wyłączony, zły adres albo blokuje go zapora).',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \((LDAPS?)\): connection refused.*'),
    r'Kontroler $1 odrzuca połączenie: serwer działa, ale usługa $2 na tym porcie nie odpowiada.',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS?\): unknown host name'),
    r'Nieznana nazwa kontrolera $1. Sprawdź adres albo DNS.',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \(LDAPS?\): no route.*'),
    r'Brak drogi do kontrolera $1. Sprawdź sieć.',
  ),
  (
    RegExp(r'^active directory test failed: cannot connect to (.*) \((LDAPS?)\): (.*)'),
    r'Nie mogę połączyć się z kontrolerem $1 przez $2: $3',
  ),
  (
    RegExp(r'^active directory test failed: controller requires an encrypted or signed connection.*'),
    'Kontroler wymaga połączenia szyfrowanego albo podpisanego (podpisywanie LDAP), więc zwykły LDAP nie zadziała. '
        'Użyj LDAPS.',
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
  (RegExp(r'^certificate authority is already active$'), 'Urząd certyfikacji już działa.'),
  (RegExp(r'^domain is not a valid DNS name.*'), 'To nie jest poprawna nazwa domeny, np. firma.lan.'),
  (RegExp(r'^domain is required$'), 'Podaj domenę firmy, np. firma.lan.'),
  (
    RegExp(r"^with Active Directory the domain is the directory's: (.*)"),
    r'Przy Active Directory domeną urzędu jest domena AD: $1.',
  ),
  (
    RegExp(r'^root key password must have at least (\d+) characters$'),
    r'Hasło do klucza głównego musi mieć co najmniej $1 znaków.',
  ),
  (RegExp(r'^root key password is too long$'), 'Hasło do klucza głównego jest za długie.'),
  (
    RegExp(r'^no certificate authority initialization is waiting.*'),
    'Nic nie czeka na potwierdzenie – zacznij inicjalizację od nowa.',
  ),
  (
    RegExp(r'^the file is not a private key \(PEM\)$'),
    'Wybrany plik nie jest plikiem klucza prywatnego. Wskaż plik pobrany w kroku 2.',
  ),
  (RegExp(r'^wrong password for the root key$'), 'Złe hasło do klucza głównego.'),
  (
    RegExp(r'^the file is not the root key of this certificate authority$'),
    'To nie jest klucz główny tego urzędu certyfikacji (inny plik, np. z wcześniejszej próby?).',
  ),
  (
    RegExp(r'^certificate authority is active, but step-ca could not be started.*'),
    'Urząd certyfikacji jest aktywny, ale step-ca nie wystartował. Na serwerze: sudo adminaxis ca deploy',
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
    RegExp(r'^passwords cannot be set over an unencrypted directory connection.*'),
    'Połączenie z Active Directory jest bez szyfrowania (LDAP), a przez takie połączenie domena nie przyjmuje haseł. '
        'Zakładanie kont, reset i zmiana hasła wymagają LDAPS. Własne hasło zmienisz też w Windows (Ctrl+Alt+Del).',
  ),
  (
    RegExp(r'^the service account may not make this change.*'),
    'Konto serwisowe AdminAxis nie ma prawa do tej zmiany w katalogu. Poproś administratora o sprawdzenie.',
  ),
];
