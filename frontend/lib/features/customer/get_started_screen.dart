import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';
import '../../core/models/customer_account.dart';

const _forestGreen = Color(0xFF245C35);
const _pageBackground = Color(0xFFF7F9F4);
const _secondaryText = Color(0xFF788579);

class GetStartedScreen extends StatelessWidget {
  const GetStartedScreen({
    required this.account,
    required this.onGetStarted,
    super.key,
  });

  final CustomerAccount account;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7EEDF),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      color: _forestGreen,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    account.name.isEmpty
                        ? context.l10n.welcome
                        : context.l10n.welcomeName(account.name),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFF18251B),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.l10n.setupIntro,
                    style: const TextStyle(
                      color: _secondaryText,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: onGetStarted,
                      style: FilledButton.styleFrom(
                        backgroundColor: _forestGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        context.l10n.getStarted,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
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
