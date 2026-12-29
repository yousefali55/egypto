import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' as intl;

enum AppErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimited,
  profileUnavailable,
  invalidUpload,
  server,
  unknown,
}

enum AppErrorCode {
  invalidCredentials,
  invalidEmail,
  emailAlreadyRegistered,
  emailNotVerified,
  invalidResetCode,
  incorrectCurrentPassword,
  invalidOtp,
  expiredOtp,
  passwordValidation,
  passwordMismatch,
  missingRequiredFields,
  invalidPhoneNumber,
  phoneAlreadyInUse,
  unauthorized,
  forbidden,
  notFound,
  duplicateRequest,
  rateLimited,
  network,
  timeout,
  server,
  profileUnavailable,
  hostActivation,
  invalidUpload,
  accountDeletionBlocked,
  accountDeletionCleanupFailed,
  unknown,
}

class AppException implements Exception {
  const AppException({
    required this.errorType,
    required this.message,
    this.code = AppErrorCode.unknown,
    this.fieldErrors = const {},
    this.diagnostics,
    this.retryAfterSeconds,
  });

  final AppErrorType errorType;
  final String message;
  final AppErrorCode code;
  final Map<String, String> fieldErrors;
  final ApiDiagnosticInfo? diagnostics;
  final int? retryAfterSeconds;

  AppException withDiagnostics(ApiDiagnosticInfo value) => AppException(
    errorType: errorType,
    message: message,
    code: code,
    fieldErrors: fieldErrors,
    diagnostics: value,
    retryAfterSeconds: retryAfterSeconds,
  );

  @override
  String toString() {
    return 'AppException(type: $errorType, message: $message)';
  }
}

class ApiDiagnosticInfo {
  const ApiDiagnosticInfo({
    required this.statusCode,
    required this.route,
    required this.dioExceptionType,
    this.backendCode,
    this.backendTitle,
    this.traceId,
  });

  final int? statusCode;
  final String route;
  final DioExceptionType dioExceptionType;
  final String? backendCode;
  final String? backendTitle;
  final String? traceId;

  String toSafeLogString() {
    final fields = <String>[
      if (statusCode != null) 'HTTP $statusCode',
      'route=$route',
      'dio=${dioExceptionType.name}',
      if (backendCode != null) 'code=$backendCode',
      if (backendTitle != null) 'title="$backendTitle"',
      if (traceId != null) 'traceId=$traceId',
    ];
    return fields.join(' ');
  }
}

class ApiErrorHandler {
  const ApiErrorHandler._();

