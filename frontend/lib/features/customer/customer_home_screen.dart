import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';
import '../../core/models/customer_account.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_ui.dart';
import 'customer_drawer.dart';
import 'profile_avatar.dart';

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

  Future<void> _copyAccountNumber(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: account.accountNumber));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${account.accountNumber} copied')),
      );
  }

  void _showServicePreview(BuildContext context, String serviceName) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$serviceName — ${l10n.comingSoon}')));
  }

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
      backgroundColor: AppColors.pageBackground,
      drawer: CustomerDrawer(
        account: account,
        onProfileTap: onProfileTap,
        onLogout: onLogout,
        onLanguageSelected: onLanguageSelected,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 640;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                12,
                isWide ? 32 : 20,
                28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 780 : 560),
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
                                color: AppColors.forestGreen,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Expanded(
                            child: Text(
                              'AgriHire',
                              style: TextStyle(
                                color: AppColors.forestGreen,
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
                        AppAlertBanner(
                          message: l10n.accountOnHold,
                          tone: AppAlertTone.warning,
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        greetingName.isEmpty
                            ? l10n.hello
                            : l10n.helloName(greetingName),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppColors.mainText,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        l10n.homeQuestion,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 22),
                      AppIdCard(
                        label: l10n.yourAccount,
                        idText: account.accountNumber,
                        trailingIcon: Icons.copy_rounded,
                        onTap: () => _copyAccountNumber(context),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        l10n.exploreServices,
                        style: const TextStyle(
                          color: AppColors.mainText,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 13),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: services.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWide ? 3 : 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: isWide ? 1.55 : 1.48,
                        ),
                        itemBuilder: (context, index) {
                          final service = services[index];
                          return _ServiceTile(
                            name: service.name,
                            icon: service.icon,
                            isHighlighted: index == 0,
                            onTap: () =>
                                _showServicePreview(context, service.name),
                          );
                        },
                      ),
                      const SizedBox(height: 22),
                      Text(
                        l10n.homeTagline,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.name,
    required this.icon,
    required this.isHighlighted,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = isHighlighted
        ? AppColors.forestGreen
        : AppColors.secondaryGreen;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: AppColors.softBorder),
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
                  color: AppColors.mainText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
