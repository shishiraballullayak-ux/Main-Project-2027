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

  Future<Set<String>> fetchEnabledStates() => _api.fetchEnabledStates();

  Future<SlotDates> fetchSlots({
    required String state,
    required String district,
    required int workCount,
  }) async {
    final query = Uri(
      queryParameters: {
        'state': state,
        'district': district,
        'works': '$workCount',
      },
    ).query;
    return SlotDates.fromJson(
      await _api.request(method: 'GET', path: '/api/worker/slots?$query'),
    );
  }

  Future<WorkerApplication> apply({
    required String name,
    required String phoneNumber,
    required String email,
    required int age,
    required String state,
    required String district,
    required String pinCode,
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
        'pinCode': pinCode,
        'workTypes': workTypes,
        'verificationDate': verificationDate,
      },
    );
    return _application(response['application']);
  }

  /// An approved worker books verification for more works.
  Future<WorkerApplication> requestWork(
    String token,
    Map<String, dynamic> body,
  ) async {
    final response = await _api.request(
      method: 'POST',
      path: '/api/worker/work-requests',
      idToken: token,
      body: body,
    );
    return _application(response['worker']);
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

  Future<WorkerApplication> update(
    String token,
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await _api.request(
      method: 'PUT',
      path: '/api/worker/$path',
      idToken: token,
      body: body,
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
