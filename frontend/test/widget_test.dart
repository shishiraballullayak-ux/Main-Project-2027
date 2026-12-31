import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agri_hire/core/l10n/app_language.dart';
import 'package:agri_hire/features/authentication/customer_login_screen.dart';
import 'package:agri_hire/features/customer/get_started_screen.dart';
import 'package:agri_hire/core/models/customer_account.dart';
import 'package:agri_hire/screens/role_auth_screens.dart';
import 'package:agri_hire/screens/role_selection_screen.dart';
import 'package:agri_hire/screens/splash_screen.dart';

void main() {
  testWidgets('shows the Agri Hire splash logo', (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(home: SplashScreen(onFinished: () {})));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('new customers can continue from Get Started', (
    WidgetTester tester,
  ) async {
    var started = false;
    const account = CustomerAccount(
      id: 'customer-id',
      firebaseUid: 'firebase-uid',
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

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        home: GetStartedScreen(
          account: account,
          onGetStarted: () => started = true,
        ),
      ),
    );

    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    expect(started, isTrue);
  });

  testWidgets('offers separate customer and worker roles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to AgriHire'), findsOneWidget);
    expect(find.text("I'm a Customer"), findsOneWidget);
    expect(find.text("I'm a Worker"), findsOneWidget);
  });

  testWidgets('customer role opens its own authentication entry point', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('customer-role-card')),
    );
    await tester.tap(find.byKey(const ValueKey('customer-role-card')));
    await tester.pumpAndSettle();

    expect(find.byType(CustomerLoginScreen), findsOneWidget);
    expect(find.text('Welcome to AgriHire'), findsOneWidget);
    expect(find.text('Mobile Number'), findsOneWidget);
  });

  testWidgets('worker role opens its own authentication entry point', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('worker-role-card')));
    await tester.tap(find.byKey(const ValueKey('worker-role-card')));
    await tester.pumpAndSettle();

    expect(find.byType(WorkerAuthScreen), findsOneWidget);
    expect(find.text('Worker Login'), findsOneWidget);
    expect(find.text('Apply'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('rejects invalid Indian mobile numbers before requesting OTP', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CustomerLoginScreen()));
    await tester.enterText(find.byType(TextFormField), '1234567890');
    await tester.ensureVisible(find.text('Get OTP'));
    await tester.tap(find.text('Get OTP'));
    await tester.pump();

    expect(
      find.text('Enter a valid 10-digit Indian mobile number.'),
      findsOneWidget,
    );
  });

  testWidgets('role selection scrolls on a compact screen without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: RoleSelectionScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const ValueKey('worker-role-card')));
    expect(find.text("I'm a Worker"), findsOneWidget);
  });
}
