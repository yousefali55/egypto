import 'package:bloc/bloc.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/auth/password_reset/data/models/password_recovery_requests.dart';
import 'package:egypto/features/auth/password_reset/data/repository/password_recovery_repo.dart';

part 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this.passwordRecoveryRepo)
    : super(ForgotPasswordInitial());

  final PasswordRecoveryRepo passwordRecoveryRepo;
  bool _requestInFlight = false;

  Future<void> sendResetCode(String email) async {
    if (_requestInFlight) return;

    final normalizedEmail = email.trim();
    if (normalizedEmail.isEmpty) {
      emit(
        ForgotPasswordFailure(
          const AppException(
            errorType: AppErrorType.validation,
            message: 'Email is required.',
          ),
        ),
      );
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      emit(
        ForgotPasswordFailure(
          const AppException(
            errorType: AppErrorType.validation,
            message: 'Enter a valid email address.',
          ),
        ),
      );
      return;
    }

    _requestInFlight = true;
    emit(ForgotPasswordLoading());
    try {
      await passwordRecoveryRepo.sendResetCode(
        ForgotPasswordRequest(email: normalizedEmail),
      );
      emit(ForgotPasswordSent(email: normalizedEmail));
    } on AppException catch (exception) {
      emit(ForgotPasswordFailure(exception));
    } catch (_) {
      emit(
        ForgotPasswordFailure(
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
