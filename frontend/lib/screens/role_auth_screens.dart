import 'package:material_ui/material_ui.dart';

const _secondaryGreen = Color(0xFF4C8C45);
const _background = Color(0xFFF7F9F4);
const _mainText = Color(0xFF18251B);
const _secondaryText = Color(0xFF788579);

class WorkerAuthScreen extends StatelessWidget {
  const WorkerAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _RoleAuthPlaceholderScreen(
      roleName: 'Worker',
      icon: Icons.agriculture_rounded,
      accent: _secondaryGreen,
      heading: 'Welcome, worker',
      description: 'Worker sign-in and registration will be connected here.',
    );
  }
}

class _RoleAuthPlaceholderScreen extends StatelessWidget {
  const _RoleAuthPlaceholderScreen({
    required this.roleName,
    required this.icon,
    required this.accent,
    required this.heading,
    required this.description,
  });

  final String roleName;
  final IconData icon;
  final Color accent;
  final String heading;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back to role selection',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          color: _mainText,
        ),
        title: Text(
          '$roleName account',
          style: const TextStyle(
            color: _mainText,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Icon(icon, color: accent, size: 32),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    heading,
                    style: const TextStyle(
                      color: _mainText,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    description,
                    style: const TextStyle(
                      color: _secondaryText,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE7ECE3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: accent,
                          size: 20,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            'This is the separate $roleName authentication entry point. '
                            'Connect the existing sign-in flow here when it is available.',
                            style: const TextStyle(
                              color: _secondaryText,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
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
