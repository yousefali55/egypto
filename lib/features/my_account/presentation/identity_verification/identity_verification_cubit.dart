import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/my_account/data/identity_image_validator.dart';
import 'package:egypto/features/my_account/data/models/identity_verification_request.dart';
import 'package:egypto/features/my_account/data/models/identity_verification_status_response.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/identity_verification/identity_image_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

enum IdentityVerificationStage { editing, submitting, submitted }

enum IdentityVerificationError {
  imageUnavailable,
  imageEmpty,
  unsupportedImage,
  imageTooLarge,
  uploadTooLarge,
  permissionDenied,
  network,
  unauthorized,
  validation,
  server,
  statusUnavailable,
  unknown,
}

enum IdentityStatusLoadState { loading, loaded, empty, failed }

class IdentityVerificationState {
  const IdentityVerificationState({
    this.currentStep = 0,
    this.images = const {},
    this.stage = IdentityVerificationStage.editing,
    this.statusLoadState = IdentityStatusLoadState.loading,
    this.identityStatus,
    this.isResubmission = false,
    this.progress = 0,
    this.confirmed = false,
    this.error,
    this.errorStep,
  });

  final int currentStep;
  final Map<IdentityImageSlot, XFile> images;
  final IdentityVerificationStage stage;
  final IdentityStatusLoadState statusLoadState;
  final IdentityVerificationStatus? identityStatus;
  final bool isResubmission;
  final double progress;
  final bool confirmed;
  final IdentityVerificationError? error;
  final int? errorStep;

  bool get isReview => currentStep == 3;
  bool get canEdit =>
      statusLoadState == IdentityStatusLoadState.loaded &&
      (identityStatus == IdentityVerificationStatus.notSubmitted ||
          (identityStatus == IdentityVerificationStatus.rejected &&
              isResubmission)) &&
      stage == IdentityVerificationStage.editing;
  bool get canContinue =>
      canEdit &&
      currentStep < 3 &&
      images.containsKey(IdentityImageSlot.values[currentStep]);
  bool get canSubmit =>
      canEdit &&
      isReview &&
      IdentityImageSlot.values.every(images.containsKey) &&
      confirmed;

  IdentityVerificationState copyWith({
    int? currentStep,
    Map<IdentityImageSlot, XFile>? images,
    IdentityVerificationStage? stage,
    IdentityStatusLoadState? statusLoadState,
    IdentityVerificationStatus? identityStatus,
    bool? isResubmission,
    double? progress,
    bool? confirmed,
    IdentityVerificationError? error,
    int? errorStep,
    bool clearError = false,
    bool clearIdentityStatus = false,
  }) {
    return IdentityVerificationState(
      currentStep: currentStep ?? this.currentStep,
      images: images ?? this.images,
      stage: stage ?? this.stage,
      statusLoadState: statusLoadState ?? this.statusLoadState,
      identityStatus: clearIdentityStatus
          ? null
          : identityStatus ?? this.identityStatus,
      isResubmission: isResubmission ?? this.isResubmission,
      progress: progress ?? this.progress,
      confirmed: confirmed ?? this.confirmed,
      error: clearError ? null : error ?? this.error,
      errorStep: clearError ? null : errorStep ?? this.errorStep,
    );
  }
}

class IdentityVerificationCubit extends Cubit<IdentityVerificationState> {
  IdentityVerificationCubit(this._repository, this._imagePicker)
    : super(const IdentityVerificationState());

  final MyAccountRepo _repository;
  final IdentityImagePicker _imagePicker;
  Future<void>? _activeStatusLoad;

  Future<void> loadStatus({bool forceRefresh = false}) {
    if (isClosed) return Future<void>.value();

    final activeLoad = _activeStatusLoad;
    if (activeLoad != null) return activeLoad;
    if (!forceRefresh &&
        state.statusLoadState == IdentityStatusLoadState.loaded) {
      return Future<void>.value();
    }

    final load = _loadStatus();
    _activeStatusLoad = load;
    return load.whenComplete(() {
      if (identical(_activeStatusLoad, load)) _activeStatusLoad = null;
    });
  }

