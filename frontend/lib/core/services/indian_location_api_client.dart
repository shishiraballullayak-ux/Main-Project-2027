import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class IndianLocationOption {
  const IndianLocationOption({required this.code, required this.name});

  final String code;
  final String name;
}

class IndianLocationApiException implements Exception {
  const IndianLocationApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class IndianLocationApiClient {
  IndianLocationApiClient({
    http.Client? client,
    String baseUrl = 'https://india-lgd-index-api.vercel.app/v1',
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl;

  final http.Client _client;
  final String _baseUrl;
  final Map<String, List<IndianLocationOption>> _cache = {};

  Future<List<IndianLocationOption>> fetchStates() {
    return _getCached(
      'states',
      () => _fetchOptions(Uri.parse('$_baseUrl/states')),
    );
  }

  Future<List<IndianLocationOption>> fetchDistricts(String stateCode) {
    return _getCached(
      'districts:$stateCode',
      () => _fetchOptions(
        Uri.parse('$_baseUrl/districts')
            .replace(queryParameters: {'state': stateCode}),
      ),
    );
  }

  Future<List<IndianLocationOption>> fetchLocalities(
    String districtCode,
  ) async {
    return _getCached('localities:$districtCode', () async {
      final subdistricts = _fetchOptions(
        Uri.parse('$_baseUrl/subdistricts')
            .replace(queryParameters: {'district': districtCode}),
      );
      final blocks = _fetchOptions(
        Uri.parse('$_baseUrl/blocks')
            .replace(queryParameters: {'district': districtCode}),
      );
      final results = await Future.wait([subdistricts, blocks]);
      final options = <String, IndianLocationOption>{};
      for (final option in results.expand((result) => result)) {
        options.putIfAbsent(option.name.toLowerCase(), () => option);
      }
      return options.values.toList()
        ..sort((first, second) => first.name.compareTo(second.name));
    });
  }

  Future<List<IndianLocationOption>> _getCached(
    String key,
    Future<List<IndianLocationOption>> Function() load,
  ) async {
    final cached = _cache[key];
    if (cached != null) return cached;
    final options = await load();
    _cache[key] = options;
    return options;
  }

  Future<List<IndianLocationOption>> _fetchOptions(Uri uri) async {
    late final http.Response response;
    try {
      final request = http.Request('GET', uri);
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      response = await http.Response.fromStream(streamed)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const IndianLocationApiException(
        'Location data is taking too long to load. Please retry.',
      );
    } on http.ClientException {
      throw const IndianLocationApiException(
        'Location data is unavailable. Check your connection and retry.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const IndianLocationApiException(
        'Location data could not be loaded. Please retry.',
      );
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> ||
          decoded['success'] != true ||
          decoded['data'] is! List) {
        throw const FormatException();
      }
      final options = <IndianLocationOption>[];
      for (final item in decoded['data'] as List<dynamic>) {
        if (item is! Map<String, dynamic> ||
            item['code'] is! String ||
            item['name'] is! String ||
            (item['code'] as String).isEmpty ||
            (item['name'] as String).trim().isEmpty) {
          throw const FormatException();
        }
        options.add(
          IndianLocationOption(
            code: item['code'] as String,
            name: (item['name'] as String).trim(),
          ),
        );
      }
      return options;
    } on FormatException {
      throw const IndianLocationApiException(
        'Location data was returned in an invalid format. Please retry later.',
      );
    }
  }
}
