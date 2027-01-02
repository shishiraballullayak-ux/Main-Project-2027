import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'package:agri_hire/core/l10n/app_language.dart';
import 'package:agri_hire/features/authentication/customer_login_screen.dart';
import 'package:agri_hire/features/customer/get_started_screen.dart';
import 'package:agri_hire/core/models/customer_account.dart';
import 'package:agri_hire/screens/role_auth_screens.dart';
import 'package:agri_hire/screens/role_selection_screen.dart';
import 'package:agri_hire/screens/splash_screen.dart';

class _FakeVideoPlatform extends VideoPlayerPlatform {
  _FakeVideoPlatform({this.fails = false});

  final bool fails;
  Duration position = Duration.zero;

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    if (fails) throw StateError('no video');
    return 1;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 10),
      size: const Size(848, 478),
    ),
  );

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();

  @override
  Future<Duration> getPosition(int playerId) async => position;

  @override
  Future<void> play(int playerId) async {}

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {}

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(
    int playerId,
    bool prevents,
  ) async {}

  @override
  Future<void> dispose(int playerId) async {}
}

double _logoOpacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('splash-logo')),
            matching: find.byType(FadeTransition),
          )
          .first,
    )
    .opacity
    .value;

void main() {
  testWidgets('splash plays the video alone, then reveals and holds the logo', (
    WidgetTester tester,
  ) async {
    final platform = _FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(home: SplashScreen(onFinished: () => finished = true)),
    );
    await tester.pump();

    for (var second = 1; second < 7; second++) {
      platform.position = Duration(seconds: second);
      await tester.pump(const Duration(seconds: 1));
    }
    expect(_logoOpacity(tester), 0);

    platform.position = const Duration(seconds: 7);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(_logoOpacity(tester), 1);
    expect(finished, isFalse);

    await tester.pump(const Duration(seconds: 1));
    expect(finished, isTrue);
  });

  for (final (name, fails) in [('stalls', false), ('cannot load', true)]) {
    testWidgets('splash falls back to the logo when the video $name', (
      WidgetTester tester,
    ) async {
      VideoPlayerPlatform.instance = _FakeVideoPlatform(fails: fails);
      var finished = false;
      await tester.pumpWidget(
        MaterialApp(home: SplashScreen(onFinished: () => finished = true)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 600));
      expect(_logoOpacity(tester), 1);

      await tester.pump(const Duration(seconds: 1));
      expect(finished, isTrue);
    });
  }

  testWidgets('splash can be skipped', (WidgetTester tester) async {
    VideoPlayerPlatform.instance = _FakeVideoPlatform();
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(home: SplashScreen(onFinished: () => finished++)),
    );
    await tester.pump();
    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(seconds: 15));

    expect(finished, 1);
  });

  testWidgets('splash is skipped when animations are disabled', (
    WidgetTester tester,
  ) async {
    var finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: SplashScreen(onFinished: () => finished = true),
        ),
      ),
    );

    expect(finished, isTrue);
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
