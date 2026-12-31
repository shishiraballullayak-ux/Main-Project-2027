import '../models/worker_application.dart';
import 'customer_api_client.dart';

class WorkerApiClient {
  WorkerApiClient([CustomerApiClient? api]) : _api = api ?? CustomerApiClient();

  final CustomerApiClient _api;

  Future<WorkerApplyOptions> fetchApplyOptions() async {
    return WorkerApplyOptions.fromJson(
      await _api.request(method: 'GET', path: '/api/worker/options'),
    );
  }

  Future<WorkerApplication> apply({
    required String name,
    required String phoneNumber,
    required String email,
    required int age,
    required String state,
    required String district,
    required List<String> workTypes,
    required String verificationDate,
  }) async {
    final response = await _api.request(
      method: 'POST',
      path: '/api/worker/applications',
      body: {
        'name': name,
        'phoneNumber': phoneNumber,
        'email': email,
        'age': age,
        'state': state,
        'district': district,
        'workTypes': workTypes,
        'verificationDate': verificationDate,
      },
    );
    return _application(response['application']);
  }

  /// Signs in an approved worker using a Firebase phone ID token.
  Future<WorkerApplication> createSession(String idToken) async {
    final response = await _api.request(
      method: 'POST',
      path: '/api/worker/session',
      idToken: idToken,
    );
    return _application(response['worker']);
  }

  WorkerApplication _application(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Invalid worker data');
    }
    return WorkerApplication.fromJson(json);
  }
}
