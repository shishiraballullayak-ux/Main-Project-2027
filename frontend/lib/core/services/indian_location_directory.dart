import 'dart:convert';

import 'package:flutter/services.dart';

enum LocalityType { city, village, hamlet }

class IndianLocationOption {
  const IndianLocationOption({
    required this.code,
    required this.name,
    this.type,
  });

  final String code;
  final String name;

  /// Null for states and districts.
  final LocalityType? type;
}

class IndianLocationException implements Exception {
  const IndianLocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// States, districts, cities and villages bundled from the Local Government
/// Directory, with hamlets and localities from Jal Jeevan Mission and GeoNames.
/// Regenerate with `tool/generate_location_data.py`.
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

  /// Cities and towns come first, then villages and panchayats, then hamlets
  /// and localities.
  Future<List<IndianLocationOption>> fetchLocalities({
    required String stateCode,
    required String districtCode,
  }) async {
    final state = await _load(stateCode);
    final district = state[districtCode] as Map<String, dynamic>;
    return [
      for (final (key, type) in const [
        ('cities', LocalityType.city),
        ('villages', LocalityType.village),
        ('hamlets', LocalityType.hamlet),
      ])
        for (final name in (district[key] as List).cast<String>())
          IndianLocationOption(code: name, name: name, type: type),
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
