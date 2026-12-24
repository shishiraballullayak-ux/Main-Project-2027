import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/models/customer_account.dart';
import '../../core/services/customer_api_client.dart';

typedef CodeSentCallback = void Function(
  String verificationId,
  int? resendToken,
);
typedef PhoneAuthErrorCallback = void Function(String message);

class CustomerAuthService {
  CustomerAuthService({
    FirebaseAuth? auth,
    FirebaseStorage? storage,
    CustomerApiClient? apiClient,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _storageOverride = storage,
       _apiClient = apiClient ?? CustomerApiClient();

  static final CustomerAuthService instance = CustomerAuthService();

  final FirebaseAuth _auth;
  final FirebaseStorage? _storageOverride;
  final CustomerApiClient _apiClient;
  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;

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
  }) async {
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
      return await _apiClient.updateProfile(
        idToken: token,
        name: name,
        email: email,
        address: address,
        state: state,
        district: district,
        location: location,
        pinCode: pinCode,
        profileImage: profileImage,
      );
    } on CustomerApiException catch (error) {
      if (error.statusCode != 401) rethrow;
      final refreshedToken = await user.getIdToken(true);
      if (refreshedToken == null || refreshedToken.isEmpty) rethrow;
      return _apiClient.updateProfile(
        idToken: refreshedToken,
        name: name,
        email: email,
        address: address,
        state: state,
        district: district,
        location: location,
        pinCode: pinCode,
        profileImage: profileImage,
      );
    }
  }

  Future<String> uploadProfileImage(XFile image) async {
    final user = _requireCurrentUser();
    final contentType = image.mimeType ?? 'image/jpeg';
    const supportedTypes = {'image/jpeg', 'image/png', 'image/webp'};
    if (!supportedTypes.contains(contentType)) {
      throw const FormatException('Choose a JPG, PNG, or WebP image.');
    }
    final extension = contentType.split('/').last;
    final reference = _storage.ref().child(
      'customers/${user.uid}/profile.$extension',
    );
    final snapshot = await reference.putData(
      await image.readAsBytes(),
      SettableMetadata(contentType: contentType),
    );
    return snapshot.ref.getDownloadURL();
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
