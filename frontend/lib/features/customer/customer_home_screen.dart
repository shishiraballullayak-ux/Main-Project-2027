import 'package:material_ui/material_ui.dart';

import '../../core/models/customer_account.dart';
import 'customer_drawer.dart';
import 'profile_avatar.dart';

const _forestGreen = Color(0xFF245C35);
const _secondaryGreen = Color(0xFF4C8C45);
const _pageBackground = Color(0xFFF7F9F4);
const _secondaryText = Color(0xFF788579);

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({
    required this.account,
    required this.onProfileTap,
    required this.onLogout,
    super.key,
  });

  final CustomerAccount account;
  final VoidCallback onProfileTap;
  final Future<void> Function() onLogout;

  static const _services = <({String name, IconData icon})>[
    (name: 'Coconut plucking', icon: Icons.park_rounded),
    (name: 'Grass cutting', icon: Icons.grass_rounded),
    (name: 'Farming', icon: Icons.agriculture_rounded),
    (name: 'Harvesting', icon: Icons.spa_rounded),
    (name: 'Weeding & planting', icon: Icons.yard_rounded),
    (name: 'Other services', icon: Icons.more_horiz_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final greetingName = account.name.trim().split(' ').first;
    return Scaffold(
      backgroundColor: _pageBackground,
      drawer: CustomerDrawer(
        account: account,
        onProfileTap: onProfileTap,
        onLogout: onLogout,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Builder(
                        builder: (context) => IconButton(
                          onPressed: Scaffold.of(context).openDrawer,
                          tooltip: 'Open menu',
                          icon: const Icon(
                            Icons.menu_rounded,
                            color: _forestGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'AgriHire',
                          style: TextStyle(
                            color: _forestGreen,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onProfileTap,
                        tooltip: 'Customer profile',
                        icon: ProfileAvatar(
                          image: account.profileImage,
                          size: 44,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Hello${greetingName.isEmpty ? '' : ', $greetingName'}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF18251B),
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'What would you like a hand with today?',
                    style: TextStyle(color: _secondaryText, fontSize: 14),
                  ),
                  const SizedBox(height: 22),
                  _AccountNumberCard(accountNumber: account.accountNumber),
                  const SizedBox(height: 26),
                  const Text(
                    'Explore services',
                    style: TextStyle(
                      color: Color(0xFF18251B),
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 13),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _services.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.48,
                        ),
                    itemBuilder: (context, index) {
                      final service = _services[index];
                      return _ServiceTile(
                        name: service.name,
                        icon: service.icon,
                        isHighlighted: index == 0,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Your farm, your pace. Find trusted local help when you need it.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountNumberCard extends StatelessWidget {
  const _AccountNumberCard({required this.accountNumber});

  final String accountNumber;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_forestGreen, _secondaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: _forestGreen.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_rounded,
            color: Colors.white,
            size: 30,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR AGRIHIRE ACCOUNT',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  accountNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.65,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Colors.white70,
            size: 15,
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.name,
    required this.icon,
    required this.isHighlighted,
  });

  final String name;
  final IconData icon;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final accent = isHighlighted ? _forestGreen : _secondaryGreen;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE7ECE3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: accent, size: 21),
          ),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF18251B),
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
