#!/usr/bin/env python3
"""
Skrypt do wysyłania SMS-ów przez panel www routera Huawei B593-s22.
Wykorzystuje legacy CGI interface z RSA-encrypted logowaniem.

Skrypt spełnia standard skryptów SMS AdminAxis (sms/README.md):
    python3 send_sms.py --address ADRES --message TREŚĆ --phone NUMER [NUMER ...]
    login i hasło panelu routera: zmienne SMS_LOGIN (domyślnie: admin) i SMS_PASSWORD
    wynik na stdout, jedna linia na numer: "OK <numer>" albo "FAIL <numer> <powód>"
    kod wyjścia 0 = wszystkie wiadomości wysłane

Komunikaty dla człowieka (postęp, logi) idą na stderr.

Użycie ręczne:
    SMS_PASSWORD=haslo python3 send_sms.py --address ADRES-ROUTERA -p +48600100200 -m "Treść"
    SMS_PASSWORD=haslo python3 send_sms.py --address ADRES-ROUTERA -p 600100200 -m "Test" -v
"""

import argparse
import base64
import logging
import os
import re
import sys
import time
from datetime import datetime
from typing import Optional

try:
    import requests
except ImportError:
    print("BŁĄD: Brak modułu 'requests'. Zainstaluj go:", file=sys.stderr)
    print("  pip install requests", file=sys.stderr)
    sys.exit(1)

try:
    from Crypto.PublicKey import RSA
    from Crypto.Cipher import PKCS1_v1_5
except ImportError:
    print("BŁĄD: Brak modułu 'pycryptodome'. Zainstaluj go:", file=sys.stderr)
    print("  pip install pycryptodome", file=sys.stderr)
    sys.exit(1)


# ---------------------------------------------------------------------------
# Konfiguracja domyślna
# ---------------------------------------------------------------------------
# Adres routera nie ma wartości domyślnej – zawsze podaje go --address.
DEFAULT_USERNAME = os.environ.get("SMS_LOGIN") or "admin"
DEFAULT_PASSWORD = os.environ.get("SMS_PASSWORD", "")

# Stały klucz publiczny RSA wbudowany w firmware B593-s22
RSA_MODULUS = (
    "BEB90F8AF5D8A7C7DA8CA74AC43E1EE8A48E6860C0D46A5D690BEA082E3A74E1"
    "571F2C58E94EE339862A49A811A31BB4A48F41B3BCDFD054C3443BB610B5418B"
    "3CBAFAE7936E1BE2AFD2E0DF865A6E59C2B8DF1E8D5702567D0A9650CB07A43D"
    "E39020969DF0997FCA587D9A8AE4627CF18477EC06765DF3AA8FB459DD4C9AF3"
)
RSA_EXPONENT = 0x10001


# ---------------------------------------------------------------------------
# Kolory terminala
# ---------------------------------------------------------------------------
class Colors:
    """ANSI escape codes — wyłączane jeśli stderr nie jest terminalem."""
    _enabled = sys.stderr.isatty()

    RESET  = "\033[0m"  if _enabled else ""
    RED    = "\033[91m" if _enabled else ""
    GREEN  = "\033[92m" if _enabled else ""
    YELLOW = "\033[93m" if _enabled else ""
    CYAN   = "\033[96m" if _enabled else ""
    BOLD   = "\033[1m"  if _enabled else ""


def ok(msg: str) -> None:
    print(f"{Colors.GREEN}✔ {msg}{Colors.RESET}", file=sys.stderr)


def warn(msg: str) -> None:
    print(f"{Colors.YELLOW}⚠ {msg}{Colors.RESET}", file=sys.stderr)


def err(msg: str) -> None:
    print(f"{Colors.RED}✘ {msg}{Colors.RESET}", file=sys.stderr)


def info(msg: str) -> None:
    print(f"{Colors.CYAN}ℹ {msg}{Colors.RESET}", file=sys.stderr)