  Future<void> _loadStatus() async {
    emit(
      state.copyWith(
        statusLoadState: IdentityStatusLoadState.loading,
        isResubmission: false,
        clearError: true,
        clearIdentityStatus: true,
      ),
    );
    try {
      final response = await _repository.getIdentityVerificationStatus();
      if (isClosed) return;
      if (response.isEmpty) {
        emit(state.copyWith(statusLoadState: IdentityStatusLoadState.empty));
        return;
      }
      if (response.hasUnsupportedStatus || response.status == null) {
        emit(
          state.copyWith(
            statusLoadState: IdentityStatusLoadState.failed,
            error: IdentityVerificationError.statusUnavailable,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          statusLoadState: IdentityStatusLoadState.loaded,
          identityStatus: response.status,
          isResubmission: false,
          clearError: true,
        ),
      );
    } on AppException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            statusLoadState: IdentityStatusLoadState.failed,
            error: _mapStatusError(error.errorType),
          ),
        );
      }
    } on Object catch (error) {
      if (!isClosed) {
        final mapped = error is DioException
            ? _mapStatusError(ApiErrorHandler.handle(error).errorType)
            : IdentityVerificationError.statusUnavailable;
        emit(
          state.copyWith(
            statusLoadState: IdentityStatusLoadState.failed,
            error: mapped,
          ),
        );
      }
    }
  }

  Future<void> chooseImage(IdentityImageSlot slot, ImageSource source) async {
    if (!state.canEdit) {
      return;
    }
    try {
      final image = await _imagePicker.pick(slot: slot, source: source);
      if (image == null || isClosed) return;
      await _repository.validateIdentityImage(image.path);
      if (isClosed) return;
      emit(
        state.copyWith(
          images: Map.unmodifiable({...state.images, slot: image}),
          confirmed: false,
          clearError: true,
        ),
      );
    } on IdentityImageValidationException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            error: _mapImageFailure(error.failure),
            errorStep: IdentityImageSlot.values.indexOf(slot),
          ),
        );
      }
    } on PlatformException catch (error) {
      if (isClosed) return;
      final denied = error.code.toLowerCase().contains('denied');
      emit(
        state.copyWith(
          error: denied
              ? IdentityVerificationError.permissionDenied
              : IdentityVerificationError.unknown,
          errorStep: IdentityImageSlot.values.indexOf(slot),
        ),
      );
    } on FileSystemException {
      if (!isClosed) {
        emit(
          state.copyWith(
            error: IdentityVerificationError.imageUnavailable,
            errorStep: IdentityImageSlot.values.indexOf(slot),
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            error: IdentityVerificationError.unknown,
            errorStep: IdentityImageSlot.values.indexOf(slot),
          ),
        );
      }
    }
  }

  void nextStep() {
    if (!state.canContinue) {
      return;
    }
    emit(state.copyWith(currentStep: state.currentStep + 1, clearError: true));
  }

  void previousStep() {
    if (!state.canEdit || state.currentStep == 0) {
      return;
    }
    emit(state.copyWith(currentStep: state.currentStep - 1, clearError: true));
  }

  void goToStep(int index) {
    if (!state.canEdit ||
        index < 0 ||
        index > 3 ||
        (index < 3 &&
            !state.images.containsKey(IdentityImageSlot.values[index]))) {
      return;
    }
    emit(state.copyWith(currentStep: index, clearError: true));
  }

  void setConfirmed(bool value) {
    if (state.canEdit) {
      emit(state.copyWith(confirmed: value, clearError: true));
    }
  }

  void beginResubmission() {
    if (state.statusLoadState != IdentityStatusLoadState.loaded ||
        state.identityStatus != IdentityVerificationStatus.rejected ||
        state.stage != IdentityVerificationStage.editing) {
      return;
    }
    emit(
      state.copyWith(
        currentStep: 0,
        images: const {},
        confirmed: false,
        isResubmission: true,
        clearError: true,
      ),
    );
  }

  Future<void> submit() async {
    if (!state.canSubmit) return;

    final selfie = state.images[IdentityImageSlot.selfie];
    final front = state.images[IdentityImageSlot.nationalIdFront];
    final back = state.images[IdentityImageSlot.nationalIdBack];
    if (selfie == null || front == null || back == null) return;

    emit(
      state.copyWith(
        stage: IdentityVerificationStage.submitting,
        progress: 0,
        clearError: true,
      ),
    );
    try {
      await _repository.submitIdentityVerification(
        IdentityVerificationRequest(
          selfiePath: selfie.path,
          nationalIdFrontPath: front.path,
          nationalIdBackPath: back.path,
        ),
        onSendProgress: (sent, total) {
          if (!isClosed && total > 0) {
            emit(state.copyWith(progress: (sent / total).clamp(0.0, 1.0)));
          }
        },
      );
      if (!isClosed) {
        emit(state.copyWith(stage: IdentityVerificationStage.submitted));
        await loadStatus(forceRefresh: true);
      }
    } on IdentityImageValidationException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            stage: IdentityVerificationStage.editing,
            error: _mapImageFailure(error.failure),
            errorStep: 3,
          ),
        );
      }
    } on AppException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            stage: IdentityVerificationStage.editing,
            error: _mapError(error.errorType),
            errorStep: 3,
          ),
        );
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            stage: IdentityVerificationStage.editing,
            error: error is DioException
                ? _mapError(ApiErrorHandler.handle(error).errorType)
                : IdentityVerificationError.unknown,
            errorStep: 3,
          ),
        );
      }
    }
  }

  IdentityVerificationError _mapError(AppErrorType type) {
    return switch (type) {
      AppErrorType.network ||
      AppErrorType.timeout => IdentityVerificationError.network,
      AppErrorType.unauthorized ||
      AppErrorType.forbidden => IdentityVerificationError.unauthorized,
      AppErrorType.validation => IdentityVerificationError.validation,
      AppErrorType.server => IdentityVerificationError.server,
      AppErrorType.invalidUpload => IdentityVerificationError.uploadTooLarge,
      _ => IdentityVerificationError.unknown,
    };
  }

  IdentityVerificationError _mapStatusError(AppErrorType type) {
    return switch (type) {
      AppErrorType.unauthorized ||
      AppErrorType.forbidden => IdentityVerificationError.unauthorized,
      _ => IdentityVerificationError.statusUnavailable,
    };
  }

  IdentityVerificationError _mapImageFailure(
    IdentityImageValidationFailure failure,
  ) {
    return switch (failure) {
      IdentityImageValidationFailure.unavailable =>
        IdentityVerificationError.imageUnavailable,
      IdentityImageValidationFailure.empty =>
        IdentityVerificationError.imageEmpty,
      IdentityImageValidationFailure.unsupportedFormat =>
        IdentityVerificationError.unsupportedImage,
      IdentityImageValidationFailure.tooLarge =>
        IdentityVerificationError.imageTooLarge,
    };
  }
}
