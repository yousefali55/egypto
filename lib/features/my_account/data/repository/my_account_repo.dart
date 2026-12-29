import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/my_account/data/identity_image_validator.dart';
import 'package:egypto/features/my_account/data/models/identity_verification_request.dart';
import 'package:egypto/features/my_account/data/models/identity_verification_status_response.dart';
import 'package:egypto/features/my_account/data/models/update_profile_phone_request.dart';
import 'package:egypto/features/my_account/data/models/change_password_request.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/data/models/update_instapay_identifier_request.dart';

class MyAccountRepo {
  MyAccountRepo(
    this._apiService, {
    IdentityImageValidator? identityImageValidator,
  }) : _identityImageValidator =
           identityImageValidator ?? IdentityImageValidator();

  final ApiService _apiService;
  final IdentityImageValidator _identityImageValidator;
  UserProfileModel? _cachedProfile;
  int _profileRevision = 0;

  UserProfileModel? get cachedProfile => _cachedProfile;

  Future<UserProfileModel> getProfile() async {
    final revision = _profileRevision;
    try {
      final profile = await _apiService.getProfile();
      _cacheProfile(profile, revision);
      return profile;
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  void invalidateProfileCache() {
    _profileRevision++;
    _cachedProfile = null;
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> deleteAccount() async {
    try {
      await _apiService.deleteAccount();
      invalidateProfileCache();
    } on DioException catch (exception) {
      final error = ApiErrorHandler.handle(exception);
      if (_isDeletionBlockedByBookings(exception.response?.data)) {
        throw AppException(
          errorType: error.errorType,
          message: error.message,
          code: AppErrorCode.accountDeletionBlocked,
          fieldErrors: error.fieldErrors,
          diagnostics: error.diagnostics,
        );
      }
      throw error;
    }
  }

  Future<void> updateInstapayIdentifier(String identifier) async {
    final revision = _profileRevision;
    try {
      await _apiService.updateInstapayIdentifier(
        UpdateInstapayIdentifierRequest(identifier: identifier.trim()),
      );
      final profile = _cachedProfile;
      if (profile != null && revision == _profileRevision) {
        _cacheProfile(
          UserProfileModel(
            id: profile.id,
            firstName: profile.firstName,
            lastName: profile.lastName,
            email: profile.email,
            phone: profile.phone,
            instapayIdentifier: identifier.trim(),
            isHost: profile.isHost,
            isAdmin: profile.isAdmin,
            identityVerificationStatus: profile.identityVerificationStatus,
            createdAt: profile.createdAt,
          ),
          revision,
        );
      }
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<UserProfileModel> activateHost() async {
    final revision = _profileRevision;
    try {
      await _apiService.activateHost();
      final profile = await _apiService.getProfile();
      _cacheProfile(profile, revision);
      if (!profile.isHost) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'Host activation was not reflected in the profile.',
          code: AppErrorCode.hostActivation,
        );
      }

      return profile;
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiService.changePassword(
        ChangePasswordRequest(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      );
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<String?> updatePhone(String phone) async {
    final revision = _profileRevision;
    try {
      var profile = _cachedProfile;
      if (!_hasRequiredNames(profile)) {
        try {
          profile = await _apiService.getProfile();
        } on DioException {
          rethrow;
        } on Object {
          throw const AppException(
            errorType: AppErrorType.profileUnavailable,
            message: 'Profile details could not be loaded for phone update.',
            code: AppErrorCode.profileUnavailable,
          );
        }

        _cacheProfile(profile, revision);
      }

      if (!_hasRequiredNames(profile)) {
        throw const AppException(
          errorType: AppErrorType.profileUnavailable,
          message: 'Profile first and last name are required to update phone.',
          code: AppErrorCode.profileUnavailable,
        );
      }
      final currentProfile = profile!;

      final response = await _apiService.updateProfilePhone(
        UpdateProfilePhoneRequest(
          firstName: currentProfile.firstName.trim(),
          lastName: currentProfile.lastName.trim(),
          phone: phone,
        ),
      );

      final responsePhone = response is Map ? response['phone'] : null;
      final updatedPhone =
          responsePhone is String && responsePhone.trim().isNotEmpty
          ? responsePhone.trim()
          : phone;
      _cacheProfile(
        UserProfileModel(
          id: currentProfile.id,
          firstName: currentProfile.firstName,
          lastName: currentProfile.lastName,
          email: currentProfile.email,
          phone: updatedPhone,
          instapayIdentifier: currentProfile.instapayIdentifier,
          isHost: currentProfile.isHost,
          isAdmin: currentProfile.isAdmin,
          identityVerificationStatus: currentProfile.identityVerificationStatus,
          createdAt: currentProfile.createdAt,
        ),
        revision,
      );
      return updatedPhone;
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> submitIdentityVerification(
    IdentityVerificationRequest request, {
    ProgressCallback? onSendProgress,
  }) async {
    try {
      final validatedImages = await Future.wait([
        _identityImageValidator.validate(request.selfiePath),
        _identityImageValidator.validate(request.nationalIdFrontPath),
        _identityImageValidator.validate(request.nationalIdBackPath),
      ]);
      final selfie = await MultipartFile.fromFile(
        request.selfiePath,
        filename: 'selfie.${validatedImages[0].extension}',
        contentType: validatedImages[0].mediaType,
      );
      final front = await MultipartFile.fromFile(
        request.nationalIdFrontPath,
        filename: 'national-id-front.${validatedImages[1].extension}',
        contentType: validatedImages[1].mediaType,
      );
      final back = await MultipartFile.fromFile(
        request.nationalIdBackPath,
        filename: 'national-id-back.${validatedImages[2].extension}',
        contentType: validatedImages[2].mediaType,
      );
      await _apiService.submitIdentityVerification(
        selfie,
        front,
        back,
        onSendProgress,
      );
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    } on FileSystemException {
      throw const IdentityImageValidationException(
        IdentityImageValidationFailure.unavailable,
      );
    }
  }

  Future<void> validateIdentityImage(String path) async {
    await _identityImageValidator.validate(path);
  }

  Future<IdentityVerificationStatusResponse>
  getIdentityVerificationStatus() async {
    try {
      return IdentityVerificationStatusResponse.fromJson(
        await _apiService.getIdentityVerificationStatus(),
      );
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  bool _hasRequiredNames(UserProfileModel? profile) =>
      profile != null &&
      profile.firstName.trim().isNotEmpty &&
      profile.lastName.trim().isNotEmpty;

  void _cacheProfile(UserProfileModel profile, int revision) {
    if (revision == _profileRevision) _cachedProfile = profile;
  }

  bool _isDeletionBlockedByBookings(Object? responseBody) {
    if (responseBody is! Map) return false;
    final diagnosticText = [
      for (final key in [
        'code',
        'errorCode',
        'error_code',
        'title',
        'type',
        'detail',
        'message',
        'error',
      ])
        if (responseBody[key] is String) responseBody[key] as String,
      if (responseBody['errors'] is Map)
        for (final entry in (responseBody['errors'] as Map).entries) ...[
          entry.key.toString(),
          if (entry.value is String) entry.value as String,
          if (entry.value is List) ...(entry.value as List).whereType<String>(),
        ],
    ].join(' ').toLowerCase();
    return (diagnosticText.contains('booking') ||
            diagnosticText.contains('reservation')) &&
        (diagnosticText.contains('active') ||
            diagnosticText.contains('upcoming') ||
            diagnosticText.contains('ongoing'));
  }
}
