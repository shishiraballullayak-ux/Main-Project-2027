import 'package:agri_hire/core/models/customer_account.dart';
import 'package:agri_hire/features/customer/customer_home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('top-left menu lists every section and routes actions', (
    tester,
  ) async {
    var profileTaps = 0;
    var logouts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: CustomerHomeScreen(
          account: CustomerAccount.fromJson(const {
            'name': 'Customer',
            'accountNumber': 'AGR-CUS-AAAAAA',
          }),
          onProfileTap: () => profileTaps++,
          onLogout: () async => logouts++,
        ),
      ),
    );

    Future<void> choose(String item) async {
      await tester.tap(find.byTooltip('Open menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, item));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    for (final item in [
      'My Profile',
      'Book Worker',
      'My Booking',
      'Booking History',
      'Payment and Transaction',
      'Settings',
      'Logout',
    ]) {
      expect(find.widgetWithText(ListTile, item), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(ListTile, 'Book Worker'));
    await tester.pumpAndSettle();
    expect(find.text('This section is coming soon.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await choose('My Profile');
    await choose('Logout');
    expect(profileTaps, 1);
    expect(logouts, 1);
  });
}
