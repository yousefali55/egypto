import 'package:bloc/bloc.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';

sealed class ChangePasswordState {}

final class ChangePasswordInitial extends ChangePasswordState {}

final class ChangePasswordLoading extends ChangePasswordState {}

final class ChangePasswordSuccess extends ChangePasswordState {}

final class ChangePasswordFailure extends ChangePasswordState {
  ChangePasswordFailure(this.exception);

  final AppException exception;
}

class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit(this._repository) : super(ChangePasswordInitial());

  final MyAccountRepo _repository;
  bool _requestInFlight = false;

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_requestInFlight) return;

    _requestInFlight = true;
    emit(ChangePasswordLoading());
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(ChangePasswordSuccess());
    } on AppException catch (exception) {
      emit(ChangePasswordFailure(exception));
    } catch (_) {
      emit(
        ChangePasswordFailure(
          const AppException(
            errorType: AppErrorType.unknown,
            message: 'Password change failed.',
          ),
        ),
      );
    } finally {
      _requestInFlight = false;
    }
  }
}