# ---------------------------------------------------------------------------
# Klasa główna
# ---------------------------------------------------------------------------
class HuaweiB593SMS:
    """Klient SMS dla routera Huawei B593-s22 (legacy CGI interface)."""

    def __init__(
        self,
        host: str,
        username: str = DEFAULT_USERNAME,
        password: str = DEFAULT_PASSWORD,
        timeout: int = 30,
    ):
        self.base_url = f"http://{host}"
        self.host = host
        self.username = username
        self.password = password
        self.timeout = timeout
        self.session = requests.Session()
        self.session.headers.update({
            "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36",
            "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
            "Accept-Language": "pl-PL,pl;q=0.9,en;q=0.8",
            "Referer": f"http://{host}/",
        })
        self.logged_in = False
        # Powód ostatniego niepowodzenia (do linii "FAIL <numer> <powód>").
        self.last_error = ""
        self.logger = logging.getLogger("HuaweiB593SMS")

        # Przygotuj klucz RSA
        n = int(RSA_MODULUS, 16)
        self._rsa_key = RSA.construct((n, RSA_EXPONENT))

    # ----- helpers --------------------------------------------------------

    def _url(self, path: str) -> str:
        if path.startswith("http"):
            return path
        return f"{self.base_url}/{path.lstrip('/')}"

    def _rsa_encrypt_password(self) -> str:
        """Szyfruje hasło RSA PKCS#1 v1.5 + base64 (tak jak robi rsa.js)."""
        cipher = PKCS1_v1_5.new(self._rsa_key)
        encrypted = cipher.encrypt(self.password.encode("utf-8"))
        return base64.b64encode(encrypted).decode("utf-8")

    @staticmethod
    def _calc_utf8_len(text: str) -> str:
        """Oblicza długość tekstu w bajtach UTF-8 (jak CalcUTF8Len w JS)."""
        return str(len(text.encode("utf-8")))

    # ----- Reachability ---------------------------------------------------

    def check_reachable(self) -> bool:
        """Sprawdza czy router jest dostępny."""
        self.logger.info("Sprawdzanie dostępności routera %s ...", self.base_url)
        try:
            resp = self.session.get(self.base_url, timeout=self.timeout)
            if resp.status_code == 200:
                self.logger.debug("Router dostępny (HTTP %d)", resp.status_code)
                return True
            self.logger.warning("Router zwrócił HTTP %d", resp.status_code)
            return False
        except requests.RequestException as exc:
            self.logger.error("Brak połączenia z routerem: %s", exc)
            return False

    # ----- Login ----------------------------------------------------------

    def _init_cookies(self) -> None:
        """Ustawia początkowe cookies wymagane przez legacy interface."""
        self.session.cookies.set("SessionID_R3", "0", domain=self.host, path="/")
        self.session.cookies.set("FirstMenu", "Admin_0", domain=self.host, path="/")
        self.session.cookies.set("SecondMenu", "Admin_0_0", domain=self.host, path="/")
        self.session.cookies.set("ThirdMenu", "Admin_0_0_0", domain=self.host, path="/")
        self.session.cookies.set("Language", "pl", domain=self.host, path="/")
        self.logger.debug("Ustawiono początkowe cookies sesji")

    def _set_sms_menu_cookies(self) -> None:
        """Ustawia cookies menu dla strony SMS (message.asp = Admin_0_5_1)."""
        self.session.cookies.set("FirstMenu", "Admin_0", domain=self.host, path="/")
        self.session.cookies.set("SecondMenu", "Admin_0_5", domain=self.host, path="/")
        self.session.cookies.set("ThirdMenu", "Admin_0_5_1", domain=self.host, path="/")
        self.logger.debug("Ustawiono cookies menu SMS (Admin_0_5_1)")

    def login(self) -> bool:
        """Loguje się do panelu routera przez legacy CGI z szyfrowaniem RSA."""
        self.logger.info("Logowanie do routera jako '%s' ...", self.username)
        self._init_cookies()

        # Hasło szyfrowane RSA (tak jak robi to index.js -> MyRSAEncryptB64)
        encrypted_password = self._rsa_encrypt_password()
        self.logger.debug("Hasło zaszyfrowane RSA (długość b64: %d)", len(encrypted_password))

        # POST /index/login.cgi
        login_url = self._url("/index/login.cgi")
        login_data = {
            "Username": self.username,
            "Password": encrypted_password,
        }

        try:
            resp = self.session.post(
                login_url,
                data=login_data,
                timeout=self.timeout,
                allow_redirects=True,
            )
            self.logger.debug(
                "Login response: HTTP %d, len=%d",
                resp.status_code, len(resp.text),
            )
        except requests.RequestException as exc:
            self.logger.error("Błąd logowania: %s", exc)
            return False

        # Sprawdź cookie SessionID_R3
        session_id = self.session.cookies.get("SessionID_R3", "0")

        if resp.status_code == 200 and session_id != "0":
            self.logger.info("Zalogowano pomyślnie (SessionID_R3=%s)", session_id)
            self.logged_in = True

            # Sprawdź czy redirect prowadzi na overview (sukces) czy login (błąd)
            if "overview.asp" in resp.text:
                self.logger.debug("Redirect na overview.asp — login OK")
            elif "LoginError" in resp.text:
                self.logger.warning("Strona logowania zwrócona ponownie — hasło może być złe")
                self.logged_in = False
                return False

            return True
        else:
            self.logger.error(
                "Logowanie nie powiodło się (HTTP %d, SessionID_R3=%s)",
                resp.status_code, session_id,
            )
            return False

    # ----- Send SMS -------------------------------------------------------

    def send_sms(self, phone: str, message: str) -> bool:
        """
        Wysyła SMS pod podany numer.

        Endpoint: POST /html/sms/sendSms.cgi?RequestFile=/html/sms/message.asp
        (JS używa URL względnego 'sendSms.cgi' — przeglądarka resolve'uje go
        względem /html/sms/message.asp, stąd pełna ścieżka /html/sms/sendSms.cgi)

        Parametry formularza (jak w message.js -> sendSMS):
          - Receivers: numer telefonu (z średnikiem na końcu)
          - SmsContent: treść wiadomości
          - EncodeType: typ kodowania (GSM7_default lub UNICODE)
          - LengthList: długość UTF-8
          - CurrentTime: data/czas

        Kody odpowiedzi (errcode w redirect URL):
          - 0: zapis draftu OK
          - 1: zapis draftu FAILED
          - 2: wysyłanie OK (SEC_SEND_SUCCESS)
          - 3: wysyłanie FAILED (SEC_SEND_FAILED)

        Args:
            phone: Numer telefonu odbiorcy (np. "+48600100200" lub "600100200").
            message: Treść wiadomości.

        Returns:
            True jeśli SMS został wysłany pomyślnie.
        """
        if not self.logged_in:
            self.logger.error("Nie jesteś zalogowany! Wywołaj login() najpierw.")
            self.last_error = "brak zalogowania do routera"
            return False

        self.logger.info("Wysyłanie SMS do %s ...", phone)

        # Ustaw cookies menu na stronę SMS
        self._set_sms_menu_cookies()

        # Przygotuj parametry jak w message.js sendSMS()
        # Receivers kończy się średnikiem (tak robi panel www)
        receivers = phone.strip()
        if not receivers.endswith(";"):
            receivers += ";"

        # Typ kodowania: UNICODE jeśli znaki spoza ASCII, inaczej GSM 7-bit
        has_unicode = any(ord(c) > 127 for c in message)
        encode_type = "UNICODE" if has_unicode else "GSM7_default"

        # Długość w bajtach UTF-8
        length_list = self._calc_utf8_len(message)

        # Aktualny czas
        now = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

        form_data = {
            "Receivers": receivers,
            "SmsContent": message,
            "EncodeType": encode_type,
            "LengthList": length_list,
            "CurrentTime": now,
        }

        # URL CGI: /html/sms/sendSms.cgi (względny do /html/sms/message.asp)
        send_url = self._url("/html/sms/sendSms.cgi?RequestFile=/html/sms/message.asp")

        self.logger.debug("POST %s", send_url)
        self.logger.debug("Form data: %s", {k: v[:50] if isinstance(v, str) else v for k, v in form_data.items()})

        # Ustaw Referer na stronę SMS (wymagane przez router)
        self.session.headers["Referer"] = self._url("/html/sms/message.asp")

        try:
            resp = self.session.post(
                send_url,
                data=form_data,
                timeout=60,  # Wysyłanie SMS może trwać dłużej
            )

            self.logger.debug(
                "Send response: HTTP %d, len=%d",
                resp.status_code, len(resp.text),
            )
            self.logger.debug("Response body: %s", resp.text[:500])

            if resp.status_code == 200:
                # Parsuj pageName z odpowiedzi JS redirect
                page_match = re.search(r"pageName\s*=\s*'([^']*)'", resp.text)
                page_name = page_match.group(1) if page_match else ""

                # Sprawdź errcode w pageName
                errcode_match = re.search(r"errcode=(\d+)", page_name)
                if errcode_match:
                    errcode = errcode_match.group(1)
                    if errcode == "2":
                        # SEC_SEND_SUCCESS
                        self.logger.info("SMS wysłany pomyślnie! (errcode=2)")
                        return True
                    elif errcode == "3":
                        # SEC_SEND_FAILED
                        self.logger.error("Wysyłanie SMS nie powiodło się (errcode=3)")
                        self.last_error = "router nie wysłał wiadomości (errcode=3)"
                        return False
                    elif errcode == "0":
                        # SEC_SAVE_DRAFT_SUCCESS (draft saved, not sent)
                        self.logger.warning("Wiadomość zapisana jako draft (errcode=0)")
                        self.last_error = "router zapisał wiadomość jako szkic zamiast ją wysłać"
                        return False
                    else:
                        self.logger.warning("Nieznany kod błędu: errcode=%s", errcode)
                        self.last_error = f"nieznany kod odpowiedzi routera (errcode={errcode})"
                        return False

                # Jeśli pageName = '/' → sesja wygasła
                if page_name == "/":
                    self.logger.error(
                        "Sesja wygasła — router odrzucił żądanie. "
                        "Sprawdź cookies i ścieżkę CGI."
                    )
                    self.last_error = "sesja w routerze wygasła"
                    return False

                # Jeśli redirect na message.asp bez errcode — niejasne
                if "message.asp" in page_name:
                    self.logger.info("SMS prawdopodobnie wysłany (redirect na message.asp)")
                    return True

                self.logger.warning("Nieoczekiwana odpowiedź: pageName='%s'", page_name)
                self.last_error = "nieoczekiwana odpowiedź routera"
                return False

            else:
                self.logger.error("Błąd HTTP %d przy wysyłaniu SMS", resp.status_code)
                self.last_error = f"router odpowiedział błędem HTTP {resp.status_code}"
                return False

        except requests.Timeout:
            self.logger.warning(
                "Timeout przy wysyłaniu SMS — router może nadal przetwarzać. "
                "Sprawdź skrzynkę wysłanych."
            )
            self.last_error = "router nie odpowiedział na czas (wiadomość mogła wyjść)"
            return False
        except requests.RequestException as exc:
            self.logger.error("Błąd wysyłania SMS: %s", exc)
            self.last_error = "błąd połączenia z routerem"
            return False

    # ----- Helpers: sprawdź skrzynkę --------------------------------------

    def get_sms_count(self) -> Optional[dict]:
        """Pobiera liczniki SMS z routera (Inbox, Outbox, Draft)."""
        try:
            resp = self.session.get(
                self._url("/api/sms/sms-count"), timeout=self.timeout
            )
            if resp.status_code == 200 and "<response>" in resp.text:
                counts = {}
                for tag in ["LocalInbox", "LocalOutbox", "LocalDraft", "LocalUnread"]:
                    match = re.search(f"<{tag}>(\\d+)</{tag}>", resp.text)
                    if match:
                        counts[tag] = int(match.group(1))
                return counts
        except requests.RequestException:
            pass
        return None

    # ----- Logout ---------------------------------------------------------

    def logout(self) -> None:
        """Wylogowuje z panelu routera."""
        if not self.logged_in:
            return
        try:
            self.session.get(
                self._url("/index/logout.cgi"), timeout=10
            )
            self.logger.debug("Wylogowano z routera")
        except requests.RequestException:
            pass
        finally:
            self.logged_in = False
            self.session.close()

    # ----- Context manager ------------------------------------------------

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_val, exc_tb):
        self.logout()
        return False