  static AppException handle(
    DioException exception, {
    DateTime Function()? clock,
  }) {
    final mapped = switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const AppException(
        errorType: AppErrorType.timeout,
        message: 'Connection timeout. Please try again.',
        code: AppErrorCode.timeout,
      ),
      DioExceptionType.connectionError => const AppException(
        errorType: AppErrorType.network,
        message: 'Could not connect to the server.',
        code: AppErrorCode.network,
      ),
      DioExceptionType.badResponse => _handleBadResponse(
        exception,
        clock: clock,
      ),
      DioExceptionType.cancel => const AppException(
        errorType: AppErrorType.unknown,
        message: 'Request was cancelled.',
      ),
      DioExceptionType.badCertificate => const AppException(
        errorType: AppErrorType.network,
        message: 'Secure connection could not be established.',
      ),
      DioExceptionType.unknown => const AppException(
        errorType: AppErrorType.unknown,
        message: 'Something went wrong. Please try again.',
      ),
    };
    final diagnostics = _createDiagnostics(exception);
    if (kDebugMode) {
      debugPrint('[API error] ${diagnostics.toSafeLogString()}');
    }
    return mapped.withDiagnostics(diagnostics);
  }

  static AppException _handleBadResponse(
    DioException exception, {
    DateTime Function()? clock,
  }) {
    final statusCode = exception.response?.statusCode;
    final extracted = _extractResponse(exception.response?.data);
    final debugMessage = extracted.message;
    final code = extracted.code?.toLowerCase().trim();
    final title = extracted.title?.toLowerCase().trim();
    final fields = extracted.fieldErrors;
    final isOtpVerification = exception.requestOptions.path
        .toLowerCase()
        .contains('auth/verify-otp');
    final combinedText = [
      ...fields.entries.map((entry) => '${entry.key} ${entry.value}'),
      code ?? '',
      debugMessage ?? '',
    ].join(' ').toLowerCase();

    if (statusCode != null && statusCode >= 500 && statusCode <= 599) {
      return AppException(
        errorType: AppErrorType.server,
        message: 'Server error. Please try again later.',
        code: AppErrorCode.server,
      );
    }

    switch (statusCode) {
      case 401:
        final unauthorizedCode = _mappedErrorCode(
          combinedText,
          fields,
          isOtpVerification: isOtpVerification,
        );
        return AppException(
          errorType: AppErrorType.unauthorized,
          message: 'Unauthorized. Please login again.',
          code: unauthorizedCode == AppErrorCode.unknown
              ? AppErrorCode.unauthorized
              : unauthorizedCode,
          fieldErrors: fields,
        );

      case 403:
        return AppException(
          errorType: AppErrorType.forbidden,
          message: title == 'emailnotverified'
              ? debugMessage ?? 'Email is not verified.'
              : 'You do not have permission to access this resource.',
          code: title == 'emailnotverified'
              ? AppErrorCode.emailNotVerified
              : AppErrorCode.forbidden,
          fieldErrors: fields,
        );
      case 400:
        final mapped = _mappedErrorCode(
          combinedText,
          fields,
          isOtpVerification: isOtpVerification,
        );
        return AppException(
          errorType: AppErrorType.validation,
          message: debugMessage ?? 'Invalid input.',
          code: mapped,
          fieldErrors: fields,
        );
      case 404:
        return AppException(
          errorType: AppErrorType.notFound,
          message: 'The requested resource was not found.',
          code: AppErrorCode.notFound,
          fieldErrors: fields,
        );

      case 409:
        final conflictCode = _mapValidation(combinedText, fields);
        return AppException(
          errorType: AppErrorType.conflict,
          message: 'The request conflicts with the current resource state.',
          code: conflictCode == AppErrorCode.unknown
              ? AppErrorCode.duplicateRequest
              : conflictCode,
          fieldErrors: fields,
        );

      case 413:
        return AppException(
          errorType: AppErrorType.invalidUpload,
          message: 'The upload request is too large.',
          code: AppErrorCode.invalidUpload,
          fieldErrors: fields,
        );

      case 429:
        return AppException(
          errorType: AppErrorType.rateLimited,
          message: 'Too many requests. Please wait before trying again.',
          code: AppErrorCode.rateLimited,
          retryAfterSeconds: _retryAfterSeconds(exception, clock: clock),
        );

      case 422:
        final mapped = _mappedErrorCode(
          combinedText,
          fields,
          isOtpVerification: isOtpVerification,
        );
        return AppException(
          errorType: AppErrorType.validation,
          message: debugMessage ?? 'Validation failed.',
          code: mapped,
          fieldErrors: fields,
        );

      case 410:
        final mapped = _mapValidation(combinedText, fields);
        return AppException(
          errorType: AppErrorType.validation,
          message: debugMessage ?? 'Verification code expired.',
          code: mapped != AppErrorCode.unknown
              ? mapped
              : isOtpVerification
              ? AppErrorCode.expiredOtp
              : AppErrorCode.unknown,
          fieldErrors: fields,
        );

      default:
        return AppException(
          errorType: AppErrorType.unknown,
          message: debugMessage ?? 'Something went wrong. Please try again.',
          code: _mapValidation(combinedText, fields),
          fieldErrors: fields,
        );
    }
  }

  static int? _retryAfterSeconds(
    DioException exception, {
    DateTime Function()? clock,
  }) {
    final value = exception.response?.headers.value('retry-after')?.trim();
    if (value == null || value.isEmpty) return null;
    final seconds = int.tryParse(value);
    if (seconds != null) return seconds >= 0 ? seconds : null;

    try {
      final retryAt = intl.DateFormat(
        "EEE, dd MMM yyyy HH:mm:ss 'GMT'",
        'en_US',
      ).parseStrict(value, true);
      final currentTime = (clock?.call() ?? DateTime.now()).toUtc();
      final remaining = retryAt.toUtc().difference(currentTime);
      if (remaining.isNegative) return 0;
      return (remaining.inMilliseconds + 999) ~/ 1000;
    } on FormatException {
      return null;
    }
  }

  static ApiDiagnosticInfo _createDiagnostics(DioException exception) {
    final extracted = _extractResponse(exception.response?.data);
    final responseHeaders = exception.response?.headers;
    final traceId =
        _safeTraceId(extracted.traceId) ??
        _safeTraceId(responseHeaders?.value('x-request-id')) ??
        _safeTraceId(responseHeaders?.value('request-id')) ??
        _safeTraceId(responseHeaders?.value('trace-id'));
    return ApiDiagnosticInfo(
      statusCode: exception.response?.statusCode,
      route: _safeRoute(exception.requestOptions.path),
      dioExceptionType: exception.type,
      backendCode: _safeCode(extracted.code),
      backendTitle: _safeTitle(extracted.title),
      traceId: traceId,
    );
  }

  static String _safeRoute(String path) {
    final pathWithoutQuery = path.split('?').first.split('#').first;
    final uri = Uri.tryParse(pathWithoutQuery);
    final segments = uri?.pathSegments ?? pathWithoutQuery.split('/');
    final safeSegments = segments.where((segment) => segment.isNotEmpty).map((
      segment,
    ) {
      final isSensitiveIdentifier =
          segment.contains('@') ||
          segment.length > 64 ||
          RegExp(r'^\d+$').hasMatch(segment) ||
          RegExp(r'^[0-9a-fA-F-]{16,}$').hasMatch(segment);
      return isSensitiveIdentifier ? ':id' : segment;
    });
    return '/${safeSegments.join('/')}';
  }

  static String? _safeCode(String? value) {
    if (value == null) return null;
    final candidate = value.trim();
    return RegExp(r'^[A-Za-z][A-Za-z0-9_.-]{0,63}$').hasMatch(candidate)
        ? candidate
        : null;
  }

  static String? _safeTitle(String? value) {
    if (value == null) return null;
    final candidate = value.trim();
    if (_safeCode(candidate) != null) return candidate;
    const standardTitles = {
      'Bad Request',
      'Unauthorized',
      'Forbidden',
      'Not Found',
      'Conflict',
      'Payload Too Large',
      'Unprocessable Entity',
      'Internal Server Error',
      'Service Unavailable',
    };
    return standardTitles.contains(candidate) ? candidate : null;
  }

  static String? _safeTraceId(String? value) {
    if (value == null) return null;
    final candidate = value.trim();
    return RegExp(r'^[A-Za-z0-9._-]{8,128}$').hasMatch(candidate)
        ? candidate
        : null;
  }

  static AppErrorCode _mappedErrorCode(
    String text,
    Map<String, String> fields, {
    required bool isOtpVerification,
  }) {
    final mapped = _mapValidation(text, fields);
    if (mapped != AppErrorCode.unknown) return mapped;
    return isOtpVerification ? AppErrorCode.invalidOtp : AppErrorCode.unknown;
  }

  static _ExtractedResponse _extractResponse(Object? data) {
    if (data is! Map) {
      if (data is List) {
        final strings = data.whereType<String>().toList();
        return _ExtractedResponse(
          message: strings.isEmpty ? null : strings.join(' '),
        );
      }
      return const _ExtractedResponse();
    }

    final map = data.map((key, value) => MapEntry(key.toString(), value));
    final title = map['title'] is String
        ? (map['title'] as String).trim()
        : null;
    String? code;
    for (final key in ['code', 'errorCode', 'error_code', 'type']) {
      final value = map[key];
      if (value is String && value.isNotEmpty) code = value;
    }
    if (code == null && map['title'] is String) {
      code = map['title'] as String;
    }

    String? message;
    for (final key in ['detail', 'message', 'error', 'title', 'description']) {
      final value = map[key];
      if (value is String && value.trim().isNotEmpty) {
        message = value.trim();
        break;
      }
    }
    if (message == null && map['errors'] is Map) {
      message = 'Validation failed.';
    }
    String? traceId;
    for (final key in ['traceId', 'requestId', 'request_id']) {
      final value = map[key];
      if (value is String && value.trim().isNotEmpty) {
        traceId = value.trim();
        break;
      }
    }

    final fields = <String, String>{};
    final errorContainer = map['errors'];
    if (errorContainer is Map) {
      for (final entry in errorContainer.entries) {
        final value = entry.value;
        if (value is List) {
          fields[entry.key.toString()] = value.whereType<String>().join(' ');
        } else if (value is String) {
          fields[entry.key.toString()] = value;
        }
      }
    } else {
      for (final entry in map.entries) {
        final key = entry.key.toLowerCase();
        if (const [
          'email',
          'password',
          'currentpassword',
          'newpassword',
          'phone',
          'otp',
          'code',
          'confirmpassword',
          'firstName',
          'lastName',
        ].map((item) => item.toLowerCase()).contains(key)) {
          final value = entry.value;
          if (value is String) fields[entry.key] = value;
          if (value is List) {
            fields[entry.key] = value.whereType<String>().join(' ');
          }
        }
      }
    }

    if (message == null && fields.isNotEmpty) {
      message = fields.values.join(' ');
    }

    return _ExtractedResponse(
      message: message,
      code: code,
      title: title,
      traceId: traceId,
      fieldErrors: fields,
    );
  }

  static AppErrorCode _mapValidation(String text, Map<String, String> fields) {
    text = text.replaceAll('_', ' ').replaceAll('-', ' ');
    final compactText = text.replaceAll(RegExp(r'[^a-z0-9]'), '');
    final normalizedFields = fields.keys
        .map((key) => key.toLowerCase())
        .join(' ');
    if (text.contains('current password') ||
        text.contains('invalid current') ||
        normalizedFields.contains('currentpassword')) {
      if (text.contains('incorrect') ||
          text.contains('invalid') ||
          text.contains('wrong') ||
          text.contains('match')) {
        return AppErrorCode.incorrectCurrentPassword;
      }
    }
    if (text.contains('incorrect password') ||
        text.contains('invalid password') ||
        text.contains('wrong password') ||
        text.contains('credentials')) {
      return AppErrorCode.invalidCredentials;
    }
    if (text.contains('email already') ||
        text.contains('already registered') ||
        text.contains('email exists') ||
        text.contains('duplicate email')) {
      return AppErrorCode.emailAlreadyRegistered;
    }
    if (compactText.contains('invalidresetcode') ||
        (text.contains('reset code') &&
            (text.contains('invalid') ||
                text.contains('incorrect') ||
                text.contains('expired')))) {
      return AppErrorCode.invalidResetCode;
    }
    if (text.contains('invalid email') ||
        text.contains('email is required') ||
        normalizedFields.contains('email')) {
      if (text.contains('invalid') ||
          text.contains('required') ||
          text.contains('format')) {
        return AppErrorCode.invalidEmail;
      }
    }
    if (text.contains('otp') ||
        text.contains('verification code') ||
        normalizedFields.contains('otp')) {
      if (text.contains('expired')) return AppErrorCode.expiredOtp;
      return AppErrorCode.invalidOtp;
    }
    if (text.contains('password') &&
        (text.contains('minimum') ||
            text.contains('length') ||
            text.contains('weak') ||
            text.contains('validation') ||
            text.contains('required'))) {
      return AppErrorCode.passwordValidation;
    }
    if (text.contains('phone') &&
        (text.contains('already') ||
            text.contains('in use') ||
            text.contains('exists'))) {
      return AppErrorCode.phoneAlreadyInUse;
    }
    if (text.contains('phone') &&
        (text.contains('invalid') ||
            text.contains('required') ||
            text.contains('format'))) {
      return AppErrorCode.invalidPhoneNumber;
    }
    if (text.contains('required') ||
        text.contains('missing') ||
        normalizedFields.contains('firstname') ||
        normalizedFields.contains('lastname')) {
      return AppErrorCode.missingRequiredFields;
    }
    return AppErrorCode.unknown;
  }
}

class _ExtractedResponse {
  const _ExtractedResponse({
    this.message,
    this.code,
    this.title,
    this.traceId,
    this.fieldErrors = const {},
  });

  final String? message;
  final String? code;
  final String? title;
  final String? traceId;
  final Map<String, String> fieldErrors;
}
