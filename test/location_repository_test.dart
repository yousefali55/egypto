import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/dio_factory.dart';
import 'package:egypto/features/location/data/data_sources/device_location_source.dart';
import 'package:egypto/features/location/data/data_sources/location_cache.dart';
import 'package:egypto/features/location/data/data_sources/nominatim_reverse_geocoder.dart';
import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/features/location/data/repository/location_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 28, 10);

  test('detects coordinates and caches the reverse-geocoded city', () async {
    final source = _FakeDeviceLocationSource(
      permission: DeviceLocationPermission.denied,
      permissionAfterRequest: DeviceLocationPermission.whileInUse,
    );
    final geocoder = _FakeReverseGeocoder(name: 'Port Said, Egypt');
    final cache = _MemoryLocationCache();
    final repository = _repository(source, geocoder, cache, now);

    final result = await repository.resolve(languageCode: 'ar');

    expect(result.place?.name, 'Port Said, Egypt');
    expect(result.place?.languageCode, 'ar');
    expect(geocoder.coordinates?.latitude, 30.1);
    expect(geocoder.coordinates?.longitude, 31.2);
    expect(source.permissionRequestCount, 1);
    expect(source.positionRequestCount, 1);
    expect(cache.place, result.place);
  });

  test(
    'returns current coordinates without reverse geocoding or caching',
    () async {
      final source = _FakeDeviceLocationSource();
      final geocoder = _FakeReverseGeocoder(name: 'unused');
      final cache = _MemoryLocationCache();
      final repository = _repository(source, geocoder, cache, now);

      final result = await repository.getCurrentCoordinates();

      expect(result.coordinates?.latitude, 30.1);
      expect(result.coordinates?.longitude, 31.2);
      expect(result.failure, isNull);
      expect(source.positionRequestCount, 1);
      expect(geocoder.requestCount, 0);
      expect(cache.place, isNull);
    },
  );

  test(
    'coordinate-only lookup preserves service and permission failure states',
    () async {
      final disabledServices = _FakeDeviceLocationSource(serviceEnabled: false);
      final disabledResult = await _repository(
        disabledServices,
        _FakeReverseGeocoder(name: 'unused'),
        _MemoryLocationCache(),
        now,
      ).getCurrentCoordinates();
      expect(disabledResult.failure, LocationFailure.servicesDisabled);
      expect(disabledServices.permissionCheckCount, 0);

      final denied = _FakeDeviceLocationSource(
        permission: DeviceLocationPermission.denied,
        permissionAfterRequest: DeviceLocationPermission.denied,
      );
      final deniedResult = await _repository(
        denied,
        _FakeReverseGeocoder(name: 'unused'),
        _MemoryLocationCache(),
        now,
      ).getCurrentCoordinates();
      expect(deniedResult.failure, LocationFailure.permissionDenied);
      expect(denied.permissionRequestCount, 1);
      expect(denied.positionRequestCount, 0);

      final permanentlyDenied = _FakeDeviceLocationSource(
        permission: DeviceLocationPermission.deniedForever,
      );
      final permanentlyDeniedResult = await _repository(
        permanentlyDenied,
        _FakeReverseGeocoder(name: 'unused'),
        _MemoryLocationCache(),
        now,
      ).getCurrentCoordinates();
      expect(
        permanentlyDeniedResult.failure,
        LocationFailure.permissionDeniedForever,
      );
      expect(permanentlyDenied.permissionRequestCount, 0);
      expect(permanentlyDenied.positionRequestCount, 0);
    },
  );

  test(
    'Nominatim request uses the documented reverse endpoint and parameters',
    () async {
      final adapter = _RecordingHttpAdapter({
        'address': {'city': 'Port Said', 'country': 'Egypt'},
      });
      final dio = DioFactory.createNominatimDio()..httpClientAdapter = adapter;
      final geocoder = NominatimReverseGeocoder(dio, clock: () => now);

      final name = await geocoder.resolveName(
        latitude: 31.2653,
        longitude: 32.3019,
        languageCode: 'ar',
      );

      expect(name, 'Port Said، Egypt');
      expect(adapter.requestOptions?.method, 'GET');
      expect(adapter.requestOptions?.uri.path, '/reverse');
      expect(adapter.requestOptions?.queryParameters, {
        'lat': 31.2653,
        'lon': 32.3019,
        'format': 'jsonv2',
        'addressdetails': 1,
        'accept-language': 'ar',
      });
      expect(
        adapter.requestOptions?.headers['User-Agent'],
        'Egypto Flutter app (+https://api.egyptoasset.com)',
      );
      expect(
        adapter.requestOptions?.headers.containsKey('Authorization'),
        isFalse,
      );
    },
  );

  test('uses the documented locality fallback priority', () {
    expect(
      NominatimLocationNameParser.parse({
        'address': {
          'suburb': 'Maadi',
          'neighbourhood': 'A lower-priority neighbourhood',
          'city_district': 'A lower-priority district',
          'city': 'Cairo',
          'state': 'Cairo Governorate',
          'country': 'Egypt',
        },
      }, languageCode: 'en'),
      'Maadi, Cairo',
    );
    expect(
      NominatimLocationNameParser.parse({
        'address': {
          'city_district': 'Nasr City',
          'city': 'Cairo',
          'country': 'Egypt',
        },
      }, languageCode: 'ar'),
      'Nasr City، Cairo',
    );
    expect(
      NominatimLocationNameParser.parse({
        'address': {'county': 'County', 'state': 'Governorate'},
      }, languageCode: 'en'),
      'County, Governorate',
    );
    expect(
      NominatimLocationNameParser.parse({
        'address': {'country': 'Egypt'},
      }, languageCode: 'en'),
      'Egypt',
    );
  });

  test(
    'permission denial is reported without requesting coordinates',
    () async {
      final source = _FakeDeviceLocationSource(
        permission: DeviceLocationPermission.denied,
        permissionAfterRequest: DeviceLocationPermission.denied,
      );
      final repository = _repository(
        source,
        _FakeReverseGeocoder(name: 'unused'),
        _MemoryLocationCache(),
        now,
      );

      final result = await repository.resolve(languageCode: 'en');

      expect(result.failure, LocationFailure.permissionDenied);
      expect(source.permissionRequestCount, 1);
      expect(source.positionRequestCount, 0);
    },
  );

  test('permanently denied permission is not prompted again', () async {
    final source = _FakeDeviceLocationSource(
      permission: DeviceLocationPermission.deniedForever,
    );
    final repository = _repository(
      source,
      _FakeReverseGeocoder(name: 'unused'),
      _MemoryLocationCache(),
      now,
    );

    final result = await repository.resolve(languageCode: 'en');

    expect(result.failure, LocationFailure.permissionDeniedForever);
    expect(source.permissionRequestCount, 0);
    expect(source.positionRequestCount, 0);
  });

  test(
    'unavailable permission state does not proceed to a GPS request',
    () async {
      final source = _FakeDeviceLocationSource(
        permission: DeviceLocationPermission.unableToDetermine,
        permissionAfterRequest: DeviceLocationPermission.unableToDetermine,
      );
      final repository = _repository(
        source,
        _FakeReverseGeocoder(name: 'unused'),
        _MemoryLocationCache(),
        now,
      );

      final result = await repository.resolve(languageCode: 'en');

      expect(result.failure, LocationFailure.permissionDenied);
      expect(source.permissionRequestCount, 1);
      expect(source.positionRequestCount, 0);
    },
  );

  test(
    'disabled location services are handled before checking permission',
    () async {
      final source = _FakeDeviceLocationSource(serviceEnabled: false);
      final repository = _repository(
        source,
        _FakeReverseGeocoder(name: 'unused'),
        _MemoryLocationCache(),
        now,
      );

      final result = await repository.resolve(languageCode: 'en');

      expect(result.failure, LocationFailure.servicesDisabled);
      expect(source.permissionCheckCount, 0);
      expect(source.positionRequestCount, 0);
    },
  );

  test(
    'reverse geocoding failures do not discard a previously cached name',
    () async {
      final cached = LocationPlace(
        name: 'Cairo, Egypt',
        resolvedAt: now.subtract(const Duration(days: 2)),
        languageCode: 'en',
      );
      final cache = _MemoryLocationCache()..place = cached;
      final repository = _repository(
        _FakeDeviceLocationSource(),
        _FakeReverseGeocoder(
          name: 'unused',
          error: Exception('network failure'),
        ),
        cache,
        now,
      );

      final result = await repository.resolve(
        languageCode: 'en',
        forceRefresh: true,
      );

      expect(result.failure, LocationFailure.reverseGeocodingFailed);
      expect(result.place, cached);
    },
  );

  test(
    'reuses a fresh cached name without GPS or a Nominatim request',
    () async {
      final cached = LocationPlace(
        name: 'Port Said, Egypt',
        resolvedAt: now.subtract(const Duration(hours: 1)),
        languageCode: 'en',
      );
      final source = _FakeDeviceLocationSource();
      final geocoder = _FakeReverseGeocoder(name: 'unused');
      final repository = _repository(
        source,
        geocoder,
        _MemoryLocationCache()..place = cached,
        now,
      );

      final result = await repository.resolve(languageCode: 'en');

      expect(result.place, cached);
      expect(source.serviceCheckCount, 0);
      expect(source.positionRequestCount, 0);
      expect(geocoder.requestCount, 0);
    },
  );
}

