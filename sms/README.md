# Moduł SMS – standard skryptów

AdminAxis nie zna żadnej konkretnej bramki SMS. Wysyła przez **skrypt w Pythonie**, który wgrywa konto 0 przy inicjalizacji modułu. Każdy skrypt zgodny z tym standardem działa z AdminAxis – router LTE, bramka w sieci, usługa SMS w internecie, telefon z aplikacją-bramką.

Przykład: [`huawei-b593/send_sms.py`](huawei-b593/send_sms.py) – router Huawei B593 (stary interfejs CGI, logowanie RSA).

## Wywołanie

```
python3 skrypt.py --address ADRES --message TREŚĆ --phone NUMER [NUMER …]
```

| Parametr | Znaczenie |
|---|---|
| `--address` | adres bramki (IP, nazwa albo URL) – wpisany przy inicjalizacji, zawsze podany |
| `--message` | treść SMS-a (UTF-8, do 480 znaków; może zaczynać się od `-`, dlatego AdminAxis podaje ją jako `--message=TREŚĆ`) |
| `--phone` | jeden lub więcej numerów (do 30), np. `+48600100200` albo `600100200` |

Zmienne środowiskowe (tylko jeśli zostały wpisane przy inicjalizacji):

| Zmienna | Znaczenie |
|---|---|
| `SMS_LOGIN` | login do bramki |
| `SMS_PASSWORD` | hasło do bramki – albo klucz API usługi SMS |

Hasła nie ma w wierszu poleceń (widziałby je każdy proces). W bazie AdminAxis jest zaszyfrowane (AES-256-GCM, klucz `/etc/adminaxis/secret.key`).

## Wynik

Na **standardowe wyjście** po jednym wierszu na każdy numer:

```
OK +48600100200
FAIL 500100200 router nie wysłał wiadomości (errcode=3)
```

- `OK numer` – bramka przyjęła wiadomość;
- `FAIL numer powód` – nie wysłano; powód krótko, po polsku albo angielsku (widać go w historii i w panelu).

Kod wyjścia `0` – wszystkie wysłane; inny – nie wszystkie. Komunikaty diagnostyczne idą na **standardowe wyjście błędów** (ostatni wiersz pojawia się jako powód, gdy skrypt nie wypisał wyniku dla numeru).

Numer bez wiersza `OK`/`FAIL` AdminAxis uznaje za niewysłany.

## Gdzie i jak skrypt działa

- W osobnym kontenerze w k3s (`adminaxis-system/sms`): Alpine z `python3`, `requests` i `pycryptodome`. Innych bibliotek nie ma – skrypt musi się bez nich obejść.
- Użytkownik bez uprawnień (uid 65534), system plików tylko do odczytu (zapis tylko w `/tmp`, w pamięci), bez dostępu do Control Plane, bazy i innych usług klastra. Wolno mu łączyć się z siecią firmy i internetem.
- Limit czasu: 1 min + 30 s na numer (SMS testowy: 2 min). Naraz działa jeden skrypt.
- Rozmiar skryptu: do 256 KiB, jeden plik `.py`.

## Inicjalizacja (tylko konto 0)

1. Panel → **SMS → Inicjalizacja** albo w konsoli `sms setup`: plik skryptu, adres bramki, opcjonalnie login i hasło, numer do testu.
2. AdminAxis uruchamia skrypt i wysyła na numer testowy SMS z 6-cyfrowym kodem (ważny 15 minut, 5 prób).
3. Po wpisaniu kodu moduł jest aktywny – w panelu pojawiają się zakładki Wyślij i Historia, a Inicjalizacja zmienia nazwę na Konfiguracja. Ponowna inicjalizacja działa tak samo; do potwierdzenia nowego kodu wysyła dotychczasowe ustawienie.

## Sprawdzenie skryptu bez AdminAxis

```bash
SMS_PASSWORD='…' python3 skrypt.py --address ADRES-BRAMKI --message "test" --phone TWOJ-NUMER
echo "kod wyjścia: $?"
```

Test w tym samym kontenerze, w którym skrypt działa w AdminAxis (z atrapą routera): `sms/testdata/check.sh`.
