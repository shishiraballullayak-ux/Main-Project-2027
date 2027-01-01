import 'package:agri_hire/core/l10n/app_language.dart';
import 'package:agri_hire/core/models/worker_application.dart';
import 'package:agri_hire/features/authentication/customer_auth_service.dart';
import 'package:agri_hire/features/worker/worker_home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class FakeWorkerAuth implements CustomerAuthService {
  final dates = <String>{};

  WorkerApplication get worker => WorkerApplication(
    applicationNumber: 'AGR-WRK-ABCDEF',
    name: 'Ravi',
    phoneNumber: '+919876543210',
    email: '',
    age: 30,
    state: 'Karnataka',
    district: 'Udupi',
    booking: const SlotBooking(
      workTypes: ['Harvesting'],
      verificationDate: '2027-01-01',
      status: 'APPROVED',
    ),
    availableDates: dates.toList(),
  );

  @override
  Future<WorkerApplication> createWorkerSession() async => worker;

  @override
  Future<WorkerApplication> updateWorker(
    String path,
    Map<String, dynamic> body,
  ) async {
    if (path == 'availability') {
      if (body['available'] == true) {
        dates.add(body['date'] as String);
      } else {
        dates.remove(body['date']);
      }
    }
    return worker;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('worker navigation and saved availability', (tester) async {
    final auth = FakeWorkerAuth();
    applyLanguage('en');
    await tester.pumpWidget(
      MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: WorkerHomeScreen(authService: auth),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Worker ID: AGR-WRK-ABCDEF'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    for (final item in [
      'Set availability',
      'Work',
      'Work history',
      'Payment history',
      'Notifications',
    ]) {
      expect(find.text(item), findsOneWidget);
    }
    await tester.tap(find.text('Set availability'));
    await tester.pumpAndSettle();

    final india = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final date = DateTime(india.year, india.month, india.day);
    final key = DateFormat('yyyy-MM-dd', 'en').format(date);
    await tester.tap(find.text('${date.day}'));
    await tester.pumpAndSettle();
    expect(auth.dates, contains(key));
    await tester.tap(find.text('${date.day}'));
    await tester.pumpAndSettle();
    expect(auth.dates, isNot(contains(key)));
  });
}
