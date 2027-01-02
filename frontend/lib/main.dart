import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/app_language.dart';
import 'core/theme/app_theme.dart';
import 'features/authentication/customer_session_gate.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? firebaseInitializationError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on FirebaseException catch (error) {
    firebaseInitializationError =
        error.message ?? 'Firebase is not configured for this application.';
  }
  runApp(AgriHireApp(firebaseInitializationError: firebaseInitializationError));
}

class AgriHireApp extends StatelessWidget {
  const AgriHireApp({super.key, this.firebaseInitializationError});

  final String? firebaseInitializationError;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, _) => MaterialApp(
        title: 'AgriHire',
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        theme: AppTheme.light,
        home: firebaseInitializationError == null
            ? const CustomerSessionGate()
            : _FirebaseConfigurationScreen(
                message: firebaseInitializationError!,
              ),
      ),
    );
  }
}

class _FirebaseConfigurationScreen extends StatelessWidget {
  const _FirebaseConfigurationScreen({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: AppColors.forestGreen,
                    size: 48,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Firebase setup required',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.forestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Add this Android app to your Firebase project and place '
                    'google-services.json in android/app, then restart AgriHire.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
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
