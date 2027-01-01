import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';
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
    required this.onLanguageSelected,
    super.key,
  });

  final CustomerAccount account;
  final VoidCallback onProfileTap;
  final Future<void> Function() onLogout;
  final Future<void> Function(String code) onLanguageSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final greetingName = account.name.trim().split(' ').first;
    final services = <({String name, IconData icon})>[
      (name: l10n.serviceCoconut, icon: Icons.park_rounded),
      (name: l10n.serviceGrass, icon: Icons.grass_rounded),
      (name: l10n.serviceFarming, icon: Icons.agriculture_rounded),
      (name: l10n.serviceHarvesting, icon: Icons.spa_rounded),
      (name: l10n.serviceWeeding, icon: Icons.yard_rounded),
      (name: l10n.serviceOther, icon: Icons.more_horiz_rounded),
    ];
    return Scaffold(
      backgroundColor: _pageBackground,
      drawer: CustomerDrawer(
        account: account,
        onProfileTap: onProfileTap,
        onLogout: onLogout,
        onLanguageSelected: onLanguageSelected,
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
                          tooltip: l10n.openMenu,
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
                        tooltip: l10n.customerProfileTooltip,
                        icon: ProfileAvatar(
                          image: account.profileImage,
                          size: 44,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (account.accountStatus == 'held') ...[
                    Text(
                      l10n.accountOnHold,
                      style: const TextStyle(color: Color(0xFFB3261E)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(
                    greetingName.isEmpty
                        ? l10n.hello
                        : l10n.helloName(greetingName),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF18251B),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l10n.homeQuestion,
                    style: const TextStyle(color: _secondaryText, fontSize: 14),
                  ),
                  const SizedBox(height: 22),
                  _AccountNumberCard(accountNumber: account.accountNumber),
                  const SizedBox(height: 26),
                  Text(
                    l10n.exploreServices,
                    style: const TextStyle(
                      color: Color(0xFF18251B),
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 13),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.48,
                        ),
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return _ServiceTile(
                        name: service.name,
                        icon: service.icon,
                        isHighlighted: index == 0,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l10n.homeTagline,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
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
                  context.l10n.yourAccount,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  accountNumber,
                  textDirection: TextDirection.ltr,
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
