import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/user.pb.dart';
import '../theme.dart';

/// The password requirements, shown before asking for a new password
/// (the same rules the CLI prints: cmd/adminaxis/accounts.go).
class PasswordRules extends StatelessWidget {
  const PasswordRules({super.key, required this.policy, this.withMinAge = true});

  final GetPasswordPolicyResponse? policy;

  /// The minimum age applies to changing one's own password, not to
  /// replacing a temporary one.
  final bool withMinAge;

  static List<String> lines(GetPasswordPolicyResponse p, {bool withMinAge = true}) {
    final rules = <String>['co najmniej ${p.minLength} znaków'];
    if (p.complexity) {
      rules
        ..add('znaki z 3 z 4 grup: wielkie litery, małe litery, cyfry, znaki specjalne')
        ..add('bez loginu i imienia lub nazwiska w haśle');
    }
    if (p.history > 0) rules.add('inne niż ${p.history} ostatnich haseł');
    if (withMinAge && p.hasMinAge()) {
      final seconds = p.minAge.seconds.toInt();
      if (seconds > 0) rules.add('kolejna zmiana własnego hasła możliwa dopiero po ${_age(seconds)}');
    }
    return rules;
  }

  static String _age(int seconds) {
    const day = 86400;
    if (seconds % day == 0) {
      final days = seconds ~/ day;
      return days == 1 ? '1 dniu' : '$days dniach';
    }
    return '${(seconds / 3600).round()} godz.';
  }

  @override
  Widget build(BuildContext context) {
    final p = AaTheme.of(context);
    final pol = policy;
    if (pol == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Wymagania hasła', style: AaText.label(p)),
        const SizedBox(height: 6),
        for (final r in lines(pol, withMinAge: withMinAge))
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7, right: 10),
                  child: Container(width: 5, height: 5, color: p.acc),
                ),
                Expanded(child: Text(r, style: AaText.body(p).copyWith(fontSize: 13))),
              ],
            ),
          ),
      ],
    );
  }
}
