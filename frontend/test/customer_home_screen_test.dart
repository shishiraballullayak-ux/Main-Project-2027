import 'package:agri_hire/core/l10n/app_language.dart';
import 'package:agri_hire/core/models/customer_account.dart';
import 'package:agri_hire/core/services/indian_location_directory.dart';
import 'package:agri_hire/features/customer/customer_home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _account = CustomerAccount.fromJson(const {
  'name': 'Customer',
  'accountNumber': 'AGR-CUS-AAAAAA',
});

Widget _app({VoidCallback? onProfileTap, Future<void> Function()? onLogout}) {
  return ValueListenableBuilder<Locale>(
    valueListenable: appLocale,
    builder: (context, locale, _) => MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: CustomerHomeScreen(
        account: _account,
        onProfileTap: onProfileTap ?? () {},
        onLogout: onLogout ?? () async {},
        onLanguageSelected: (code) async => applyLanguage(code),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _item(String title) => find.widgetWithText(ListTile, title);

void main() {
  setUp(() => applyLanguage('en'));

  testWidgets('menu lists every section, with a settings sub-menu', (
    tester,
  ) async {
    var profileTaps = 0;
    var logouts = 0;
    await tester.pumpWidget(
      _app(onProfileTap: () => profileTaps++, onLogout: () async => logouts++),
    );

    await _tap(tester, find.byTooltip('Open menu'));
    for (final item in [
      'My Profile',
      'Book Worker',
      'My Booking',
      'Booking History',
      'Payment and Transaction',
      'Settings',
      'Logout',
    ]) {
      expect(_item(item), findsOneWidget);
    }

    await _tap(tester, _item('Settings'));
    for (final item in [
      'Language',
      'Help & Support',
      'Terms and Conditions',
      'Privacy Policy',
      'About AgriHire',
    ]) {
      expect(_item(item), findsOneWidget);
    }
    expect(_item('Logout'), findsNothing);
    await _tap(tester, _item('Privacy Policy'));
    expect(find.text('Information we collect'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tap(tester, find.byTooltip('Open menu'));
    await _tap(tester, _item('My Profile'));
    await _tap(tester, find.byTooltip('Open menu'));
    await _tap(tester, _item('Logout'));
    expect(profileTaps, 1);
    expect(logouts, 1);
  });

  testWidgets('choosing a language translates the app', (tester) async {
    await tester.pumpWidget(_app());
    await _tap(tester, find.byTooltip('Open menu'));
    await _tap(tester, _item('Settings'));
    await _tap(tester, _item('Language'));
    await _tap(tester, find.byKey(const ValueKey('language-hi')));

    final hindi = lookupAppLocalizations(const Locale('hi'));
    expect(find.text(hindi.settingsLanguage), findsOneWidget);
    expect(find.text(hindi.languageSaved), findsOneWidget);
    await _tap(tester, find.byType(BackButton));
    expect(find.text(hindi.exploreServices), findsOneWidget);
    expect(find.text('Explore services'), findsNothing);
    expect(find.text('AGR-CUS-AAAAAA'), findsOneWidget);
  });

  testWidgets('every language fits a small phone screen', (tester) async {
    tester.view.physicalSize = const Size(360, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());

    for (final language in appLanguages) {
      applyLanguage(language.code);
      await tester.pumpAndSettle();
      final strings = lookupAppLocalizations(Locale(language.code));
      expect(find.text(strings.exploreServices), findsOneWidget);
      await _tap(tester, find.byTooltip(strings.openMenu));
      await _tap(tester, _item(strings.menuSettings));
      expect(_item(strings.settingsAbout), findsOneWidget);
      // Close the drawer before switching to the next language.
      tester.state<ScaffoldState>(find.byType(Scaffold).first).closeDrawer();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: language.code);
    }
  });

  testWidgets('every state has a name in every language', (tester) async {
    final states = await tester.runAsync(IndianLocationDirectory().fetchStates);
    expect(states, isNotEmpty);
    for (final language in appLanguages) {
      final strings = lookupAppLocalizations(Locale(language.code));
      for (final state in states!) {
        expect(
          strings.stateName('s${state.code}'),
          isNotEmpty,
          reason: '${state.name} in ${language.code}',
        );
      }
    }
  });
}
