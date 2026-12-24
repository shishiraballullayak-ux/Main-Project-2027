import 'dart:convert';

import 'package:agri_hire/core/models/customer_account.dart';
import 'package:agri_hire/core/services/indian_location_api_client.dart';
import 'package:agri_hire/features/authentication/customer_auth_service.dart';
import 'package:agri_hire/features/customer/profile_setup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'allows profile setup to continue after optional photo upload failure',
    (tester) async {
      const account = CustomerAccount(
        id: 'mongo-customer-id',
        firebaseUid: 'firebase-user-id',
        accountNumber: 'AGR-CUS-AAAAAA',
        phoneNumber: '+919876543210',
        name: '',
        email: '',
        profileImage: '',
        address: '',
        state: '',
        district: '',
        location: '',
        pinCode: '',
        profileComplete: false,
        role: 'customer',
        isVerified: true,
        accountStatus: 'active',
      );
      var profileSaved = false;
      final imagePicker = _TestImagePicker();
      final authService = _TestCustomerAuthService(
        session: const CustomerSession(
          customer: account,
          needsProfileSetup: false,
          isNewCustomer: false,
        ),
        failPhotoUpload: true,
      );
      final locationApi = IndianLocationApiClient(
        client: MockClient((request) async {
          final responseData = switch (request.url.path.split('/').last) {
            'states' => [
              {'code': '32', 'name': 'Kerala'},
            ],
            'districts' => [
              {'code': '555', 'name': 'Ernakulam'},
            ],
            'subdistricts' || 'blocks' => [
              {'code': '1', 'name': 'Kochi'},
            ],
            _ => throw StateError('Unexpected location endpoint.'),
          };
          return http.Response(
            jsonEncode({'success': true, 'data': responseData}),
            200,
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: ProfileSetupScreen(
            user: _TestUser(),
            account: account,
            authService: authService,
            onProfileSaved: (_) => profileSaved = true,
            locationApiClient: locationApi,
            imagePicker: imagePicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('state-empty')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kerala'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('district-empty')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ernakulam'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const ValueKey('locality-field')));
      await tester.tap(find.byKey(const ValueKey('locality-field')));
      await tester.enterText(
        find.byKey(const ValueKey('locality-field')),
        'Kochi',
      );
      await tester.pump();

      expect(find.byType(ListTile), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();
      final nameField = find.byKey(const ValueKey('name-field')).first;
      await tester.ensureVisible(nameField);
      await tester.enterText(nameField, 'Customer');
      final pinCodeField = find.byKey(const ValueKey('pin-code-field')).first;
      await tester.ensureVisible(pinCodeField);
      await tester.enterText(pinCodeField, '682001');
      final addressLineField = find
          .byKey(const ValueKey('address-line-field'))
          .first;
      await tester.ensureVisible(addressLineField);
      await tester.enterText(addressLineField, '3 Test Street');

      await tester.ensureVisible(find.byTooltip('Choose profile photo'));
      await tester.tap(find.byTooltip('Choose profile photo'));
      await tester.pumpAndSettle();
      expect(imagePicker.pickCount, 1);
      expect(find.byType(Image), findsOneWidget);
      await tester.ensureVisible(find.text('Save and continue'));
      await tester.tap(find.text('Save and continue'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(authService.photoUploadCount, 1);
      expect(
        find.text(
          'Your photo could not be uploaded. Retry or continue without it.',
        ),
        findsOneWidget,
      );
      expect(find.text('Continue without photo'), findsOneWidget);
      await tester.ensureVisible(find.text('Continue without photo'));
      await tester.tap(find.text('Continue without photo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(profileSaved, isTrue);
      expect(authService.photoUploadCount, 1);
      expect(authService.profileSaveCount, 1);
      expect(authService.savedProfileImage, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}

class _TestUser implements User {
  @override
  String? get phoneNumber => '+919876543210';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestCustomerAuthService implements CustomerAuthService {
  _TestCustomerAuthService({this.session, this.failPhotoUpload = false});

  final CustomerSession? session;
  final bool failPhotoUpload;
  int photoUploadCount = 0;
  int profileSaveCount = 0;
  String? savedProfileImage;

  @override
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
    profileSaveCount++;
    savedProfileImage = profileImage;
    return session ?? (throw StateError('A test session is required.'));
  }

  @override
  Future<String> uploadProfileImage(XFile image) async {
    photoUploadCount++;
    if (failPhotoUpload) {
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'storage/unauthorized',
      );
    }
    return 'https://storage.example/profile.png';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestImagePicker implements ImagePicker {
  int pickCount = 0;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    pickCount++;
    return XFile.fromData(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/lS8AAAAASUVORK5CYII=',
      ),
      name: 'profile.png',
      mimeType: 'image/png',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
