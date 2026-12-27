import 'package:bloc/bloc.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/my_account/data/repository/my_account_repo.dart';
import 'package:egypto/features/my_account/presentation/phone_number/egyptian_phone_number.dart';

sealed class EditPhoneState {}

final class EditPhoneInitial extends EditPhoneState {}

final class EditPhoneLoading extends EditPhoneState {}

final class EditPhoneSuccess extends EditPhoneState {
  EditPhoneSuccess(this.phone);

  final String phone;
}

final class EditPhoneFailure extends EditPhoneState {
  EditPhoneFailure(this.exception);

  final AppException exception;
  AppErrorType get errorType => exception.errorType;
}

class EditPhoneCubit extends Cubit<EditPhoneState> {
  EditPhoneCubit(this._repository) : super(EditPhoneInitial());

  final MyAccountRepo _repository;

  Future<void> savePhone(String input) async {
    if (state is EditPhoneLoading) return;

    final phone = normalizeEgyptianMobileNumber(input);
    if (phone == null) {
      emit(
        EditPhoneFailure(
          const AppException(
            errorType: AppErrorType.validation,
            message: 'Invalid phone number.',
            code: AppErrorCode.invalidPhoneNumber,
          ),
        ),
      );
      return;
    }

    emit(EditPhoneLoading());
    try {
      final confirmedPhone = await _repository.updatePhone(phone);
      if (!isClosed) emit(EditPhoneSuccess(confirmedPhone ?? phone));
    } on AppException catch (exception) {
      if (!isClosed) emit(EditPhoneFailure(exception));
    } catch (_) {
      if (!isClosed) {
        emit(
          EditPhoneFailure(
            const AppException(
              errorType: AppErrorType.unknown,
              message: 'Could not update phone.',
              code: AppErrorCode.unknown,
            ),
          ),
        );
      }
    }
  }
}