# ---------------------------------------------------------------------------
# CLI & tryb interaktywny
# ---------------------------------------------------------------------------

def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Wysyłanie SMS przez router Huawei B593-s22 (legacy CGI) – standard skryptów SMS AdminAxis",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "Przykłady:\n"
            '  %(prog)s --address ADRES-ROUTERA -p +48600100200 -m "Cześć!"\n'
            '  %(prog)s --address ADRES-ROUTERA -p +48111222333 +48444555666 -m "Wiadomość grupowa"\n'
            "\n"
            "Zmienne środowiskowe:\n"
            "  SMS_LOGIN    — login panelu routera (domyślnie: admin)\n"
            "  SMS_PASSWORD — hasło panelu routera\n"
            "\n"
            "Wynik (stdout): jedna linia na numer – OK <numer> albo FAIL <numer> <powód>.\n"
        ),
    )
    parser.add_argument(
        "-a", "--address", "-H", "--host",
        dest="address",
        required=True,
        help="Adres routera (IP albo nazwa), np. ADRES-ROUTERA",
    )
    parser.add_argument(
        "-u", "--username",
        default=DEFAULT_USERNAME,
        help="Login panelu routera (lub ustaw SMS_LOGIN; domyślnie: admin)",
    )
    parser.add_argument(
        "-P", "--password",
        default=DEFAULT_PASSWORD,
        help="Hasło panelu routera (lepiej: zmienna SMS_PASSWORD)",
    )
    parser.add_argument(
        "-p", "--phone",
        nargs="+",
        required=True,
        help="Numer(y) telefonu odbiorcy, np. +48600100200",
    )
    parser.add_argument(
        "-m", "--message",
        required=True,
        help="Treść wiadomości SMS",
    )
    parser.add_argument(
        "-v", "--verbose",
        action="store_true",
        help="Tryb szczegółowy (debug logging)",
    )
    return parser.parse_args()


