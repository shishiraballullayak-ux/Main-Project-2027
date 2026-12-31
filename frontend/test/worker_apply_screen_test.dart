import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agri_hire/core/l10n/app_language.dart';
import 'package:agri_hire/core/services/customer_api_client.dart';
import 'package:agri_hire/core/services/indian_location_directory.dart';
import 'package:agri_hire/core/services/worker_api_client.dart';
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

void main() {
  testWidgets('a worker fills the form and submits; full dates are disabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Map<String, dynamic>? sent;
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(
          jsonEncode({
            'workTypes': ['Weeding', 'Harvesting'],
            'dates': [
              {'date': '2027-01-01', 'remaining': 0},
              {'date': '2027-01-02', 'remaining': 5},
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
            'slotNumber': 16,
            'status': 'INITIATED',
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

    final fullDate = tester.widget<ChoiceChip>(
      find.byKey(const ValueKey('date-2027-01-01')),
    );
    expect(fullDate.onSelected, isNull);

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
    await tap(find.byKey(const ValueKey('date-2027-01-02')));
    await tap(find.text('Submit'));

    expect(sent, {
      'name': 'Ravi',
      'phoneNumber': '9876543210',
      'email': '',
      'age': 30,
      'state': 'Karnataka',
      'district': 'Udupi',
      'workTypes': ['Weeding', 'Harvesting'],
      'verificationDate': '2027-01-02',
    });
    expect(find.text('Application submitted'), findsOneWidget);
  });
}
