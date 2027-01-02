import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_ui.dart';
import '../features/authentication/customer_login_screen.dart';
import 'role_auth_screens.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;
  late final Animation<double> _brandAnimation;
  late final Animation<double> _welcomeAnimation;
  late final Animation<double> _heroAnimation;
  late final Animation<double> _customerAnimation;
  late final Animation<double> _workerAnimation;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _brandAnimation = _entryAnimation(0, 0.48);
    _welcomeAnimation = _entryAnimation(0.08, 0.56);
    _heroAnimation = _entryAnimation(0.16, 0.68);
    _customerAnimation = _entryAnimation(0.3, 0.78);
    _workerAnimation = _entryAnimation(0.42, 0.94);
  }

  Animation<double> _entryAnimation(double start, double end) {
    return CurvedAnimation(
      parent: _introController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  void _openRole(Widget screen) {
    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.035, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final horizontalPadding = isWide ? 32.0 : 20.0;
            final customerCard = _enter(
              _customerAnimation,
              RoleSelectionCard(
                key: const ValueKey('customer-role-card'),
                label: 'HIRE WORKERS',
                title: "I'm a Customer",
                description: 'Find trusted workers for your agricultural needs.',
                icon: Icons.phone_android_rounded,
                accent: AppColors.forestGreen,
                onTap: () => _openRole(const CustomerLoginScreen()),
              ),
            );
            final workerCard = _enter(
              _workerAnimation,
              RoleSelectionCard(
                key: const ValueKey('worker-role-card'),
                label: 'FIND JOBS',
                title: "I'm a Worker",
                description:
                    'Discover jobs, showcase your skills and earn money.',
                icon: Icons.agriculture_rounded,
                accent: AppColors.secondaryGreen,
                onTap: () => _openRole(const WorkerAuthScreen()),
              ),
            );
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                16,
                horizontalPadding,
                28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 740 : 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _enter(_brandAnimation, const AppBrandHeader()),
                      const SizedBox(height: 22),
                      _enter(_welcomeAnimation, _buildWelcome()),
                      const SizedBox(height: 14),
                      _enter(_heroAnimation, const _MissionPill()),
                      const SizedBox(height: 24),
                      Text(
                        'How would you like to continue?',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.mainText,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.45,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Choose your role to get started.',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (isWide)
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: customerCard),
                              const SizedBox(width: 14),
                              Expanded(child: workerCard),
                            ],
                          ),
                        )
                      else ...[
                        customerCard,
                        const SizedBox(height: 12),
                        workerCard,
                      ],
                      const SizedBox(height: 22),
                      const _TrustNote(),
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

  Widget _enter(Animation<double> animation, Widget child) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  Widget _buildWelcome() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome to AgriHire',
          style: TextStyle(
            color: AppColors.mainText,
            fontSize: 29,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.9,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Growing opportunities, connecting people.',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _MissionPill extends StatelessWidget {
  const _MissionPill();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.tintGreen,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco_rounded, color: AppColors.forestGreen, size: 16),
            SizedBox(width: 7),
            Flexible(
              child: Text(
                'Rooted in Indian agriculture',
                style: TextStyle(
                  color: AppColors.forestGreen,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RoleSelectionCard extends StatefulWidget {
  const RoleSelectionCard({
    required this.label,
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.onTap,
    super.key,
  });

  final String label;
  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  State<RoleSelectionCard> createState() => _RoleSelectionCardState();
}

class _RoleSelectionCardState extends State<RoleSelectionCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          borderRadius: BorderRadius.circular(21),
          child: Ink(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(21),
              border: Border.all(color: AppColors.softBorder),
              boxShadow: [
                BoxShadow(
                  color: AppColors.forestGreen.withValues(alpha: 0.055),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: widget.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(widget.icon, color: widget.accent, size: 25),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: widget.accent,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.05,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mainText,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 11.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedSlide(
                  offset: _isPressed ? const Offset(0.18, 0) : Offset.zero,
                  duration: const Duration(milliseconds: 130),
                  curve: Curves.easeOut,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: widget.accent.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: widget.accent,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrustNote extends StatelessWidget {
  const _TrustNote();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          color: AppColors.secondaryText,
          size: 14,
        ),
        Text(
          'A better way to grow, together',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
