import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:adminaxis_panel/src/accounts_util.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protobuf/well_known_types/google/protobuf/duration.pb.dart';

import 'package:adminaxis_panel/gen/adminaxis/v1/user.pb.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:adminaxis_panel/src/api.dart';
import 'package:adminaxis_panel/src/file_pick.dart';
import 'package:adminaxis_panel/src/widgets/password_rules.dart';

void main() {
  test('server messages are explained in Polish', () {
    expect(
      explain(ConnectException(Code.unauthenticated, 'invalid username or password')),
      'Nieprawidłowy login lub hasło.',
    );
    expect(
      explain(ConnectException(Code.unauthenticated, 'invalid username or password'), passwordChange: true),
      'Obecne hasło jest nieprawidłowe.',
    );
    expect(
      explain(ConnectException(Code.invalidArgument, 'password must have at least 12 characters')),
      'Hasło musi mieć co najmniej 12 znaków.',
    );
    expect(explain(ConnectException(Code.unavailable, 'whatever')), startsWith('Brak połączenia'));
    expect(explain(ConnectException(Code.invalidArgument, 'something new')), 'something new');
  });

  test('temporary password is recognised', () {
    expect(isPasswordChangeRequired(ConnectException(Code.failedPrecondition, 'password_change_required')), isTrue);
    expect(isPasswordChangeRequired(ConnectException(Code.failedPrecondition, 'other')), isFalse);
  });

  test('password rules follow the policy', () {
    final p = GetPasswordPolicyResponse(
      minLength: 12,
      complexity: true,
      history: 24,
      minAge: Duration(seconds: Int64(86400)),
    );
    final all = PasswordRules.lines(p);
    expect(all.first, 'co najmniej 12 znaków');
    expect(all, contains('inne niż 24 ostatnich haseł'));
    expect(all.last, endsWith('po 1 dniu'));
    expect(PasswordRules.lines(p, withMinAge: false).any((l) => l.contains('dniu')), isFalse);
  });

  test('certificate files: PEM as is, DER wrapped', () {
    const pem = '-----BEGIN CERTIFICATE-----\nMIIB\n-----END CERTIFICATE-----\n';
    expect(certificatePem(Uint8List.fromList(utf8.encode(pem))), pem);
    final der = Uint8List.fromList(List.generate(100, (i) => i));
    final out = certificatePem(der);
    expect(out, startsWith('-----BEGIN CERTIFICATE-----\n'));
    final body = out.split('\n').where((l) => l.isNotEmpty && !l.startsWith('-----')).toList();
    expect(body.first.length, 64);
    expect(base64.decode(body.join()), der);
  });

  test('Active Directory test errors are explained', () {
    expect(
      explain(
        ConnectException(
          Code.failedPrecondition,
          'active directory test failed: certificate of 10.0.0.1:636 was issued by "Firma CA", which is not trusted: add that CA\'s certificate',
        ),
      ),
      'Certyfikat kontrolera 10.0.0.1:636 wystawiło CA „Firma CA”, któremu AdminAxis nie ufa. Dodaj plik certyfikatu tego CA.',
    );
    expect(
      explainMessage('active directory test failed: service account login refused: check the user and password'),
      startsWith('Kontroler odrzucił logowanie'),
    );
    expect(
      explainMessage('user directory already configured; changing the mode is a migration'),
      startsWith('Baza użytkowników jest już'),
    );
  });

  test('account management errors in Polish', () {
    expect(explainMessage('user "jan.nowak" already exists'), 'Konto „jan.nowak” już istnieje – wybierz inny login.');
    expect(explainMessage('account "jan.nowak" must be disabled before it is deleted'), contains('najpierw je wyłącz'));
    expect(explainMessage('account "adm.kowalski" is protected: AdminAxis does not change account 0'), contains('chronione'));
    expect(explainMessage('department must be one line of at most 128 characters'), contains('Dział'));
  });

  test('login proposed from the name', () {
    expect(suggestLogin('Łukasz', 'Żółkiewski-Nowak'), 'lukasz.zolkiewski-nowak');
    expect(suggestLogin(' Anna ', 'Nowak'), 'anna.nowak');
    expect(suggestLogin('Krzysztof', 'Brzęczyszczykiewicz', activeDirectory: true), 'krzysztof.brzeczyszc');
    expect(suggestLogin('', 'Kowalski'), 'kowalski');
    expect(suggestLogin('3M', ''), 'm');
  });

  test('generated temporary password meets complexity', () {
    for (var i = 0; i < 200; i++) {
      final pw = generatePassword();
      expect(pw.length, 16);
      expect(RegExp('[A-Z]').hasMatch(pw), isTrue);
      expect(RegExp('[a-z]').hasMatch(pw), isTrue);
      expect(RegExp('[0-9]').hasMatch(pw), isTrue);
      expect(RegExp(r'[^A-Za-z0-9]').hasMatch(pw), isTrue);
      expect(RegExp('[0O1lI]').hasMatch(pw), isFalse);
    }
  });
}
