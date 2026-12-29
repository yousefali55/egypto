class LocationCoordinates {
  const LocationCoordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class LocationCoordinatesResolution {
  const LocationCoordinatesResolution({this.coordinates, this.failure});

  final LocationCoordinates? coordinates;
  final LocationFailure? failure;
}

class LocationPlace {
  const LocationPlace({
    required this.name,
    required this.resolvedAt,
    required this.languageCode,
  });

  final String name;
  final DateTime resolvedAt;
  final String languageCode;
}

enum DeviceLocationPermission {
  denied,
  deniedForever,
  whileInUse,
  always,
  unableToDetermine,
}

enum LocationFailure {
  permissionDenied,
  permissionDeniedForever,
  servicesDisabled,
  unavailable,
  reverseGeocodingFailed,
  cacheUnavailable,
}

class LocationResolution {
  const LocationResolution({this.place, this.failure});

  final LocationPlace? place;
  final LocationFailure? failure;
}
