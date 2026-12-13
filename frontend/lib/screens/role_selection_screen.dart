import 'package:material_ui/material_ui.dart';

import '../features/authentication/customer_login_screen.dart';
import 'role_auth_screens.dart';

const _forestGreen = Color(0xFF245C35);
const _secondaryGreen = Color(0xFF4C8C45);
const _background = Color(0xFFF7F9F4);
const _mainText = Color(0xFF18251B);
const _secondaryText = Color(0xFF788579);
const _logoAsset = 'assets/images/LOGO AGRIHIRE.jpeg';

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
      backgroundColor: _background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding = constraints.maxWidth >= 600 ? 32.0 : 20.0;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                16,
                horizontalPadding,
                28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _enter(_brandAnimation, _buildBrandHeader()),
                      const SizedBox(height: 24),
                      _enter(_welcomeAnimation, _buildWelcome()),
                      const SizedBox(height: 20),
                      _enter(_heroAnimation, const _HeroIllustration()),
                      const SizedBox(height: 24),
                      Text(
                        'How would you like to continue?',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: _mainText,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.45,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Choose your role to get started.',
                        style: TextStyle(
                          color: _secondaryText,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _enter(
                        _customerAnimation,
                        RoleSelectionCard(
                          key: const ValueKey('customer-role-card'),
                          label: 'HIRE WORKERS',
                          title: "I'm a Customer",
                          description: 'Find trusted workers for your agricultural needs.',
                          icon: Icons.phone_android_rounded,
                          accent: _forestGreen,
                          onTap: () => _openRole(const CustomerLoginScreen()),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _enter(
                        _workerAnimation,
                        RoleSelectionCard(
                          key: const ValueKey('worker-role-card'),
                          label: 'FIND JOBS',
                          title: "I'm a Worker",
                          description: 'Discover jobs, showcase your skills and earn money.',
                          icon: Icons.agriculture_rounded,
                          accent: _secondaryGreen,
                          onTap: () => _openRole(const WorkerAuthScreen()),
                        ),
                      ),
                      const SizedBox(height: 20),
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

  Widget _buildBrandHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _forestGreen.withValues(alpha: 0.08)),
            boxShadow: [
              BoxShadow(
                color: _forestGreen.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            _logoAsset,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AgriHire',
                style: TextStyle(
                  color: _forestGreen,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.55,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'AGRICULTURAL SERVICES',
                style: TextStyle(
                  color: _secondaryText,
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
            color: const Color(0xFFEAF1DF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.eco_rounded, color: _forestGreen, size: 21),
        ),
      ],
    );
  }

  Widget _buildWelcome() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome to AgriHire',
          style: TextStyle(
            color: _mainText,
            fontSize: 29,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.9,
          ),
        ),
        SizedBox(height: 7),
        Text(
          'Growing opportunities, connecting people.',
          style: TextStyle(color: _secondaryText, fontSize: 14, height: 1.45),
        ),
      ],
    );
  }
}

class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.95,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              _logoAsset,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.medium,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x0018251B),
                    Color(0x0018251B),
                    Color(0xB3245C35),
                  ],
                  stops: [0, 0.48, 1],
                ),
              ),
            ),
            Positioned(
              left: 15,
              right: 12,
              bottom: 13,
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Rooted in Indian agriculture',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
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
              border: Border.all(color: const Color(0xFFE7ECE3)),
              boxShadow: [
                BoxShadow(
                  color: _forestGreen.withValues(alpha: 0.055),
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
                          color: _mainText,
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
                          color: _secondaryText,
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
        Icon(Icons.lock_outline_rounded, color: _secondaryText, size: 14),
        Text(
          'A better way to grow, together',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
