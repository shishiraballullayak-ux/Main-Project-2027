import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_language.dart';
import '../../core/models/customer_account.dart';
import '../../core/services/customer_api_client.dart';
import '../../features/customer/customer_home_screen.dart';
import '../../features/customer/get_started_screen.dart';
import '../../features/customer/profile_setup_screen.dart';
import '../../features/worker/worker_home_screen.dart';
import '../../screens/role_selection_screen.dart';
import '../../screens/splash_screen.dart';
import 'customer_auth_service.dart';
import 'sign_in_role_store.dart';

const _forestGreen = Color(0xFF245C35);
const _pageBackground = Color(0xFFF7F9F4);

class CustomerSessionGate extends StatefulWidget {
  const CustomerSessionGate({super.key});

  @override
  State<CustomerSessionGate> createState() => _CustomerSessionGateState();
}

class _CustomerSessionGateState extends State<CustomerSessionGate> {
  final CustomerAuthService _authService = CustomerAuthService.instance;
  StreamSubscription<User?>? _authSubscription;
  User? _user;
  CustomerSession? _session;
  CustomerApiException? _sessionError;
  Object? _authStreamError;
  bool _hasReceivedInitialAuthState = false;
  bool _showIntro = false;
  bool _hasStartedProfileSetup = false;
  bool _isLoadingSession = false;
  bool _isWorker = false;

  @override
  void initState() {
    super.initState();
    _authSubscription = _authService.authStateChanges.listen(
      _handleAuthState,
      onError: _handleAuthStreamError,
    );
  }

  void _handleAuthState(User? user) {
    final isFirstEvent = !_hasReceivedInitialAuthState;
    _hasReceivedInitialAuthState = true;
    // Screens before the customer's account loads are always in English.
    applyLanguage('en');
    setState(() {
      _user = user;
      _isWorker = false;
      _showIntro = isFirstEvent && user == null;
      _session = null;
      _sessionError = null;
      _authStreamError = null;
      _hasStartedProfileSetup = false;
      _isLoadingSession = user != null;
    });
    if (user != null) unawaited(_loadSession(user));
  }

  Future<void> _loadSession(User user) async {
    final role = await SignInRoleStore.read();
    if (!mounted || _user?.uid != user.uid) return;
    if (role == SignInRole.worker) {
      setState(() {
        _isWorker = true;
        _isLoadingSession = false;
      });
      return;
    }
    await _loadCustomerSession(user);
  }

  void _handleAuthStreamError(Object error) {
    setState(() {
      _hasReceivedInitialAuthState = true;
      _authStreamError = error;
      _isLoadingSession = false;
    });
  }

  Future<void> _loadCustomerSession(User user) async {
    try {
      final session = await _authService.createOrGetCustomerSession();
      if (!mounted || _user?.uid != user.uid) return;
      if (session.customer.role != 'customer') {
        setState(() {
          _sessionError = const CustomerApiException(
            code: 'role_mismatch',
            message:
                'This account does not have access to the customer experience.',
            statusCode: 403,
          );
          _isLoadingSession = false;
        });
        return;
      }
      applyLanguage(session.customer.language);
      setState(() {
        _session = session;
        _sessionError = null;
        _isLoadingSession = false;
      });
    } on CustomerApiException catch (error) {
      if (!mounted || _user?.uid != user.uid) return;
      if (error.statusCode == 401) {
        await _signOutAfterInvalidSession();
        return;
      }
      setState(() {
        _sessionError = error;
        _isLoadingSession = false;
      });
    } on FirebaseAuthException catch (error) {
      if (!mounted || _user?.uid != user.uid) return;
      if (const {
        'user-disabled',
        'user-not-found',
        'user-token-expired',
      }.contains(error.code)) {
        await _signOutAfterInvalidSession();
        return;
      }
      setState(() {
        _sessionError = CustomerApiException(
          code: error.code,
          message: error.code == 'network-request-failed'
              ? 'We could not restore your account. Check your connection and retry.'
              : 'Your sign-in could not be refreshed. Please retry.',
          isNetworkError: error.code == 'network-request-failed',
        );
        _isLoadingSession = false;
      });
    } on FormatException {
      if (!mounted || _user?.uid != user.uid) return;
      setState(() {
        _sessionError = const CustomerApiException(
          code: 'invalid_server_response',
          message: 'AgriHire returned an invalid response. Please retry.',
          isNetworkError: true,
        );
        _isLoadingSession = false;
      });
    }
  }

