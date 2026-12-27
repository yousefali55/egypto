part of 'reset_password_cubit.dart';

sealed class ResetPasswordState {}

final class ResetPasswordInitial extends ResetPasswordState {}

final class ResetPasswordLoading extends ResetPasswordState {}

final class ResetPasswordSuccess extends ResetPasswordState {}

final class ResetPasswordResending extends ResetPasswordState {}

final class ResetPasswordResent extends ResetPasswordState {}

final class ResetPasswordFailure extends ResetPasswordState {
  ResetPasswordFailure(this.exception);

  final AppException exception;
}

final class ResetPasswordResendFailure extends ResetPasswordState {
  ResetPasswordResendFailure(this.exception);

  final AppException exception;
}
