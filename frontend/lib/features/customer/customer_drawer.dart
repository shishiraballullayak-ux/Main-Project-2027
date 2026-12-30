import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';
import '../../core/models/customer_account.dart';
import 'coming_soon_screen.dart';
import 'profile_avatar.dart';
import 'settings/info_screens.dart';
import 'settings/language_screen.dart';

const _forestGreen = Color(0xFF245C35);

class CustomerDrawer extends StatefulWidget {
  const CustomerDrawer({
    required this.account,
    required this.onProfileTap,
    required this.onLogout,
    required this.onLanguageSelected,
    super.key,
  });

  final CustomerAccount account;
  final VoidCallback onProfileTap;
  final Future<void> Function() onLogout;
  final Future<void> Function(String code) onLanguageSelected;

  @override
  State<CustomerDrawer> createState() => _CustomerDrawerState();
}

class _CustomerDrawerState extends State<CustomerDrawer> {
  bool _showSettings = false;

  void _closeThen(VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  void _openPage(Widget page) {
    final navigator = Navigator.of(context);
    _closeThen(
      () => navigator.push<void>(MaterialPageRoute<void>(builder: (_) => page)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: ListView(
          key: ValueKey(_showSettings ? 'settings-menu' : 'main-menu'),
          padding: const EdgeInsets.only(bottom: 12),
          children: _showSettings ? _settingsItems() : _mainItems(),
        ),
      ),
    );
  }

  List<Widget> _mainItems() {
    final l10n = context.l10n;
    final account = widget.account;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Row(
          children: [
            ProfileAvatar(image: account.profileImage, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF18251B),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    account.accountNumber,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: Color(0xFF788579),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const Divider(),
      _DrawerItem(
        title: l10n.menuMyProfile,
        icon: Icons.person_outline_rounded,
        onTap: () => _closeThen(widget.onProfileTap),
      ),
      for (final item in [
        (title: l10n.menuBookWorker, icon: Icons.person_search_rounded),
        (title: l10n.menuMyBooking, icon: Icons.event_available_rounded),
        (title: l10n.menuBookingHistory, icon: Icons.history_rounded),
        (title: l10n.menuPayments, icon: Icons.payments_outlined),
      ])
        _DrawerItem(
          title: item.title,
          icon: item.icon,
          onTap: () => _openPage(ComingSoonScreen(title: item.title)),
        ),
      _DrawerItem(
        title: l10n.menuSettings,
        icon: Icons.settings_outlined,
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15),
        onTap: () => setState(() => _showSettings = true),
      ),
      const Divider(),
      _DrawerItem(
        title: l10n.menuLogout,
        icon: Icons.logout_rounded,
        onTap: () => _closeThen(widget.onLogout),
      ),
    ];
  }

  List<Widget> _settingsItems() {
    final l10n = context.l10n;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 16, 8),
        child: Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _showSettings = false),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded, color: _forestGreen),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.menuSettings,
                style: const TextStyle(
                  color: Color(0xFF18251B),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
      const Divider(),
      _DrawerItem(
        title: l10n.settingsLanguage,
        icon: Icons.translate_rounded,
        onTap: () => _openPage(
          LanguageScreen(onLanguageSelected: widget.onLanguageSelected),
        ),
      ),
      for (final item in <({String title, IconData icon, Widget page})>[
        (
          title: l10n.settingsHelp,
          icon: Icons.help_outline_rounded,
          page: const HelpSupportScreen(),
        ),
        (
          title: l10n.settingsTerms,
          icon: Icons.description_outlined,
          page: const TermsScreen(),
        ),
        (
          title: l10n.settingsPrivacy,
          icon: Icons.privacy_tip_outlined,
          page: const PrivacyPolicyScreen(),
        ),
        (
          title: l10n.settingsAbout,
          icon: Icons.info_outline_rounded,
          page: const AboutScreen(),
        ),
      ])
        _DrawerItem(
          title: item.title,
          icon: item.icon,
          onTap: () => _openPage(item.page),
        ),
    ];
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.title,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: _forestGreen),
      title: Text(title),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
