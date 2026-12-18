# AdminAxis – panel webowy (Flutter)

Cienki klient API Control Plane'u (Connect RPC, kod w `lib/gen` z `buf generate`). Bez własnej logiki: serwer sprawdza uprawnienia przy każdym wywołaniu, panel tylko ukrywa to, czego osoba nie może użyć.

- `lib/main.dart` – stan aplikacji: motyw, zalogowana osoba, bieżący ekran
- `lib/src/api.dart` – połączenie z API i komunikaty błędów po polsku
- `lib/src/screens/` – logowanie, zmiana hasła tymczasowego, menu, Moje konto, Użytkownicy (lista kont, zakładanie i zmiana kont, role, źródło kont / podłączenie AD)
- `lib/src/widgets/` – elementy z mockupów (`docs/design/mockupy`): ukośne pola i przyciski, pasy, sygnet, ikony
- `lib/src/file_pick*.dart` – wybór pliku w przeglądarce (certyfikat CA; DER zamieniany na PEM)
- `fonts/` – Sora i Chakra Petch (SIL OFL 1.1)

Budowanie do binarki: `../scripts/build-panel.sh`. Testy: `flutter analyze && flutter test`.
