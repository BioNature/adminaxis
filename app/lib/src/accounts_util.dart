import 'dart:math';

import '../gen/adminaxis/v1/role.pb.dart';
import '../gen/adminaxis/v1/user.pb.dart';
import 'session.dart';

const _plain = {
  'ą': 'a', 'ć': 'c', 'ę': 'e', 'ł': 'l', 'ń': 'n', 'ó': 'o', 'ś': 's', 'ź': 'z', 'ż': 'z', //
  'ä': 'a',
  'ö': 'o',
  'ü': 'u',
  'ß': 'ss',
  'é': 'e',
  'è': 'e',
  'á': 'a',
  'í': 'i',
  'ú': 'u',
  'č': 'c',
  'š': 's',
  'ž': 'z',
};

/// A login proposed from the name: "imie.nazwisko" in a-z, without Polish
/// letters (the server's rule: starts with a letter; a-z, 0-9, ".", "_",
/// "-"). Active Directory allows at most 20 characters.
String suggestLogin(String given, String surname, {bool activeDirectory = false}) {
  String clean(String s) {
    final b = StringBuffer();
    for (final ch in s.trim().toLowerCase().split('')) {
      final c = _plain[ch] ?? ch;
      if (RegExp(r'^[a-z0-9]+$').hasMatch(c)) {
        b.write(c);
      } else if (c == '-' || c == ' ') {
        b.write('-');
      }
    }
    return b.toString().replaceAll(RegExp('-+'), '-').replaceAll(RegExp(r'^-|-$'), '');
  }

  final parts = [clean(given), clean(surname)].where((s) => s.isNotEmpty).toList();
  var login = parts.join('.');
  login = login.replaceFirst(RegExp('^[^a-z]+'), '');
  final max = activeDirectory ? 20 : 32;
  if (login.length > max) login = login.substring(0, max).replaceAll(RegExp(r'[.\-_]+$'), '');
  return login;
}

/// A temporary password of 16 characters with upper- and lowercase letters,
/// digits and a sign (meets the Active Directory complexity rule), without
/// characters that are easy to confuse when read out (0/O, 1/l/I).
String generatePassword({int length = 16}) {
  const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  const lower = 'abcdefghijkmnpqrstuvwxyz';
  const digits = '23456789';
  const signs = '-_.!+=';
  final r = Random.secure();
  String pick(String set) => set[r.nextInt(set.length)];
  final chars = [pick(upper), pick(lower), pick(digits), pick(signs)];
  const all = upper + lower + digits + signs;
  while (chars.length < length) {
    chars.add(pick(all));
  }
  chars.shuffle(r);
  return chars.join();
}

/// Why the person logged in may not change account u (null: they may).
/// The server's rule (users.Service.target): never account 0; not oneself
/// unless selfAllowed (editing data); accounts with AAAdmin only by
/// account 0; nobody changes someone who has permissions they lack.
String? cannotChange(Me me, User u, {bool selfAllowed = false}) {
  if (u.accountZero) return 'konta 0 nie zmienia się w panelu';
  if (!selfAllowed && u.username.toLowerCase() == me.user.username.toLowerCase()) {
    return 'tego nie robi się własnemu kontu';
  }
  if (me.user.accountZero) return null;
  if (u.roles.any((r) => r.toLowerCase() == 'aaadmin')) return 'konta z rolą AAAdmin zmienia tylko konto 0 (admin)';
  if (!u.permissions.every(me.may)) return 'ta osoba ma uprawnienia, których nie masz';
  return null;
}

/// Why the person logged in may not give or take away role r (null: they
/// may). The server's rule (rbac.Access.MayGrant).
String? cannotGrant(Me me, Role r) {
  if (me.user.accountZero) return null;
  if (r.name.toLowerCase() == 'aaadmin' || r.allPermissions) return 'nadaje i odbiera tylko konto 0 (admin)';
  if (!r.permissions.every(me.may)) return 'ma uprawnienia, których nie masz';
  return null;
}
