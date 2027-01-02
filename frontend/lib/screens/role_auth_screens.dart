import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/worker/worker_apply_screen.dart';
import '../features/worker/worker_login_screen.dart';
import 'role_selection_screen.dart';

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
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(title: const Text('Worker Login'), centerTitle: true),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final applyCard = RoleSelectionCard(
              key: const ValueKey('worker-apply-card'),
              label: 'NEW WORKER',
              title: 'Apply',
              description: 'Register and book your verification date.',
              icon: Icons.assignment_outlined,
              accent: AppColors.secondaryGreen,
              onTap: () => _open(context, const WorkerApplyScreen()),
            );
            final loginCard = RoleSelectionCard(
              key: const ValueKey('worker-login-card'),
              label: 'APPROVED WORKER',
              title: 'Login',
              description: 'Sign in with your mobile number and OTP.',
              icon: Icons.login_rounded,
              accent: AppColors.forestGreen,
              onTap: () => _open(context, const WorkerLoginScreen()),
            );

            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 32 : 24,
                  12,
                  isWide ? 32 : 24,
                  32,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWide ? 700 : 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Welcome, worker',
                        style: TextStyle(
                          color: AppColors.mainText,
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
                          color: AppColors.secondaryText,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 26),
                      if (isWide)
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: applyCard),
                              const SizedBox(width: 14),
                              Expanded(child: loginCard),
                            ],
                          ),
                        )
                      else ...[
                        applyCard,
                        const SizedBox(height: 12),
                        loginCard,
                      ],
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
