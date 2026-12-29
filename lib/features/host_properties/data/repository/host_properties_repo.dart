import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/host_properties/data/models/host_properties_page.dart';
import 'package:http_parser/http_parser.dart';

class HostPropertiesRepo {
  static const int _maximumImageBytes = 5 * 1024 * 1024;
  static const int _maximumRequestBytes = 60 * 1024 * 1024;
  static const int _maximumImages = 10;

  HostPropertiesRepo(this._apiService);

  final ApiService _apiService;

  Future<List<Amenity>> getAmenities() async {
    try {
      final response = await _apiService.getAmenities();
      if (response is! List) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'The amenities response was not a list.',
        );
      }
      return response
          .whereType<Map>()
          .map((item) => Amenity.fromJson(Map<String, dynamic>.from(item)))
          .where((item) => item.id.isNotEmpty && item.name.isNotEmpty)
          .toList(growable: false);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<HostPropertiesPage> getHostProperties({
    required int pageNumber,
    required int pageSize,
  }) async {
    try {
      return await _apiService.getHostProperties(pageNumber, pageSize);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<Map<String, dynamic>> getHostProperty(String propertyId) async {
    try {
      final response = await _apiService.getHostProperty(propertyId);
      if (response is! Map) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'The host property response was not an object.',
        );
      }
      return Map<String, dynamic>.from(response);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> updateProperty(
    String propertyId,
    UpdatePropertyRequest request,
  ) async {
    try {
      await _apiService.updateProperty(propertyId, request);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<Object?> getPropertyAvailability({
    required String propertyId,
    required int month,
    required int year,
  }) async {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be from 1 to 12.');
    }
    if (year < 1) {
      throw ArgumentError.value(year, 'year', 'Must be positive.');
    }
    try {
      return await _apiService.getPropertyAvailability(propertyId, month, year);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<String> createProperty(CreatePropertyRequest request) async {
    try {
      final response = await _apiService.createProperty(request.toJson());
      final propertyId = _findPropertyId(response);
      if (propertyId == null) {
        throw StateError(
          'Property creation response did not contain a valid property ID.',
        );
      }
      return propertyId;
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> uploadPropertyImages(
    String propertyId,
    List<String> paths, {
    Set<String> alreadyUploadedPaths = const {},
    void Function(String)? onImageUploaded,
    void Function(PropertyImageMetadata)? onImageMetadataReceived,
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final pendingPaths = paths
          .where((path) => !alreadyUploadedPaths.contains(path))
          .toList(growable: false);
      if (paths.length > _maximumImages) {
        throw const AppException(
          errorType: AppErrorType.invalidUpload,
          message: 'A property cannot have more than ten images.',
          code: AppErrorCode.invalidUpload,
        );
      }
      final inspectedImages = await Future.wait(
        pendingPaths.map(_inspectImage),
      );
      final fileSizes = inspectedImages.map((image) => image.size).toList();
      final totalBytes = fileSizes.fold<int>(0, (total, size) => total + size);
      if (totalBytes > _maximumRequestBytes) {
        throw const AppException(
          errorType: AppErrorType.invalidUpload,
          message: 'The selected images exceed the upload request size limit.',
          code: AppErrorCode.invalidUpload,
        );
      }
      if (pendingPaths.isEmpty) return;

      final files = <MultipartFile>[];
      for (var index = 0; index < pendingPaths.length; index++) {
        files.add(
          await MultipartFile.fromFile(
            pendingPaths[index],
            contentType: inspectedImages[index].mediaType,
          ),
        );
      }
      final response = await _apiService.uploadPropertyImages(
        propertyId,
        files,
        onSendProgress,
      );
      // A successful response confirms the files were accepted even if its
      // body is malformed; do not send them again on retry.
      for (final path in pendingPaths) {
        onImageUploaded?.call(path);
      }
      final metadata = _parseImageMetadata(response, pendingPaths.length);
      for (final image in metadata) {
        onImageMetadataReceived?.call(image);
      }
      onSendProgress?.call(totalBytes, totalBytes);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    } on FileSystemException {
      throw const AppException(
        errorType: AppErrorType.invalidUpload,
        message: 'A selected image is no longer available. Select it again.',
      );
    }
  }

  Future<({int size, MediaType mediaType})> _inspectImage(String path) async {
    final file = File(path);
    final size = await file.length();
    if (size <= 0 || size > _maximumImageBytes) {
      throw const AppException(
        errorType: AppErrorType.invalidUpload,
        message: 'Each property image must be no larger than five megabytes.',
        code: AppErrorCode.invalidUpload,
      );
    }

    RandomAccessFile? handle;
    late final List<int> header;
    try {
      handle = await file.open();
      header = await handle.read(12);
    } finally {
      await handle?.close();
    }

    if (_hasSignature(header, const [0xff, 0xd8, 0xff])) {
      return (size: size, mediaType: MediaType('image', 'jpeg'));
    }
    if (_hasSignature(header, const [
      0x89,
      0x50,
      0x4e,
      0x47,
      0x0d,
      0x0a,
      0x1a,
      0x0a,
    ])) {
      return (size: size, mediaType: MediaType('image', 'png'));
    }
    if (_hasSignature(header, const [0x52, 0x49, 0x46, 0x46]) &&
        _hasSignature(header.sublist(8), const [0x57, 0x45, 0x42, 0x50])) {
      return (size: size, mediaType: MediaType('image', 'webp'));
    }

    throw const AppException(
      errorType: AppErrorType.invalidUpload,
      message: 'Select a valid JPEG, PNG, or WebP property image.',
      code: AppErrorCode.invalidUpload,
    );
  }

  bool _hasSignature(List<int> bytes, List<int> signature) {
    if (bytes.length < signature.length) return false;
    for (var index = 0; index < signature.length; index++) {
      if (bytes[index] != signature[index]) return false;
    }
    return true;
  }

  List<PropertyImageMetadata> _parseImageMetadata(
    Object? response,
    int expectedCount,
  ) {
    if (response is! List ||
        response.length != expectedCount ||
        response.any((image) => image is! Map)) {
      throw const AppException(
        errorType: AppErrorType.validation,
        message: 'The image upload response did not contain image metadata.',
      );
    }
    final images = <PropertyImageMetadata>[];
    for (final value in response) {
      final imageJson = Map<String, dynamic>.from(value as Map);
      final image = PropertyImageMetadata.fromJson(imageJson);
      if (image.id.isEmpty ||
          ApiConstants.resolveMediaUrl(image.url) == null ||
          image.displayOrder < 0 ||
          imageJson['isCover'] is! bool) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'The image upload response contained incomplete metadata.',
        );
      }
      images.add(image);
    }
    return images;
  }

  Future<void> deletePropertyImage(String propertyId, String imageId) async {
    try {
      await _apiService.deletePropertyImage(propertyId, imageId);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> setPropertyCoverImage(String propertyId, String imageId) async {
    try {
      final result = await _apiService.setPropertyCoverImage(
        propertyId,
        imageId,
      );
      if (result != true) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'The server did not confirm the cover image change.',
        );
      }
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> reorderPropertyImages(
    String propertyId,
    ReorderPropertyImagesRequest request,
  ) async {
    try {
      final result = await _apiService.reorderPropertyImages(
        propertyId,
        request,
      );
      if (result != true) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'The server did not confirm the image reorder.',
        );
      }
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<String?> submitProperty(String propertyId) async {
    try {
      final response = await _apiService.submitProperty(propertyId);
      return _findPropertyStatus(response);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<String?> getPropertyStatus(String propertyId) async {
    try {
      var pageNumber = 1;
      var totalPages = 1;
      while (pageNumber <= totalPages) {
        final page = await _apiService.getHostProperties(pageNumber, 20);
        totalPages = page.totalPages;
        for (final property in page.items) {
          if (property.id == propertyId && property.status.trim().isNotEmpty) {
            return property.status;
          }
        }
        pageNumber++;
      }
      return null;
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  String? _findPropertyId(Object? response) {
    if (response is String && _isUuid(response)) return response;
    if (response is! Map) return null;
    for (final key in ['id', 'propertyId']) {
      final value = response[key];
      if (value is String && _isUuid(value)) return value;
    }
    for (final key in ['data', 'property', 'result']) {
      final nested = _findPropertyId(response[key]);
      if (nested != null) return nested;
    }
    return null;
  }

  String? _findPropertyStatus(Object? response) {
    if (response is String && response.trim().isNotEmpty) return response;
    if (response is! Map) return null;
    final status = response['status'];
    if (status is String && status.trim().isNotEmpty) return status;
    for (final key in ['data', 'property', 'result']) {
      final nested = _findPropertyStatus(response[key]);
      if (nested != null) return nested;
    }
    return null;
  }

  bool _isUuid(String value) => RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  ).hasMatch(value);
}
