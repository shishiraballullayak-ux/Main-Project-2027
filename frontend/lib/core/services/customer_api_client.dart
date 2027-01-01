import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/customer_account.dart';

class CustomerApiException implements Exception {
  const CustomerApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.isNetworkError = false,
  });

  final String code;
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  @override
  String toString() => message;
}

class CustomerApiClient {
  CustomerApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = _normalizeBaseUrl(baseUrl ?? _defaultBaseUrl);

  static const _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static String get _defaultBaseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    if (kIsWeb) return 'http://127.0.0.1:3000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://127.0.0.1:3000';
  }

  final http.Client _client;
  final String _baseUrl;

  Future<CustomerSession> createOrGetSession(String idToken) async {
    final response = await request(
      method: 'POST',
      path: '/api/customer/session',
      idToken: idToken,
    );
    return CustomerSession.fromJson(response);
  }

  Future<CustomerSession> updateProfile({
    required String idToken,
    required String name,
    required String email,
    required String address,
    required String state,
    required String district,
    required String location,
    required String pinCode,
    String? profileImage,
  }) async {
    final body = <String, dynamic>{
      'name': name,
      'email': email,
      'address': address,
      'state': state,
      'district': district,
      'location': location,
      'pinCode': pinCode,
    };
    if (profileImage != null) body['profileImage'] = profileImage;

    final response = await request(
      method: 'PUT',
      path: '/api/customer/profile',
      idToken: idToken,
      body: body,
    );
    return CustomerSession.fromJson(response);
  }

  Future<CustomerSession> updateLanguage({
    required String idToken,
    required String language,
  }) async {
    final response = await request(
      method: 'PUT',
      path: '/api/customer/language',
      idToken: idToken,
      body: {'language': language},
    );
    return CustomerSession.fromJson(response);
  }

  /// The states where AgriHire operates; the rest are hidden.
  Future<Set<String>> fetchEnabledStates() async {
    final response = await request(method: 'GET', path: '/api/states');
    final states = response['states'];
    if (states is! List) {
      throw const FormatException('Invalid state list');
    }
    return states.cast<String>().toSet();
  }

  /// Sends a JSON request; [idToken] is omitted for public endpoints.
  Future<Map<String, dynamic>> request({
    required String method,
    required String path,
    String? idToken,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      if (idToken != null) 'authorization': 'Bearer $idToken',
      'accept': 'application/json',
      if (body != null) 'content-type': 'application/json',
    };

    late final http.Response response;
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const CustomerApiException(
        code: 'request_timeout',
        message: 'The server is taking too long to respond. Please retry.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const CustomerApiException(
        code: 'network_unavailable',
        message:
            'We could not reach AgriHire. Check your connection and retry.',
        isNetworkError: true,
      );
    }

    final decoded = _decodeJson(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CustomerApiException(
        code: _stringValue(decoded['error'], 'request_failed'),
        message: _stringValue(
          decoded['message'],
          'AgriHire could not complete the request.',
        ),
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  Map<String, dynamic> _decodeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      throw const CustomerApiException(
        code: 'invalid_server_response',
        message: 'AgriHire returned an invalid response. Please retry.',
      );
    }
    throw const CustomerApiException(
      code: 'invalid_server_response',
      message: 'AgriHire returned an invalid response. Please retry.',
    );
  }

  static String _stringValue(Object? value, String fallback) {
    return value is String && value.isNotEmpty ? value : fallback;
  }

  static String _normalizeBaseUrl(String value) {
    final trimmed = value.trim();
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }
}
