import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum AppAlertTone { error, warning, info }

/// Centered scrollable page container that adapts padding and max width
/// across mobile and desktop/web viewports.
class ResponsivePageBody extends StatelessWidget {
  const ResponsivePageBody({
    required this.child,
    this.maxWidth = 560,
    this.topPadding = 12,
    this.bottomPadding = 28,
    this.centerVertically = false,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final double topPadding;
  final double bottomPadding;
  final bool centerVertically;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth >= 640 ? 32.0 : 20.0;
          final body = SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontal,
              topPadding,
              horizontal,
              bottomPadding,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            ),
          );
          if (!centerVertically) return body;
          return Center(child: body);
        },
      ),
    );
  }
}

/// Consistent alert banner for errors, hold notices, and status messages.
class AppAlertBanner extends StatelessWidget {
  const AppAlertBanner({
    required this.message,
    this.title,
    this.tone = AppAlertTone.error,
    this.icon,
    super.key,
  });

  final String message;
  final String? title;
  final AppAlertTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, defaultIcon) = switch (tone) {
      AppAlertTone.error => (
        AppColors.errorSurface,
        AppColors.errorBorder,
        AppColors.errorRed,
        Icons.error_outline_rounded,
      ),
      AppAlertTone.warning => (
        AppColors.warningSurface,
        AppColors.warningBorder,
        AppColors.warningAmber,
        Icons.pause_circle_outline_rounded,
      ),
      AppAlertTone.info => (
        AppColors.tintGreen,
        AppColors.border,
        AppColors.forestGreen,
        Icons.info_outline_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, color: fg, size: 20),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      color: fg,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: title == null
                        ? FontWeight.w500
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Branded white section card used in forms and dashboards.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    required this.icon,
    required this.title,
    required this.children,
    this.subtitle,
    this.margin = const EdgeInsets.only(bottom: 16),
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A18251B),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.forestGreen, size: 21),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.mainText,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

/// Signature green gradient card displaying a customer or worker ID.
class AppIdCard extends StatelessWidget {
  const AppIdCard({
    required this.label,
    required this.idText,
    this.icon = Icons.verified_user_rounded,
    this.trailingIcon,
    this.onTap,
    super.key,
  });

  final String label;
  final String idText;
  final IconData icon;
  final IconData? trailingIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Ink(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.forestGreen, AppColors.secondaryGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestGreen.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  idText,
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
          if (trailingIcon != null) ...[
            const SizedBox(width: 8),
            Icon(trailingIcon, color: Colors.white70, size: 18),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: content,
      ),
    );
  }
}

/// Brand header badge shared across entry and login screens.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    this.subtitle = 'AGRICULTURAL SERVICES',
    this.logoAsset = 'assets/images/LOGO AGRIHIRE.jpeg',
    super.key,
  });

  final String subtitle;
  final String logoAsset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: AppColors.forestGreen.withValues(alpha: 0.08),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.forestGreen.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            logoAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AgriHire',
                style: TextStyle(
                  color: AppColors.forestGreen,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.55,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.25,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.softGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.eco_rounded,
            color: AppColors.forestGreen,
            size: 21,
          ),
        ),
      ],
    );
  }
}
