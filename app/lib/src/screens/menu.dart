import 'package:flutter/material.dart';

import '../session.dart';
import '../theme.dart';
import '../widgets/chrome.dart';
import '../widgets/icons.dart';

/// Main menu (mockupy/README.md §4): a grid of tiles, min 260 px wide,
/// 260 px high, gap 16, max width 1792. It grows with the configuration:
/// only tiles the person can use are shown, never greyed-out ones.
///
/// Two groups: "Twoje konto" (own account) and "Administracja" (modules);
/// with no administration tiles there are no group headings. Where only one
/// column fits (phones), tiles are low bars with the icon beside the title.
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
    final own = <(String, LineIcon, VoidCallback)>[('Moje konto', LineIcon.user, onOpenAccount)];
    final admin = <(String, LineIcon, VoidCallback)>[
      // Accounts and roles (users.view); account 0 also chooses the source.
      if (me.user.accountZero || me.may(Perm.usersView)) ('Użytkownicy', LineIcon.users, onOpenDirectory),
      // SMS module: sending (sms.send), history (sms.history); account 0
      // initializes it.
      if (me.user.accountZero || me.may(Perm.smsSend) || me.may(Perm.smsHistory)) ('SMS', LineIcon.message, onOpenSms),
    ];
    final p = AaTheme.of(context);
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
                  const min = 260.0;
                  const gap = 16.0;
                  final columns = ((box.maxWidth + gap) / (min + gap)).floor().clamp(1, 99);
                  final compact = columns == 1;
                  final width = (box.maxWidth - gap * (columns - 1)) / columns;
                  final height = compact ? MenuTile.compactHeight : 260.0;
                  Widget grid(List<(String, LineIcon, VoidCallback)> tiles) => Wrap(
                    spacing: gap,
                    runSpacing: compact ? 12 : gap,
                    children: [
                      for (final (title, icon, onTap) in tiles)
                        SizedBox(
                          width: width,
                          height: height,
                          child: MenuTile(title: title, icon: icon, onTap: onTap, compact: compact),
                        ),
                    ],
                  );
                  Widget heading(String text) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Semantics(header: true, child: Text(text.toUpperCase(), style: AaText.section(p))),
                  );
                  if (admin.isEmpty) return grid(own);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading('Twoje konto'),
                      grid(own),
                      SizedBox(height: compact ? 28 : 40),
                      heading('Administracja'),
                      grid(admin),
                    ],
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
