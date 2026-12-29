import 'package:egypto/features/location/data/data_sources/device_location_source.dart';
import 'package:egypto/features/location/data/data_sources/location_cache.dart';
import 'package:egypto/features/location/data/data_sources/nominatim_reverse_geocoder.dart';
import 'package:egypto/features/location/data/models/location_place.dart';

abstract interface class LocationRepository {
  Future<LocationCoordinatesResolution> getCurrentCoordinates();

  Future<LocationResolution> resolve({
    required String languageCode,
    bool forceRefresh = false,
  });

  Future<bool> openAppSettings();

  Future<bool> openLocationSettings();
}

class DeviceLocationRepository implements LocationRepository {
  DeviceLocationRepository({
    required this.deviceLocationSource,
    required this.reverseGeocoder,
    required this.cache,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const cacheLifetime = Duration(hours: 24);

  final DeviceLocationSource deviceLocationSource;
  final ReverseGeocoder reverseGeocoder;
  final LocationCache cache;
  final DateTime Function() _clock;

  @override
  Future<LocationResolution> resolve({
    required String languageCode,
    bool forceRefresh = false,
  }) async {
    final cached = await cache.read();
    if (!forceRefresh &&
        cached != null &&
        cached.languageCode == languageCode &&
        _isFresh(cached)) {
      return LocationResolution(place: cached);
    }

    final fallback = cached;
    try {
      final result = await getCurrentCoordinates();
      final coordinates = result.coordinates;
      if (coordinates == null) {
        return LocationResolution(place: fallback, failure: result.failure);
      }

      String? name;
      try {
        name = await reverseGeocoder.resolveName(
          latitude: coordinates.latitude,
          longitude: coordinates.longitude,
          languageCode: languageCode,
        );
      } on Exception {
        return LocationResolution(
          place: fallback,
          failure: LocationFailure.reverseGeocodingFailed,
        );
      }
      if (name == null || name.trim().isEmpty) {
        return LocationResolution(
          place: fallback,
          failure: LocationFailure.reverseGeocodingFailed,
        );
      }

      final place = LocationPlace(
        name: name.trim(),
        resolvedAt: _clock().toUtc(),
        languageCode: languageCode,
      );
      try {
        await cache.write(place);
      } on Exception {
        return LocationResolution(
          place: place,
          failure: LocationFailure.cacheUnavailable,
        );
      }
      return LocationResolution(place: place);
    } on Exception {
      return LocationResolution(
        place: fallback,
        failure: LocationFailure.unavailable,
      );
    }
  }

  @override
  Future<LocationCoordinatesResolution> getCurrentCoordinates() async {
    try {
      if (!await deviceLocationSource.isLocationServiceEnabled()) {
        return const LocationCoordinatesResolution(
          failure: LocationFailure.servicesDisabled,
        );
      }

      var permission = await deviceLocationSource.checkPermission();
      if (permission == DeviceLocationPermission.denied ||
          permission == DeviceLocationPermission.unableToDetermine) {
        permission = await deviceLocationSource.requestPermission();
      }
      if (permission == DeviceLocationPermission.denied ||
          permission == DeviceLocationPermission.unableToDetermine) {
        return const LocationCoordinatesResolution(
          failure: LocationFailure.permissionDenied,
        );
      }
      if (permission == DeviceLocationPermission.deniedForever) {
        return const LocationCoordinatesResolution(
          failure: LocationFailure.permissionDeniedForever,
        );
      }

      return LocationCoordinatesResolution(
        coordinates: await deviceLocationSource.getCurrentCoordinates(),
      );
    } on Exception {
      return const LocationCoordinatesResolution(
        failure: LocationFailure.unavailable,
      );
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await deviceLocationSource.openAppSettings();
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> openLocationSettings() async {
    try {
      return await deviceLocationSource.openLocationSettings();
    } on Exception {
      return false;
    }
  }

  bool _isFresh(LocationPlace place) {
    final age = _clock().toUtc().difference(place.resolvedAt.toUtc());
    return age >= Duration.zero && age <= cacheLifetime;
  }
}