def result_ok(phone: str) -> None:
    """Linia wyniku dla AdminAxis (stdout): wiadomość wysłana."""
    print(f"OK {phone}", flush=True)


def result_fail(phone: str, reason: str) -> None:
    """Linia wyniku dla AdminAxis (stdout): wiadomość nie wysłana."""
    reason = " ".join(reason.split()) or "nieznany błąd"
    print(f"FAIL {phone} {reason}", flush=True)


def main() -> int:
    args = parse_args()

    # Konfiguracja logowania (stderr)
    log_level = logging.DEBUG if args.verbose else logging.INFO
    logging.basicConfig(
        level=log_level,
        format="%(asctime)s [%(levelname)s] %(message)s",
        datefmt="%H:%M:%S",
    )
    # Wycisz debug z requests/urllib3 (chyba że verbose)
    if not args.verbose:
        logging.getLogger("urllib3").setLevel(logging.WARNING)

    phones = [p.strip() for p in args.phone if p.strip()]
    message = args.message

    def fail_all(reason: str) -> int:
        err(reason)
        for phone in phones:
            result_fail(phone, reason)
        return 1

    if not message:
        return fail_all("pusta treść wiadomości")
    if not args.password:
        return fail_all("brak hasła panelu routera (zmienna SMS_PASSWORD)")

    info(f"Router:    {args.address}")
    info(f"Odbiorca:  {', '.join(phones)}")
    info(f"Wiadomość: {message[:80]}{'...' if len(message) > 80 else ''}")

    # Wysyłanie
    with HuaweiB593SMS(
        host=args.address,
        username=args.username,
        password=args.password,
        timeout=30,
    ) as router:

        # 1. Sprawdź dostępność
        if not router.check_reachable():
            return fail_all(f"router {args.address} nie odpowiada")
        ok("Router jest dostępny")

        # 2. Sprawdź stan SMS przed wysyłką
        counts_before = router.get_sms_count()
        if counts_before:
            info(f"Stan skrzynki: Inbox={counts_before.get('LocalInbox', '?')}, "
                 f"Outbox={counts_before.get('LocalOutbox', '?')}")

        # 3. Zaloguj się
        if not router.login():
            return fail_all("router odrzucił logowanie (sprawdź login i hasło)")
        ok("Zalogowano do panelu routera")

        # 4. Wyślij SMS do każdego odbiorcy
        all_sent = True
        for i, phone in enumerate(phones):
            # Krótka przerwa między wiadomościami
            if i > 0:
                time.sleep(2)
            router.last_error = ""
            if router.send_sms(phone, message):
                ok(f"SMS wysłany do {phone}")
                result_ok(phone)
            else:
                err(f"Nie udało się wysłać SMS do {phone}")
                result_fail(phone, router.last_error)
                all_sent = False

        # 5. Sprawdź stan SMS po wysyłce
        time.sleep(1)
        counts_after = router.get_sms_count()
        if counts_after and counts_before:
            outbox_diff = counts_after.get("LocalOutbox", 0) - counts_before.get("LocalOutbox", 0)
            if outbox_diff > 0:
                ok(f"Potwierdzenie: {outbox_diff} nowa wiadomość w skrzynce wysłanych")

    return 0 if all_sent else 1


if __name__ == "__main__":
    sys.exit(main())
