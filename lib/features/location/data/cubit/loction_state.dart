part of 'loction_cubit.dart';

enum LocationStatus { initial, loading, loaded, failed }

class LocationState {
  const LocationState({
    this.status = LocationStatus.initial,
    this.place,
    this.failure,
  });

  final LocationStatus status;
  final LocationPlace? place;
  final LocationFailure? failure;

  LocationState copyWith({
    LocationStatus? status,
    LocationPlace? place,
    LocationFailure? failure,
    bool clearPlace = false,
    bool clearFailure = false,
  }) {
    return LocationState(
      status: status ?? this.status,
      place: clearPlace ? null : place ?? this.place,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }
}
