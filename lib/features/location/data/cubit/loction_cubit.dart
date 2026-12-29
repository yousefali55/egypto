import 'package:bloc/bloc.dart';
import 'package:egypto/features/location/data/models/location_place.dart';
import 'package:egypto/features/location/data/repository/location_repository.dart';

part 'loction_state.dart';

class LocationCubit extends Cubit<LocationState> {
  LocationCubit(this._repository) : super(const LocationState());

  final LocationRepository _repository;
  Future<void>? _activeLoad;

  Future<void> loadLocation({
    required String languageCode,
    bool forceRefresh = false,
  }) {
    if (isClosed) return Future<void>.value();

    final activeLoad = _activeLoad;
    if (activeLoad != null) return activeLoad;
    if (!forceRefresh &&
        state.status == LocationStatus.loaded &&
        state.failure == null) {
      return Future<void>.value();
    }

    final load = _loadLocation(
      languageCode: languageCode,
      forceRefresh: forceRefresh,
    );
    _activeLoad = load;
    return load.whenComplete(() {
      if (identical(_activeLoad, load)) _activeLoad = null;
    });
  }

  Future<void> _loadLocation({
    required String languageCode,
    required bool forceRefresh,
  }) async {
    emit(state.copyWith(status: LocationStatus.loading, clearFailure: true));
    try {
      final result = await _repository.resolve(
        languageCode: languageCode,
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;
      emit(
        LocationState(
          status: result.place == null
              ? LocationStatus.failed
              : LocationStatus.loaded,
          place: result.place,
          failure: result.failure,
        ),
      );
    } on Object {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: LocationStatus.failed,
            failure: LocationFailure.unavailable,
          ),
        );
      }
    }
  }

  Future<bool> openAppSettings() => _repository.openAppSettings();

  Future<bool> openLocationSettings() => _repository.openLocationSettings();
}
