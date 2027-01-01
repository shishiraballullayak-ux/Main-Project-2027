import 'dart:convert';

import 'package:agri_hire/core/l10n/app_language.dart';
import 'package:agri_hire/core/models/customer_account.dart';
import 'package:agri_hire/core/services/indian_location_directory.dart';
import 'package:agri_hire/features/authentication/customer_auth_service.dart';
import 'package:agri_hire/features/customer/profile_setup_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

const _newAccount = CustomerAccount(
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

const _savedAccount = CustomerAccount(
  id: 'mongo-customer-id',
  firebaseUid: 'firebase-user-id',
  accountNumber: 'AGR-CUS-AAAAAA',
  phoneNumber: '+919876543210',
  name: 'Saved Customer',
  email: 'saved@example.com',
  profileImage: 'data:image/png;base64,$_pixel',
  address: '3 Test Street',
  state: 'Kerala',
  district: 'Ernakulam',
  location: 'Kochi',
  pinCode: '682001',
  profileComplete: true,
  role: 'customer',
  isVerified: true,
  accountStatus: 'active',
);

const _pixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/lS8AAAAASUVORK5CYII=';

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  final field = find.byKey(ValueKey(key)).first;
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
}

void main() {
  testWidgets('new customer picks a location and photo, then saves', (
    tester,
  ) async {
    var profileSaved = false;
    final authService = _TestCustomerAuthService(_savedAccount);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        home: ProfileSetupScreen(
          user: _TestUser(),
          account: _newAccount,
          authService: authService,
          onProfileSaved: (_) => profileSaved = true,
          locationDirectory: IndianLocationDirectory(bundle: _TestBundle()),
          imagePicker: _TestImagePicker(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Remove photo'), findsNothing);

    await _tapVisible(tester, find.byKey(const ValueKey('state-empty')));
    // Disabled states are not offered.
    expect(find.text('Karnataka'), findsNothing);
    await _tapVisible(tester, find.text('Kerala'));
    await _tapVisible(tester, find.byKey(const ValueKey('district-empty')));
    await _tapVisible(tester, find.text('Ernakulam'));
    await _tapVisible(tester, find.byKey(const ValueKey('locality-empty')));
    expect(find.text('Hamlet / Locality'), findsOneWidget);
    await _tapVisible(tester, find.text('Kochi'));
    await _enter(tester, 'name-field', 'Customer');
    await _enter(tester, 'address-line-field', '3 Test Street');
    await _enter(tester, 'pin-code-field', '682001');
    await _tapVisible(tester, find.byTooltip('Choose profile photo'));
    // The spinner stays until the session gate replaces this screen.
    await tester.ensureVisible(find.text('Save and continue'));
    await tester.tap(find.text('Save and continue'));
    await tester.pump();

    expect(profileSaved, isTrue);
    expect(authService.savedState, 'Kerala');
    expect(authService.savedDistrict, 'Ernakulam');
    expect(authService.savedLocation, 'Kochi');
    expect(authService.savedProfileImage, 'data:image/png;base64,$_pixel');
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved profile can be edited and its photo removed', (
    tester,
  ) async {
    final authService = _TestCustomerAuthService(_savedAccount);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        home: ProfileSetupScreen(
          user: _TestUser(),
          account: _savedAccount,
          authService: authService,
          onProfileSaved: (_) {},
          isEditing: true,
          locationDirectory: IndianLocationDirectory(bundle: _TestBundle()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AGR-CUS-AAAAAA'), findsOneWidget);
    for (final value in ['Saved Customer', 'Kerala', 'Ernakulam', 'Kochi']) {
      expect(find.text(value), findsOneWidget);
    }

    await _tapVisible(tester, find.text('Remove photo'));
    await _tapVisible(tester, find.byKey(const ValueKey('locality-Kochi')));
    await tester.enterText(find.byType(TextField).last, 'My Hamlet');
    await tester.pump();
    await _tapVisible(tester, find.text('Use "My Hamlet"'));
    await _tapVisible(tester, find.text('Save'));

    expect(authService.savedProfileImage, '');
    expect(authService.savedLocation, 'My Hamlet');
    expect(find.text('Profile saved.'), findsOneWidget);
    expect(find.text('My profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _TestBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final data = key.endsWith('index.json')
        ? {
            'states': [
              {
                'code': '32',
                'name': 'Kerala',
                'districts': [
                  {'code': '555', 'name': 'Ernakulam'},
                ],
              },
              {'code': '29', 'name': 'Karnataka', 'districts': []},
            ],
          }
        : {
            '555': {
              'cities': ['Kochi'],
              'villages': ['Kumbalangi'],
              'hamlets': ['Kallanchery'],
            },
          };
    return ByteData.sublistView(utf8.encode(jsonEncode(data)));
  }
}

class _TestUser implements User {
  @override
  String? get phoneNumber => '+919876543210';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestCustomerAuthService implements CustomerAuthService {
  _TestCustomerAuthService(this.customer);

  final CustomerAccount customer;
  String? savedState;
  String? savedDistrict;
  String? savedLocation;
  String? savedProfileImage;

  @override
  Future<Set<String>> fetchEnabledStates() async => {'Kerala'};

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
    savedState = state;
    savedDistrict = district;
    savedLocation = location;
    savedProfileImage = profileImage;
    return CustomerSession(
      customer: customer,
      needsProfileSetup: false,
      isNewCustomer: false,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestImagePicker implements ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    return XFile.fromData(base64Decode(_pixel), name: 'profile.png');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
