import 'package:connectrpc/connect.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protobuf/well_known_types/google/protobuf/duration.pb.dart';

import 'package:adminaxis_panel/gen/adminaxis/v1/user.pb.dart';
import 'package:adminaxis_panel/src/api.dart';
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
}
