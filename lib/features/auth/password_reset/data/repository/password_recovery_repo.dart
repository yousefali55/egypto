import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/auth/password_reset/data/models/password_recovery_requests.dart';

class PasswordRecoveryRepo {
  const PasswordRecoveryRepo(this.apiService);

  final ApiService apiService;

  Future<void> sendResetCode(ForgotPasswordRequest request) async {
    try {
      await apiService.forgotPassword(request);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<void> resetPassword(ResetPasswordRequest request) async {
    try {
      await apiService.resetPassword(request);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }
}
