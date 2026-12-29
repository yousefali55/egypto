import 'package:bloc/bloc.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/data/repository/host_properties_repo.dart';

enum HostPropertyOperation {
  update,
  deleteImage,
  setCoverImage,
  reorderImages,
  uploadImages,
}

class HostPropertyManagementState {
  const HostPropertyManagementState({
    this.property,
    this.amenities = const [],
    this.selectedAmenityIds = const {},
    this.amenitySelectionAvailable = false,
    this.isLoading = false,
    this.isSaving = false,
    this.isLoadingAvailability = false,
    this.isUploadingImages = false,
    this.imageUploadProgress = 0,
    this.loadError,
    this.amenitiesError,
    this.operationError,
    this.availabilityError,
    this.availability,
    this.availabilityMonth,
    this.availabilityYear,
    this.lastOperation,
  });

  final Map<String, dynamic>? property;
  final List<Amenity> amenities;
  final Set<String> selectedAmenityIds;
  final bool amenitySelectionAvailable;
  final bool isLoading;
  final bool isSaving;
  final bool isLoadingAvailability;
  final bool isUploadingImages;
  final double imageUploadProgress;
  final Object? loadError;
  final Object? amenitiesError;
  final Object? operationError;
  final Object? availabilityError;
  final Object? availability;
  final int? availabilityMonth;
  final int? availabilityYear;
  final HostPropertyOperation? lastOperation;

  HostPropertyManagementState copyWith({
    Map<String, dynamic>? property,
    List<Amenity>? amenities,
    Set<String>? selectedAmenityIds,
    bool? amenitySelectionAvailable,
    bool? isLoading,
    bool? isSaving,
    bool? isLoadingAvailability,
    bool? isUploadingImages,
    double? imageUploadProgress,
    Object? loadError,
    bool clearLoadError = false,
    Object? amenitiesError,
    bool clearAmenitiesError = false,
    Object? operationError,
    bool clearOperationError = false,
    Object? availabilityError,
    bool clearAvailabilityError = false,
    Object? availability,
    bool clearAvailability = false,
    int? availabilityMonth,
    int? availabilityYear,
    HostPropertyOperation? lastOperation,
    bool clearLastOperation = false,
  }) => HostPropertyManagementState(
    property: property ?? this.property,
    amenities: amenities ?? this.amenities,
    selectedAmenityIds: selectedAmenityIds ?? this.selectedAmenityIds,
    amenitySelectionAvailable:
        amenitySelectionAvailable ?? this.amenitySelectionAvailable,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    isLoadingAvailability: isLoadingAvailability ?? this.isLoadingAvailability,
    isUploadingImages: isUploadingImages ?? this.isUploadingImages,
    imageUploadProgress: imageUploadProgress ?? this.imageUploadProgress,
    loadError: clearLoadError ? null : loadError ?? this.loadError,
    amenitiesError: clearAmenitiesError
        ? null
        : amenitiesError ?? this.amenitiesError,
    operationError: clearOperationError
        ? null
        : operationError ?? this.operationError,
    availabilityError: clearAvailabilityError
        ? null
        : availabilityError ?? this.availabilityError,
    availability: clearAvailability ? null : availability ?? this.availability,
    availabilityMonth: availabilityMonth ?? this.availabilityMonth,
    availabilityYear: availabilityYear ?? this.availabilityYear,
    lastOperation: clearLastOperation
        ? null
        : lastOperation ?? this.lastOperation,
  );
}

class HostPropertyManagementCubit extends Cubit<HostPropertyManagementState> {
  HostPropertyManagementCubit(this._repository, this.propertyId)
    : super(const HostPropertyManagementState());

  final HostPropertiesRepo _repository;
  final String propertyId;
  bool _isSaving = false;

  Future<void> load() async {
    if (state.isLoading) return;
    emit(
      state.copyWith(
        isLoading: true,
        clearLoadError: true,
        clearAmenitiesError: true,
      ),
    );
    await Future.wait([_loadProperty(), _loadAmenities()]);
    if (!isClosed) emit(state.copyWith(isLoading: false));
  }

  Future<void> _loadProperty() async {
    try {
      final response = await _repository.getHostProperty(propertyId);
      final property = _propertyFromResponse(response);
      if (isClosed) return;
      emit(
        state.copyWith(
          property: property,
          selectedAmenityIds: _amenityIds(property) ?? const {},
          amenitySelectionAvailable: property['amenityIds'] is List,
          clearLoadError: true,
        ),
      );
    } on Object catch (error) {
      if (!isClosed) emit(state.copyWith(loadError: error));
    }
  }

  Future<void> _loadAmenities() async {
    try {
      final amenities = await _repository.getAmenities();
      if (!isClosed) {
        emit(state.copyWith(amenities: amenities, clearAmenitiesError: true));
      }
    } on Object catch (error) {
      if (!isClosed) emit(state.copyWith(amenitiesError: error));
    }
  }

  void toggleAmenity(String id) {
    if (_isSaving || !state.amenitySelectionAvailable || id.trim().isEmpty) {
      return;
    }
    final selected = {...state.selectedAmenityIds};
    if (!selected.add(id)) selected.remove(id);
    emit(state.copyWith(selectedAmenityIds: selected));
  }

