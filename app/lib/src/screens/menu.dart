import 'package:flutter/material.dart';

import '../../gen/adminaxis/v1/directory.pb.dart';
import '../api.dart';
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
///
/// The Użytkownicy tile gets a warning badge while Active Directory is
/// reached with plain LDAP (no encryption).
class MenuScreen extends StatefulWidget {
  const MenuScreen({
    super.key,
    required this.api,
    required this.me,
    required this.onOpenAccount,
    required this.onOpenDirectory,
    required this.onOpenSms,
    required this.onOpenCertificates,
    required this.onOpenMail,
  });

  final Api api;
  final Me me;
  final VoidCallback onOpenAccount;
  final VoidCallback onOpenDirectory;
  final VoidCallback onOpenSms;
  final VoidCallback onOpenCertificates;
  final VoidCallback onOpenMail;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

/// Tooltip of the warning on the Użytkownicy tile.
const plainLdapWarning = 'Połączenie z Active Directory bez szyfrowania (LDAP): hasła idą przez sieć jawnym tekstem.';

class _MenuScreenState extends State<MenuScreen> {
  bool _plainLdap = false;

  @override
  void initState() {
    super.initState();
    if (_showUsers) _loadDirectory();
  }

  bool get _showUsers => widget.me.user.accountZero || widget.me.may(Perm.usersView);

  Future<void> _loadDirectory() async {
    try {
      final res = await widget.api.directory.getDirectorySettings(GetDirectorySettingsRequest());
      final st = res.settings;
      final plain = st.mode == DirectoryMode.DIRECTORY_MODE_ACTIVE_DIRECTORY && st.activeDirectory.plainLdap;
      if (mounted && plain != _plainLdap) setState(() => _plainLdap = plain);
    } catch (_) {
      // No warning without an answer; the session check is the shell's job.
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.me;
    final onOpenAccount = widget.onOpenAccount, onOpenDirectory = widget.onOpenDirectory, onOpenSms = widget.onOpenSms;
    final own = <(String, LineIcon, VoidCallback, String?)>[('Moje konto', LineIcon.user, onOpenAccount, null)];
    final admin = <(String, LineIcon, VoidCallback, String?)>[
      // Accounts and roles (users.view); account 0 also chooses the source.
      if (_showUsers) ('Użytkownicy', LineIcon.users, onOpenDirectory, _plainLdap ? plainLdapWarning : null),
      // SMS module: sending (sms.send), history (sms.history); account 0
      // initializes it.
      if (me.user.accountZero || me.may(Perm.smsSend) || me.may(Perm.smsHistory))
        ('SMS', LineIcon.message, onOpenSms, null),
      // The company certificate authority (ca.view); account 0 initializes it.
      if (me.user.accountZero || me.may(Perm.caView))
        ('Certyfikaty', LineIcon.certificate, widget.onOpenCertificates, null),
      // Outgoing mail (links to set a new password): account 0 only.
      if (me.user.accountZero) ('Poczta', LineIcon.mail, widget.onOpenMail, null),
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
                  Widget grid(List<(String, LineIcon, VoidCallback, String?)> tiles) => Wrap(
                    spacing: gap,
                    runSpacing: compact ? 12 : gap,
                    children: [
                      for (final (title, icon, onTap, warning) in tiles)
                        SizedBox(
                          width: width,
                          height: height,
                          child: MenuTile(title: title, icon: icon, onTap: onTap, compact: compact, warning: warning),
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
