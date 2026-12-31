import 'package:material_ui/material_ui.dart';

import '../features/worker/worker_apply_screen.dart';
import '../features/worker/worker_login_screen.dart';
import 'role_selection_screen.dart';

const _forestGreen = Color(0xFF245C35);
const _secondaryGreen = Color(0xFF4C8C45);
const _background = Color(0xFFF7F9F4);
const _mainText = Color(0xFF18251B);
const _secondaryText = Color(0xFF788579);

/// The "Worker Login" page with the Apply and Login options.
class WorkerAuthScreen extends StatelessWidget {
  const WorkerAuthScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: const Text('Worker Login'),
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
                  const Text(
                    'Welcome, worker',
                    style: TextStyle(
                      color: _mainText,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Apply to become a verified worker, or log in once your '
                    'application is approved.',
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  RoleSelectionCard(
                    key: const ValueKey('worker-apply-card'),
                    label: 'NEW WORKER',
                    title: 'Apply',
                    description: 'Register and book your verification date.',
                    icon: Icons.assignment_outlined,
                    accent: _secondaryGreen,
                    onTap: () => _open(context, const WorkerApplyScreen()),
                  ),
                  const SizedBox(height: 12),
                  RoleSelectionCard(
                    key: const ValueKey('worker-login-card'),
                    label: 'APPROVED WORKER',
                    title: 'Login',
                    description: 'Sign in with your mobile number and OTP.',
                    icon: Icons.login_rounded,
                    accent: _forestGreen,
                    onTap: () => _open(context, const WorkerLoginScreen()),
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