  Future<bool> updateProperty(UpdatePropertyRequest request) => _runOperation(
    HostPropertyOperation.update,
    () => _repository.updateProperty(propertyId, request),
  );

  Future<bool> deleteImage(String imageId) => _runOperation(
    HostPropertyOperation.deleteImage,
    () => _repository.deletePropertyImage(propertyId, imageId),
  );

  Future<bool> setCoverImage(String imageId) => _runOperation(
    HostPropertyOperation.setCoverImage,
    () => _repository.setPropertyCoverImage(propertyId, imageId),
  );

  Future<bool> reorderImages(ReorderPropertyImagesRequest request) =>
      _isCompleteImageOrder(request)
      ? _runOperation(
          HostPropertyOperation.reorderImages,
          () => _repository.reorderPropertyImages(propertyId, request),
        )
      : _rejectInvalidImageOrder();

  Future<bool> uploadImages(List<String> paths) async {
    if (paths.isEmpty) return false;
    if (_isSaving) return false;
    _isSaving = true;
    emit(
      state.copyWith(
        isSaving: true,
        isUploadingImages: true,
        imageUploadProgress: 0,
        clearOperationError: true,
        clearLastOperation: true,
      ),
    );
    try {
      await _repository.uploadPropertyImages(
        propertyId,
        paths,
        onSendProgress: (sent, total) {
          if (isClosed || total <= 0) return;
          emit(state.copyWith(imageUploadProgress: sent / total));
        },
      );
      emit(
        state.copyWith(
          isSaving: false,
          isUploadingImages: false,
          imageUploadProgress: 1,
          lastOperation: HostPropertyOperation.uploadImages,
        ),
      );
      await _refreshProperty();
      return true;
    } on Object catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isSaving: false,
            isUploadingImages: false,
            operationError: error,
          ),
        );
      }
      return false;
    } finally {
      _isSaving = false;
    }
  }

  Future<void> loadAvailability({required int month, required int year}) async {
    if (state.isLoadingAvailability) return;
    emit(
      state.copyWith(
        isLoadingAvailability: true,
        availabilityMonth: month,
        availabilityYear: year,
        clearAvailabilityError: true,
      ),
    );
    try {
      final availability = await _repository.getPropertyAvailability(
        propertyId: propertyId,
        month: month,
        year: year,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            availability: availability,
            isLoadingAvailability: false,
          ),
        );
      }
    } on Object catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoadingAvailability: false,
            availabilityError: error,
          ),
        );
      }
    }
  }

  Future<bool> _runOperation(
    HostPropertyOperation operation,
    Future<void> Function() action,
  ) async {
    if (_isSaving) return false;
    _isSaving = true;
    emit(
      state.copyWith(
        isSaving: true,
        clearOperationError: true,
        clearLastOperation: true,
      ),
    );
    try {
      await action();
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, lastOperation: operation));
      }
      await _refreshProperty();
      return true;
    } on Object catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isSaving: false, operationError: error));
      }
      return false;
    } finally {
      _isSaving = false;
    }
  }

  Future<void> _refreshProperty() async {
    try {
      final response = await _repository.getHostProperty(propertyId);
      final property = _propertyFromResponse(response);
      if (!isClosed) {
        emit(
          state.copyWith(
            property: property,
            selectedAmenityIds: _amenityIds(property) ?? const {},
            amenitySelectionAvailable: property['amenityIds'] is List,
            clearLoadError: true,
          ),
        );
      }
    } on Object catch (error) {
      if (!isClosed) emit(state.copyWith(loadError: error));
    }
  }

  Future<bool> _rejectInvalidImageOrder() async {
    if (!isClosed) {
      emit(
        state.copyWith(
          operationError: const FormatException(
            'Image order must include every property image exactly once.',
          ),
        ),
      );
    }
    return false;
  }

  bool _isCompleteImageOrder(ReorderPropertyImagesRequest request) {
    final rawImages = state.property?['images'];
    if (rawImages is! List || rawImages.isEmpty) return false;
    final currentIds = rawImages
        .whereType<Map>()
        .map((image) => image['id']?.toString() ?? '')
        .toList(growable: false);
    final requested = request.imageOrders;
    if (currentIds.length != rawImages.length ||
        currentIds.any((id) => id.isEmpty) ||
        currentIds.toSet().length != currentIds.length ||
        requested.length != currentIds.length) {
      return false;
    }
    final requestedIds = requested.map((order) => order.imageId).toSet();
    final displayOrders = requested.map((order) => order.displayOrder).toSet();
    return requestedIds.length == currentIds.length &&
        requestedIds.containsAll(currentIds) &&
        displayOrders.length == requested.length &&
        List<int>.generate(
          requested.length,
          (index) => index,
        ).every(displayOrders.contains);
  }

  Set<String>? _amenityIds(Map<String, dynamic> property) {
    final value = property['amenityIds'];
    if (value is List) {
      return value
          .whereType<String>()
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet();
    }
    return null;
  }

  Map<String, dynamic> _propertyFromResponse(Map<String, dynamic> response) {
    final property = response['property'];
    return property is Map ? Map<String, dynamic>.from(property) : response;
  }
}
