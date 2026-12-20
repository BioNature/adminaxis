import 'package:flutter/material.dart';

import '../session.dart';
import '../widgets/chrome.dart';
import '../widgets/icons.dart';

/// Main menu (mockupy/README.md §4): a grid of tiles, min 260 px wide,
/// 260 px high, gap 16, max width 1792. It grows with the configuration:
/// only tiles the person can use are shown, never greyed-out ones.
class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    required this.me,
    required this.onOpenAccount,
    required this.onOpenDirectory,
    required this.onOpenSms,
  });

  final Me me;
  final VoidCallback onOpenAccount;
  final VoidCallback onOpenDirectory;
  final VoidCallback onOpenSms;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      // Accounts and roles (users.view); account 0 also chooses the source.
      if (me.user.accountZero || me.may(Perm.usersView))
        MenuTile(title: 'Użytkownicy', icon: LineIcon.users, onTap: onOpenDirectory),
      // SMS module: sending (sms.send), history (sms.history); account 0
      // initializes it.
      if (me.user.accountZero || me.may(Perm.smsSend) || me.may(Perm.smsHistory))
        MenuTile(title: 'SMS', icon: LineIcon.message, onTap: onOpenSms),
      MenuTile(title: 'Moje konto', icon: LineIcon.user, onTap: onOpenAccount),
    ];
    final side = sidePadding(context);
    final vertical = (MediaQuery.sizeOf(context).width * 0.03).clamp(24.0, 48.0);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: side, vertical: vertical),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1792),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, label: 'Menu główne', child: const SizedBox.shrink()),
              LayoutBuilder(
                builder: (context, box) {
                  const gap = 16.0, min = 260.0;
                  final columns = ((box.maxWidth + gap) / (min + gap)).floor().clamp(1, 99);
                  final width = (box.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [for (final t in tiles) SizedBox(width: width, height: 260, child: t)],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
