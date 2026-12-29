import 'package:dio/dio.dart';

abstract interface class ReverseGeocoder {
  Future<String?> resolveName({
    required double latitude,
    required double longitude,
    required String languageCode,
  });
}

class NominatimReverseGeocoder implements ReverseGeocoder {
  NominatimReverseGeocoder(this._dio, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _clock;
  DateTime? _lastRequestStartedAt;
  Future<void> _requestQueue = Future<void>.value();

  @override
  Future<String?> resolveName({
    required double latitude,
    required double longitude,
    required String languageCode,
  }) {
    return _enqueueRequest(() async {
      final response = await _dio.get<dynamic>(
        'reverse',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'format': 'jsonv2',
          'addressdetails': 1,
          'accept-language': languageCode,
        },
      );
      final name = NominatimLocationNameParser.parse(
        response.data,
        languageCode: languageCode,
      );
      if (name == null) {
        throw const FormatException(
          'Reverse geocoding response has no usable location name.',
        );
      }
      return name;
    });
  }

  Future<T> _enqueueRequest<T>(Future<T> Function() request) {
    final queued = _requestQueue.then<T>((_) async {
      final lastRequest = _lastRequestStartedAt;
      if (lastRequest != null) {
        final remaining =
            const Duration(seconds: 1) - _clock().difference(lastRequest);
        if (remaining > Duration.zero) {
          await Future<void>.delayed(remaining);
        }
      }
      _lastRequestStartedAt = _clock();
      return request();
    });
    _requestQueue = queued.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return queued;
  }
}

class NominatimLocationNameParser {
  static const _primaryNameKeys = [
    'suburb',
    'neighbourhood',
    'city_district',
    'city',
    'town',
    'municipality',
    'village',
    'county',
    'state',
    'country',
  ];

  static String? parse(Object? response, {required String languageCode}) {
    if (response is! Map) return null;
    final address = response['address'];
    final addressMap = address is Map ? address : const <Object?, Object?>{};

    String? primary;
    String? primaryKey;
    for (final key in _primaryNameKeys) {
      final candidate = _readName(addressMap[key]);
      if (candidate != null) {
        primary = candidate;
        primaryKey = key;
        break;
      }
    }
    primary ??= _readName(response['name']);
    if (primary == null) return null;

    final secondaryKeys = switch (primaryKey) {
      'suburb' || 'neighbourhood' || 'city_district' => const [
        'city',
        'town',
        'municipality',
        'village',
        'county',
        'state',
        'country',
      ],
      'county' => const ['state', 'country'],
      'state' => const ['country'],
      _ => const ['country', 'state'],
    };
    String? secondary;
    for (final key in secondaryKeys) {
      final candidate = _readName(addressMap[key]);
      if (candidate != null &&
          candidate.toLowerCase() != primary.toLowerCase()) {
        secondary = candidate;
        break;
      }
    }

    final separator = languageCode.toLowerCase().startsWith('ar') ? '، ' : ', ';
    return [primary, ?secondary].join(separator);
  }

  static String? _readName(Object? value) {
    if (value is! String) return null;
    final name = value.trim();
    return name.isEmpty ? null : name;
  }
}
