import 'package:material_ui/material_ui.dart';

import '../../core/models/customer_account.dart';
import 'coming_soon_screen.dart';
import 'profile_avatar.dart';

const _forestGreen = Color(0xFF245C35);

class CustomerDrawer extends StatelessWidget {
  const CustomerDrawer({
    required this.account,
    required this.onProfileTap,
    required this.onLogout,
    super.key,
  });

  final CustomerAccount account;
  final VoidCallback onProfileTap;
  final Future<void> Function() onLogout;

  static const _upcoming = <({String title, IconData icon})>[
    (title: 'Book Worker', icon: Icons.person_search_rounded),
    (title: 'My Booking', icon: Icons.event_available_rounded),
    (title: 'Booking History', icon: Icons.history_rounded),
    (title: 'Payment and Transaction', icon: Icons.payments_outlined),
    (title: 'Settings', icon: Icons.settings_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    void closeThen(VoidCallback action) {
      Navigator.of(context).pop();
      action();
    }

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 12),
          children: [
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
              title: 'My Profile',
              icon: Icons.person_outline_rounded,
              onTap: () => closeThen(onProfileTap),
            ),
            for (final item in _upcoming)
              _DrawerItem(
                title: item.title,
                icon: item.icon,
                onTap: () {
                  final navigator = Navigator.of(context);
                  closeThen(
                    () => navigator.push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => ComingSoonScreen(title: item.title),
                      ),
                    ),
                  );
                },
              ),
            const Divider(),
            _DrawerItem(
              title: 'Logout',
              icon: Icons.logout_rounded,
              onTap: () => closeThen(onLogout),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: _forestGreen),
      title: Text(title),
      onTap: onTap,
    );
  }
}
