import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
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
}