DeviceLocationRepository _repository(
  DeviceLocationSource source,
  ReverseGeocoder geocoder,
  LocationCache cache,
  DateTime now,
) => DeviceLocationRepository(
  deviceLocationSource: source,
  reverseGeocoder: geocoder,
  cache: cache,
  clock: () => now,
);

class _FakeDeviceLocationSource implements DeviceLocationSource {
  _FakeDeviceLocationSource({
    this.serviceEnabled = true,
    this.permission = DeviceLocationPermission.whileInUse,
    this.permissionAfterRequest = DeviceLocationPermission.whileInUse,
  });

  final bool serviceEnabled;
  final DeviceLocationPermission permission;
  final DeviceLocationPermission permissionAfterRequest;
  int serviceCheckCount = 0;
  int permissionCheckCount = 0;
  int permissionRequestCount = 0;
  int positionRequestCount = 0;

  @override
  Future<bool> isLocationServiceEnabled() async {
    serviceCheckCount++;
    return serviceEnabled;
  }

  @override
  Future<DeviceLocationPermission> checkPermission() async {
    permissionCheckCount++;
    return permission;
  }

  @override
  Future<DeviceLocationPermission> requestPermission() async {
    permissionRequestCount++;
    return permissionAfterRequest;
  }

  @override
  Future<LocationCoordinates> getCurrentCoordinates() async {
    positionRequestCount++;
    return const LocationCoordinates(latitude: 30.1, longitude: 31.2);
  }

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class _FakeReverseGeocoder implements ReverseGeocoder {
  _FakeReverseGeocoder({required this.name, this.error});

  final String name;
  final Object? error;
  int requestCount = 0;
  LocationCoordinates? coordinates;

  @override
  Future<String?> resolveName({
    required double latitude,
    required double longitude,
    required String languageCode,
  }) async {
    requestCount++;
    coordinates = LocationCoordinates(latitude: latitude, longitude: longitude);
    final failure = error;
    if (failure != null) throw failure;
    return name;
  }
}

class _MemoryLocationCache implements LocationCache {
  LocationPlace? place;

  @override
  Future<LocationPlace?> read() async => place;

  @override
  Future<void> write(LocationPlace value) async {
    place = value;
  }
}

class _RecordingHttpAdapter implements HttpClientAdapter {
  _RecordingHttpAdapter(this.response);

  final Map<String, Object?> response;
  RequestOptions? requestOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestOptions = options;
    return ResponseBody.fromString(
      jsonEncode(response),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
