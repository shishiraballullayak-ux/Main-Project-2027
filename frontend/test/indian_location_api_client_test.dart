import 'dart:convert';

import 'package:agri_hire/core/services/indian_location_api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const baseUrl = 'https://locations.example/v1';

  test('loads all states from the LGD API response envelope', () async {
    var requests = 0;
    final client = MockClient((request) async {
      requests++;
      expect(request.url.toString(), '$baseUrl/states');
      return http.Response(
        jsonEncode({
          'success': true,
          'data': [
            {'code': '32', 'name': 'Kerala'},
          ],
        }),
        200,
      );
    });
    final api = IndianLocationApiClient(client: client, baseUrl: baseUrl);

    final states = await api.fetchStates();
    await api.fetchStates();

    expect(states.single.code, '32');
    expect(states.single.name, 'Kerala');
    expect(requests, 1);
    client.close();
  });

  test(
    'loads districts and combines district subdistrict and block names',
    () async {
      final requestedUris = <Uri>[];
      final client = MockClient((request) async {
        requestedUris.add(request.url);
        if (request.url.path.endsWith('/districts')) {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {'code': '555', 'name': 'Ernakulam'},
              ],
            }),
            200,
          );
        }
        final isBlock = request.url.path.endsWith('/blocks');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': isBlock
                ? [
                    {'code': '2', 'name': 'Kochi'},
                    {'code': '3', 'name': 'Aluva'},
                  ]
                : [
                    {'code': '1', 'name': 'Aluva'},
                    {'code': '4', 'name': 'Kanayannur'},
                  ],
          }),
          200,
        );
      });
      final api = IndianLocationApiClient(client: client, baseUrl: baseUrl);

      final districts = await api.fetchDistricts('32');
      final localities = await api.fetchLocalities('555');

      expect(districts.single.name, 'Ernakulam');
      expect(requestedUris.first.queryParameters['state'], '32');
      expect(
        requestedUris
            .where(
              (uri) =>
                  uri.path.endsWith('/subdistricts') ||
                  uri.path.endsWith('/blocks'),
            )
            .every((uri) => uri.queryParameters['district'] == '555'),
        isTrue,
      );
      expect(localities.map((option) => option.name), [
        'Aluva',
        'Kanayannur',
        'Kochi',
      ]);
      client.close();
    },
  );

  test('returns an empty option list when the API has no localities', () async {
    final client = MockClient(
      (_) async =>
          http.Response(jsonEncode({'success': true, 'data': []}), 200),
    );
    final api = IndianLocationApiClient(client: client, baseUrl: baseUrl);

    expect(await api.fetchLocalities('555'), isEmpty);
    client.close();
  });

  test('reports failed requests and malformed location data', () async {
    final failedApi = IndianLocationApiClient(
      client: MockClient((_) async => http.Response('unavailable', 503)),
      baseUrl: baseUrl,
    );
    final malformedApi = IndianLocationApiClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {'code': '32'},
            ],
          }),
          200,
        ),
      ),
      baseUrl: baseUrl,
    );

    await expectLater(
      failedApi.fetchStates(),
      throwsA(isA<IndianLocationApiException>()),
    );
    await expectLater(
      malformedApi.fetchStates(),
      throwsA(isA<IndianLocationApiException>()),
    );
  });
}
