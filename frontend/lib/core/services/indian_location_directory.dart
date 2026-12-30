import 'dart:convert';

import 'package:flutter/services.dart';

class IndianLocationOption {
  const IndianLocationOption({
    required this.code,
    required this.name,
    this.subtitle,
  });

  final String code;
  final String name;
  final String? subtitle;
}

class IndianLocationException implements Exception {
  const IndianLocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// States, districts, cities and villages bundled from the Local Government
/// Directory. Regenerate with `tool/generate_location_data.py`.
class IndianLocationDirectory {
  IndianLocationDirectory({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  static const _basePath = 'assets/locations';

  final AssetBundle _bundle;

  Future<List<IndianLocationOption>> fetchStates() async {
    return _options((await _index())['states']);
  }

  Future<List<IndianLocationOption>> fetchDistricts(String stateCode) async {
    final states = (await _index())['states'] as List<dynamic>;
    final state = states.cast<Map<String, dynamic>>().firstWhere(
      (state) => state['code'] == stateCode,
    );
    return _options(state['districts']);
  }

  /// Cities and towns come first, followed by villages and panchayats.
  Future<List<IndianLocationOption>> fetchLocalities({
    required String stateCode,
    required String districtCode,
  }) async {
    final state = await _load(stateCode);
    final district = state[districtCode] as Map<String, dynamic>;
    return [
      for (final name in (district['cities'] as List).cast<String>())
        IndianLocationOption(code: name, name: name, subtitle: 'City / Town'),
      for (final name in (district['villages'] as List).cast<String>())
        IndianLocationOption(
          code: name,
          name: name,
          subtitle: 'Village / Panchayat',
        ),
    ];
  }

  Future<Map<String, dynamic>> _index() => _load('index');

  Future<Map<String, dynamic>> _load(String name) async {
    try {
      final content = await _bundle.loadString('$_basePath/$name.json');
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (_) {
      throw const IndianLocationException(
        'Location data could not be loaded. Please retry.',
      );
    }
  }

  List<IndianLocationOption> _options(Object? items) {
    return [
      for (final item in (items as List).cast<Map<String, dynamic>>())
        IndianLocationOption(
          code: item['code'] as String,
          name: item['name'] as String,
        ),
    ];
  }
}
