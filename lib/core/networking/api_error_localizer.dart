import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/widgets.dart';

extension AppExceptionLocalization on AppException {
  String localizedMessage(BuildContext context) {
    if (errorType == AppErrorType.rateLimited) {
      return localizedRateLimitMessage(
        context,
        retryAfterSeconds: retryAfterSeconds,
      );
    }
    final strings = S.of(context);
    return switch (code) {
      AppErrorCode.invalidCredentials => strings.invalidCredentials,
      AppErrorCode.invalidEmail => strings.invalidEmail,
      AppErrorCode.emailAlreadyRegistered => strings.emailAlreadyRegistered,
      AppErrorCode.emailNotVerified => strings.emailNotVerified,
      AppErrorCode.invalidResetCode => strings.invalidResetCode,
      AppErrorCode.incorrectCurrentPassword => strings.incorrectCurrentPassword,
      AppErrorCode.invalidOtp => strings.invalidVerificationCode,
      AppErrorCode.expiredOtp => strings.expiredVerificationCode,
      AppErrorCode.passwordValidation => strings.passwordValidationError,
      AppErrorCode.passwordMismatch => strings.passwordMismatch,
      AppErrorCode.missingRequiredFields => strings.missingRequiredFields,
      AppErrorCode.invalidPhoneNumber => strings.invalidEgyptianMobile,
      AppErrorCode.phoneAlreadyInUse => strings.phoneAlreadyInUse,
      AppErrorCode.unauthorized => strings.expiredSessionError,
      AppErrorCode.forbidden => strings.forbiddenRequestError,
      AppErrorCode.notFound => strings.resourceNotFoundError,
      AppErrorCode.duplicateRequest => strings.duplicateRequestError,
      AppErrorCode.rateLimited => localizedRateLimitMessage(context),
      AppErrorCode.network => strings.apiNetworkError,
      AppErrorCode.timeout => strings.apiTimeoutError,
      AppErrorCode.server => strings.apiServerError,
      AppErrorCode.profileUnavailable => strings.phoneProfileUnavailable,
      AppErrorCode.hostActivation => strings.becomeHostConfirmation,
      AppErrorCode.invalidUpload => strings.identityImageUnavailable,
      AppErrorCode.accountDeletionBlocked =>
        strings.accountDeletionBlockedByBookings,
      AppErrorCode.accountDeletionCleanupFailed =>
        strings.accountDeletionCleanupFailed,
      AppErrorCode.unknown => strings.apiUnknownError,
    };
  }
}

String localizedRateLimitMessage(
  BuildContext context, {
  int? retryAfterSeconds,
}) => S.of(context).apiRateLimited(retryAfterSeconds ?? 60);
