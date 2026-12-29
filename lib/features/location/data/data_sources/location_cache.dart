import 'dart:convert';

import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class LocationCache {
  Future<LocationPlace?> read();

  Future<void> write(LocationPlace place);
}

class SharedPreferencesLocationCache implements LocationCache {
  static const _cacheKey = 'home_location_cache_v1';

  @override
  Future<LocationPlace?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_cacheKey);
    if (value == null) return null;

    try {
      final decoded = jsonDecode(value);
      if (decoded is! Map) return null;
      final name = decoded['name'];
      final resolvedAt = decoded['resolvedAt'];
      final languageCode = decoded['languageCode'];
      if (name is! String ||
          name.trim().isEmpty ||
          resolvedAt is! int ||
          languageCode is! String) {
        return null;
      }
      return LocationPlace(
        name: name,
        resolvedAt: DateTime.fromMillisecondsSinceEpoch(
          resolvedAt,
          isUtc: true,
        ),
        languageCode: languageCode,
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(LocationPlace place) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _cacheKey,
      jsonEncode({
        'name': place.name,
        'resolvedAt': place.resolvedAt.toUtc().millisecondsSinceEpoch,
        'languageCode': place.languageCode,
      }),
    );
    if (!saved) throw Exception('Location cache could not be saved.');
  }
}
