import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agri_hire/core/l10n/app_language.dart';
import 'package:agri_hire/core/models/worker_application.dart';
import 'package:agri_hire/core/services/customer_api_client.dart';
import 'package:agri_hire/core/services/indian_location_directory.dart';
import 'package:agri_hire/core/services/worker_api_client.dart';
import 'package:agri_hire/features/authentication/customer_auth_service.dart';
import 'package:agri_hire/features/worker/worker_apply_screen.dart';

class _FakeLocations extends IndianLocationDirectory {
  @override
  Future<List<IndianLocationOption>> fetchStates() async => const [
    IndianLocationOption(code: '29', name: 'Karnataka'),
  ];

  @override
  Future<List<IndianLocationOption>> fetchDistricts(String stateCode) async =>
      const [IndianLocationOption(code: '1', name: 'Udupi')];
}

class _FakeAuth implements CustomerAuthService {
  Map<String, dynamic>? sent;

  @override
  Future<WorkerApplication> requestWorkerWork(Map<String, dynamic> body) async {
    sent = body;
    return WorkerApplication(
      applicationNumber: 'AGR-WRK-ABC234',
      name: 'Ravi',
      phoneNumber: '+919876543210',
      email: '',
      age: 30,
      state: 'Karnataka',
      district: 'Udupi',
      booking: _verified,
      workRequest: const SlotBooking(
        workTypes: ['Harvesting'],
        verificationDate: '2027-01-02',
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _verified = SlotBooking(
  workTypes: ['Weeding'],
  verificationDate: '2026-12-01',
  status: 'APPROVED',
);

void main() {
  testWidgets('an approved worker applies only for unverified works', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = _FakeAuth();
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode(
          request.url.path == '/api/states'
              ? {
                  'states': ['Karnataka'],
                }
              : request.url.path == '/api/worker/options'
              ? {
                  'workTypes': ['Weeding', 'Harvesting'],
                }
              : {
                  'venueCount': 1,
                  'dates': [
                    {'date': '2027-01-02', 'available': true},
                  ],
                },
        ),
        200,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        home: WorkerApplyScreen(
          apiClient: WorkerApiClient(CustomerApiClient(client: client)),
          locationDirectory: _FakeLocations(),
          authService: auth,
          worker: const WorkerApplication(
            applicationNumber: 'AGR-WRK-ABC234',
            name: 'Ravi',
            phoneNumber: '+919876543210',
            email: '',
            age: 30,
            state: 'Karnataka',
            district: 'Udupi',
            pinCode: '576101',
            booking: _verified,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Weeding'), findsNothing);
    expect(find.byKey(const ValueKey('worker-name')), findsNothing);

    for (final finder in [
      find.text('Harvesting'),
      find.byKey(const ValueKey('date-2027-01-02')),
      find.text('Submit'),
    ]) {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }
    expect(auth.sent, {
      'state': 'Karnataka',
      'district': 'Udupi',
      'pinCode': '576101',
      'workTypes': ['Harvesting'],
      'verificationDate': '2027-01-02',
    });
    expect(find.text('Application submitted'), findsOneWidget);
  });

  testWidgets('a worker fills the form and submits; full dates are disabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Map<String, dynamic>? sent;
    final slotQueries = <Map<String, String>>[];
    final client = MockClient((request) async {
      if (request.url.path == '/api/states') {
        return http.Response(
          jsonEncode({
            'states': ['Karnataka'],
          }),
          200,
        );
      }
      if (request.url.path == '/api/worker/options') {
        return http.Response(
          jsonEncode({
            'workTypes': ['Weeding', 'Harvesting'],
          }),
          200,
        );
      }
      if (request.url.path == '/api/worker/slots') {
        slotQueries.add(request.url.queryParameters);
        return http.Response(
          jsonEncode({
            'venueCount': 3,
            'dates': [
              {'date': '2027-01-01', 'available': false},
              {'date': '2027-01-02', 'available': true},
            ],
          }),
          200,
        );
      }
      sent = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'application': {
            ...sent!,
            'phoneNumber': '+91${sent!['phoneNumber']}',
            'applicationNumber': 'AGR-WRK-ABC234',
            'status': 'INITIATED',
            'venue': 'Udupi centre',
            'sessions': [
              {'workType': 'Weeding', 'start': '9:00 AM', 'end': '9:20 AM'},
            ],
          },
        }),
        201,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        home: WorkerApplyScreen(
          apiClient: WorkerApiClient(CustomerApiClient(client: client)),
          locationDirectory: _FakeLocations(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> enter(String field, String value) =>
        tester.enterText(find.byKey(ValueKey('worker-$field')), value);
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await enter('name', 'Ravi');
    await enter('phone', '9876543210');
    await enter('age', '17');
    await enter('pin', '576101');
    await tap(find.text('Submit'));
    expect(find.text('Age must be between 18 and 65.'), findsOneWidget);
    expect(sent, isNull);

    await enter('age', '30');
    await tap(find.text('State'));
    await tap(find.text('Karnataka'));
    await tap(find.text('District'));
    await tap(find.text('Udupi'));
    await tap(find.text('Weeding'));
    await tap(find.text('Harvesting'));
    // Open dates are checked for the number of works selected.
    expect(slotQueries.last, {
      'state': 'Karnataka',
      'district': 'Udupi',
      'works': '2',
    });
    final fullDate = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('date-2027-01-01')),
    );
    expect(fullDate.onSelected, isNull);
    await tap(find.byKey(const ValueKey('date-2027-01-02')));
    await tap(find.text('Submit'));

    expect(sent, {
      'name': 'Ravi',
      'phoneNumber': '9876543210',
      'email': '',
      'age': 30,
      'state': 'Karnataka',
      'district': 'Udupi',
      'pinCode': '576101',
      'workTypes': ['Weeding', 'Harvesting'],
      'verificationDate': '2027-01-02',
    });
    expect(find.text('Application submitted'), findsOneWidget);
    expect(find.text('Weeding: 9:00 AM - 9:20 AM'), findsOneWidget);
  });
}
