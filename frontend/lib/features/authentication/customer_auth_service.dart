import 'package:firebase_auth/firebase_auth.dart';

import '../../core/models/customer_account.dart';
import '../../core/models/worker_application.dart';
import '../../core/services/customer_api_client.dart';
import '../../core/services/worker_api_client.dart';

typedef CodeSentCallback = void Function(
  String verificationId,
  int? resendToken,
);
typedef PhoneAuthErrorCallback = void Function(String message);

class CustomerAuthService {
  CustomerAuthService({FirebaseAuth? auth, CustomerApiClient? apiClient})
    : _auth = auth ?? FirebaseAuth.instance,
      _apiClient = apiClient ?? CustomerApiClient();

  static final CustomerAuthService instance = CustomerAuthService();

  final FirebaseAuth _auth;
  final CustomerApiClient _apiClient;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> sendPhoneVerification({
    required String phoneNumber,
    required CodeSentCallback onCodeSent,
    required void Function() onVerificationCompleted,
    required PhoneAuthErrorCallback onVerificationFailed,
    required void Function(String verificationId) onAutoRetrievalTimeout,
    int? forceResendingToken,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        forceResendingToken: forceResendingToken,
        verificationCompleted: (credential) async {
          try {
            await _auth.signInWithCredential(credential);
            onVerificationCompleted();
          } on FirebaseAuthException catch (error) {
            onVerificationFailed(_phoneAuthError(error));
          }
        },
        verificationFailed: (error) {
          onVerificationFailed(_phoneAuthError(error));
        },
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: onAutoRetrievalTimeout,
      );
    } on FirebaseAuthException catch (error) {
      onVerificationFailed(_phoneAuthError(error));
    }
  }

  Future<void> verifySmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    await _auth.signInWithCredential(credential);
  }

  Future<CustomerSession> createOrGetCustomerSession() async {
    final user = _requireCurrentUser();
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw const CustomerApiException(
        code: 'missing_firebase_token',
        message: 'Your sign-in needs to be refreshed. Please sign in again.',
        statusCode: 401,
      );
    }

    try {
      return await _apiClient.createOrGetSession(token);
    } on CustomerApiException catch (error) {
      if (error.statusCode != 401) rethrow;
      final refreshedToken = await user.getIdToken(true);
      if (refreshedToken == null || refreshedToken.isEmpty) rethrow;
      return _apiClient.createOrGetSession(refreshedToken);
    }
  }

  Future<CustomerSession> saveCustomerProfile({
    required String name,
    required String email,
    required String address,
    required String state,
    required String district,
    required String location,
    required String pinCode,
    String? profileImage,
  }) {
    return _withIdToken(
      (token) => _apiClient.updateProfile(
        idToken: token,
        name: name,
        email: email,
        address: address,
        state: state,
        district: district,
        location: location,
        pinCode: pinCode,
        profileImage: profileImage,
      ),
    );
  }

  Future<Set<String>> fetchEnabledStates() => _apiClient.fetchEnabledStates();

  Future<CustomerSession> saveLanguage(String language) {
    return _withIdToken(
      (token) => _apiClient.updateLanguage(idToken: token, language: language),
    );
  }

  Future<WorkerApplication> createWorkerSession() {
    return _withIdToken(WorkerApiClient(_apiClient).createSession);
  }

  Future<WorkerApplication> refreshWorkerSession() async {
    final token = await _requireCurrentUser().getIdToken(true);
    if (token == null || token.isEmpty) {
      throw const CustomerApiException(
        code: 'missing_firebase_token',
        message: 'Your sign-in needs to be refreshed. Please retry.',
        statusCode: 401,
      );
    }
    return WorkerApiClient(_apiClient).createSession(token);
  }

  Future<WorkerApplication> updateWorker(
    String path,
    Map<String, dynamic> body,
  ) {
    return _withIdToken(
      (token) => WorkerApiClient(_apiClient).update(token, path, body),
    );
  }

  Future<WorkerApplication> requestWorkerWork(Map<String, dynamic> body) {
    return _withIdToken(
      (token) => WorkerApiClient(_apiClient).requestWork(token, body),
    );
  }

  Future<void> verifyWorkerPhone({
    required String phoneNumber,
    required CodeSentCallback onCodeSent,
    required void Function() onVerificationCompleted,
    required PhoneAuthErrorCallback onVerificationFailed,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (credential) async {
          try {
            await updateWorkerPhone(credential);
            onVerificationCompleted();
          } on FirebaseAuthException catch (error) {
            onVerificationFailed(_phoneAuthError(error));
          } on CustomerApiException catch (error) {
            onVerificationFailed(error.message);
          }
        },
        verificationFailed: (error) =>
            onVerificationFailed(_phoneAuthError(error)),
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: (_) {},
      );
    } on FirebaseAuthException catch (error) {
      onVerificationFailed(_phoneAuthError(error));
    }
  }

  Future<void> updateWorkerPhone(PhoneAuthCredential credential) async {
    final user = _requireCurrentUser();
    await user.updatePhoneNumber(credential);
  }

  Future<T> _withIdToken<T>(Future<T> Function(String token) request) async {
    final user = _requireCurrentUser();
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) {
      throw const CustomerApiException(
        code: 'missing_firebase_token',
        message: 'Your sign-in needs to be refreshed. Please retry.',
        statusCode: 401,
      );
    }
    try {
      return await request(token);
    } on CustomerApiException catch (error) {
      if (error.statusCode != 401) rethrow;
      final refreshedToken = await user.getIdToken(true);
      if (refreshedToken == null || refreshedToken.isEmpty) rethrow;
      return request(refreshedToken);
    }
  }

  Future<void> signOut() => _auth.signOut();

  User _requireCurrentUser() {
    final user = _auth.currentUser;
    if (user == null) {
      throw const CustomerApiException(
        code: 'authentication_required',
        message: 'Sign in with your mobile number to continue.',
        statusCode: 401,
      );
    }
    return user;
  }

  String _phoneAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-phone-number':
        return 'Enter a valid Indian mobile number.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a while and try again.';
      case 'quota-exceeded':
        return 'SMS verification is temporarily unavailable. Please try later.';
      case 'operation-not-allowed':
        return 'Phone sign-in is not enabled for this Firebase project.';
      case 'session-expired':
        return 'This verification session expired. Request a new code.';
      case 'invalid-verification-code':
        return 'That code is not valid. Check it and try again.';
      default:
        return 'We could not verify your number. Please try again.';
    }
  }
}