  Future<void> _signOutAfterInvalidSession() async {
    try {
      await _authService.signOut();
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _sessionError = CustomerApiException(
          code: error.code,
          message:
              'Your session expired. Sign out and verify your number again.',
        );
        _isLoadingSession = false;
      });
    }
  }

  void _finishIntro() {
    if (!mounted) return;
    setState(() => _showIntro = false);
  }

  Future<void> _retrySession() async {
    final user = _user;
    if (user == null) return;
    setState(() {
      _sessionError = null;
      _isLoadingSession = true;
    });
    await _loadCustomerSession(user);
  }

  Future<void> _signOut() => _authService.signOut();

  void _updateCustomerSession(CustomerSession session) {
    setState(() {
      _session = session;
      _hasStartedProfileSetup = false;
    });
  }

  Future<void> _selectLanguage(String code) async {
    final userId = _user?.uid;
    final session = await _authService.saveLanguage(code);
    // Ignore the result if the account changed while saving.
    if (!mounted || _user?.uid != userId) return;
    applyLanguage(session.customer.language);
    _updateCustomerSession(session);
  }

  void _openCustomerProfile(User user, CustomerAccount account) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ProfileSetupScreen(
          user: user,
          account: account,
          authService: _authService,
          onProfileSaved: _updateCustomerSession,
          isEditing: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasReceivedInitialAuthState) return const _SessionLoadingScreen();
    if (_authStreamError != null) {
      return _SessionRetryScreen(
        title: 'Unable to check your sign-in',
        message: 'Your Firebase session could not be checked. Retry without losing your account.',
        onRetry: () {
          setState(() {
            _hasReceivedInitialAuthState = false;
            _authStreamError = null;
          });
          _authSubscription?.cancel();
          _authSubscription = _authService.authStateChanges.listen(
            _handleAuthState,
            onError: _handleAuthStreamError,
          );
        },
        onSignOut: _signOut,
      );
    }

    final user = _user;
    if (user == null) {
      return SplashTransition(
        showSplash: _showIntro,
        onFinished: _finishIntro,
        child: const RoleSelectionScreen(),
      );
    }
    if (_isLoadingSession) return const _SessionLoadingScreen();
    if (_isWorker) {
      return WorkerHomeScreen(
        key: ValueKey(user.uid),
        authService: _authService,
      );
    }

    final sessionError = _sessionError;
    if (sessionError != null) {
      final isSuspended = sessionError.code == 'customer_suspended';
      return _SessionRetryScreen(
        title: isSuspended
            ? 'Account temporarily unavailable'
            : sessionError.code == 'state_unavailable'
            ? 'Not available in your state'
            : 'Can’t load your account',
        message: isSuspended
            ? 'This customer account is suspended. Contact AgriHire support for help.'
            : sessionError.message,
        onRetry: _retrySession,
        onSignOut: _signOut,
        isSuspended: isSuspended,
      );
    }

    final session = _session;
    if (session == null) return const _SessionLoadingScreen();
    if (session.needsProfileSetup) {
      if (session.isNewCustomer && !_hasStartedProfileSetup) {
        return GetStartedScreen(
          account: session.customer,
          onGetStarted: () => setState(() => _hasStartedProfileSetup = true),
        );
      }
      return ProfileSetupScreen(
        user: user,
        account: session.customer,
        authService: _authService,
        onProfileSaved: _updateCustomerSession,
      );
    }
    return CustomerHomeScreen(
      account: session.customer,
      onProfileTap: () => _openCustomerProfile(user, session.customer),
      onLogout: _signOut,
      onLanguageSelected: _selectLanguage,
    );
  }
}

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: _pageBackground,
      body: Center(child: CircularProgressIndicator(color: _forestGreen)),
    );
  }
}

class _SessionRetryScreen extends StatelessWidget {
  const _SessionRetryScreen({
    required this.title,
    required this.message,
    required this.onRetry,
    required this.onSignOut,
    this.isSuspended = false,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;
  final Future<void> Function() onSignOut;
  final bool isSuspended;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSuspended
                        ? Icons.lock_outline_rounded
                        : Icons.cloud_sync_outlined,
                    color: _forestGreen,
                    size: 48,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _forestGreen,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onRetry,
                      child: Text(isSuspended ? 'Retry status' : 'Retry'),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await onSignOut();
                    },
                    child: const Text('Sign out'),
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
