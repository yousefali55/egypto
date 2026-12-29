import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'maps login credentials and field dictionaries into stable error codes',
    () {
      final credentials = ApiErrorHandler.handle(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/login'),
            statusCode: 401,
            data: {'detail': 'Incorrect password'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(credentials.code, AppErrorCode.invalidCredentials);

      final fields = ApiErrorHandler.handle(
        DioException(
          requestOptions: RequestOptions(path: '/profile'),
          response: Response(
            requestOptions: RequestOptions(path: '/profile'),
            statusCode: 422,
            data: {
              'errors': {
                'email': ['invalid email'],
                'phone': ['already in use'],
              },
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(fields.fieldErrors['email'], 'invalid email');
      expect(fields.fieldErrors['phone'], 'already in use');
    },
  );

  test('maps known error codes and unknown responses safely', () {
    final emailRegistered = ApiErrorHandler.handle(
      DioException(
        requestOptions: RequestOptions(path: '/auth/register'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/register'),
          statusCode: 409,
          data: {'code': 'email_already_registered'},
        ),
        type: DioExceptionType.badResponse,
      ),
    );
    expect(emailRegistered.code, AppErrorCode.emailAlreadyRegistered);

    final unknown = ApiErrorHandler.handle(
      DioException(
        requestOptions: RequestOptions(path: '/profile'),
        response: Response(
          requestOptions: RequestOptions(path: '/profile'),
          statusCode: 418,
          data: {'detail': 'Unrecognized technical response'},
        ),
        type: DioExceptionType.badResponse,
      ),
    );
    expect(unknown.code, AppErrorCode.unknown);

    final invalidResetCode = ApiErrorHandler.handle(
      DioException(
        requestOptions: RequestOptions(path: '/auth/reset-password'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/reset-password'),
          statusCode: 400,
          data: {
            'title': 'InvalidResetCode',
            'status': 400,
            'detail': 'Invalid or expired reset code.',
          },
        ),
        type: DioExceptionType.badResponse,
      ),
    );
    expect(invalidResetCode.code, AppErrorCode.invalidResetCode);

    final expiredResetCode = ApiErrorHandler.handle(
      DioException(
        requestOptions: RequestOptions(path: '/auth/reset-password'),
        response: Response(
          requestOptions: RequestOptions(path: '/auth/reset-password'),
          statusCode: 410,
          data: {
            'title': 'InvalidResetCode',
            'detail': 'The reset code has expired.',
          },
        ),
        type: DioExceptionType.badResponse,
      ),
    );
    expect(expiredResetCode.code, AppErrorCode.invalidResetCode);
  });

  test(
    'preserves EmailNotVerified while keeping other 403 responses generic',
    () {
      final emailNotVerified = ApiErrorHandler.handle(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/login'),
            statusCode: 403,
            data: {
              'type': 'about:blank',
              'title': 'EmailNotVerified',
              'status': 403,
              'detail': 'Email verification is required.',
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(emailNotVerified.code, AppErrorCode.emailNotVerified);
      expect(emailNotVerified.errorType, AppErrorType.forbidden);

      final otherForbidden = ApiErrorHandler.handle(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/login'),
            statusCode: 403,
            data: {'title': 'Forbidden', 'detail': 'Access denied.'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      expect(otherForbidden.code, AppErrorCode.forbidden);
      expect(otherForbidden.errorType, AppErrorType.forbidden);
    },
  );

  test('maps an oversized upload response to an upload error', () {
    final error = ApiErrorHandler.handle(
      DioException(
        requestOptions: RequestOptions(path: '/properties/id/images'),
        response: Response(
          requestOptions: RequestOptions(path: '/properties/id/images'),
          statusCode: 413,
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    expect(error.errorType, AppErrorType.invalidUpload);
    expect(error.code, AppErrorCode.invalidUpload);
  });

  test('retains only safe diagnostics for a server error', () {
    final requestOptions = RequestOptions(
      path: '/identity?documentOwner=private@example.test',
      headers: {'Authorization': 'Bearer access-secret'},
    );
    final error = ApiErrorHandler.handle(
      DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 500,
          data: {
            'title': 'Internal Server Error',
            'status': 500,
            'code': 'IdentitySubmissionFailed',
            'traceId': 'd3b07384d113edec49eaa6238ad5ff00',
            'detail': 'Private identity details and document.jpg',
            'errors': {
              'Selfie': ['Private identity details'],
            },
          },
        ),
        type: DioExceptionType.badResponse,
      ),
    );
    final diagnostics = error.diagnostics!;
    final safeLog = diagnostics.toSafeLogString();

    expect(error.errorType, AppErrorType.server);
    expect(diagnostics.statusCode, 500);
    expect(diagnostics.route, '/identity');
    expect(diagnostics.dioExceptionType, DioExceptionType.badResponse);
    expect(diagnostics.backendCode, 'IdentitySubmissionFailed');
    expect(diagnostics.backendTitle, 'Internal Server Error');
    expect(diagnostics.traceId, 'd3b07384d113edec49eaa6238ad5ff00');
    expect(safeLog, contains('HTTP 500'));
    expect(safeLog, isNot(contains('access-secret')));
    expect(safeLog, isNot(contains('private@example.test')));
    expect(safeLog, isNot(contains('Private identity details')));
    expect(safeLog, isNot(contains('document.jpg')));
    expect(error.fieldErrors, isEmpty);
  });

  test('maps 429 and parses a numeric Retry-After header', () {
    final error = _rateLimitError('37');

    expect(error.errorType, AppErrorType.rateLimited);
    expect(error.code, AppErrorCode.rateLimited);
    expect(error.retryAfterSeconds, 37);
    expect(error.diagnostics?.backendTitle, 'TooManyRequests');
    expect(error.message, isNot(contains('arbitrary server text')));
  });

  test('parses a future HTTP-date Retry-After using the injected clock', () {
    final error = _rateLimitError(
      'Mon, 28 Dec 2026 10:02:00 GMT',
      clock: () => DateTime.utc(2026, 12, 28, 10),
    );

    expect(error.retryAfterSeconds, 120);
  });

  test('returns zero for an HTTP-date Retry-After in the past', () {
    final error = _rateLimitError(
      'Mon, 28 Dec 2026 09:59:00 GMT',
      clock: () => DateTime.utc(2026, 12, 28, 10),
    );

    expect(error.retryAfterSeconds, 0);
  });

  test('ignores invalid and missing Retry-After values', () {
    expect(_rateLimitError('not-a-date').retryAfterSeconds, isNull);
    expect(_rateLimitError(null).retryAfterSeconds, isNull);
  });

  testWidgets('rate limit feedback is localized and includes wait duration', (
    tester,
  ) async {
    final error = AppException(
      errorType: AppErrorType.rateLimited,
      code: AppErrorCode.rateLimited,
      message: 'Too many requests.',
      retryAfterSeconds: 37,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: const [
          S.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: S.delegate.supportedLocales,
        home: Builder(
          builder: (context) => Text(error.localizedMessage(context)),
        ),
      ),
    );

    expect(
      find.text(
        'طلبات كثيرة جدًا. يُرجى الانتظار 37 ثانية قبل المحاولة مرة أخرى.',
      ),
      findsOneWidget,
    );
  });
}

AppException _rateLimitError(String? retryAfter, {DateTime Function()? clock}) {
  final requestOptions = RequestOptions(path: '/auth/login');
  return ApiErrorHandler.handle(
    DioException(
      requestOptions: requestOptions,
      response: Response(
        requestOptions: requestOptions,
        statusCode: 429,
        headers: retryAfter == null
            ? Headers()
            : Headers.fromMap({
                'retry-after': [retryAfter],
              }),
        data: {
          'title': 'TooManyRequests',
          'status': 429,
          'detail': 'Do not expose arbitrary server text.',
        },
      ),
      type: DioExceptionType.badResponse,
    ),
    clock: clock,
  );
}
