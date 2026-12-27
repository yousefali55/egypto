import 'package:bloc/bloc.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/auth/password_reset/data/models/password_recovery_requests.dart';
import 'package:egypto/features/auth/password_reset/data/repository/password_recovery_repo.dart';

part 'reset_password_state.dart';

class ResetPasswordCubit extends Cubit<ResetPasswordState> {
  ResetPasswordCubit(this.passwordRecoveryRepo) : super(ResetPasswordInitial());

  final PasswordRecoveryRepo passwordRecoveryRepo;
  bool _requestInFlight = false;
  bool _completed = false;

  Future<void> resendResetCode(String email) async {
    if (_requestInFlight || _completed) return;

    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) {
      emit(
        ResetPasswordResendFailure(
          const AppException(
            errorType: AppErrorType.validation,
            message: 'Email is required.',
          ),
        ),
      );
      return;
    }

    _requestInFlight = true;
    emit(ResetPasswordResending());
    try {
      await passwordRecoveryRepo.sendResetCode(
        ForgotPasswordRequest(email: normalizedEmail),
      );
      emit(ResetPasswordResent());
    } on AppException catch (exception) {
      emit(ResetPasswordResendFailure(exception));
    } catch (_) {
      emit(
        ResetPasswordResendFailure(
          const AppException(
            errorType: AppErrorType.unknown,
            message: 'Something went wrong. Please try again.',
          ),
        ),
      );
    } finally {
      _requestInFlight = false;
    }
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    if (_requestInFlight || _completed) return;

    _requestInFlight = true;
    emit(ResetPasswordLoading());
    try {
      await passwordRecoveryRepo.resetPassword(
        ResetPasswordRequest(
          email: email,
          code: code,
          newPassword: newPassword,
        ),
      );
      _completed = true;
      emit(ResetPasswordSuccess());
    } on AppException catch (exception) {
      emit(ResetPasswordFailure(exception));
    } catch (_) {
      emit(
        ResetPasswordFailure(
          const AppException(
            errorType: AppErrorType.unknown,
            message: 'Something went wrong. Please try again.',
          ),
        ),
      );
    } finally {
      _requestInFlight = false;
    }
  }
}
