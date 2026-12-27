part of 'forgot_password_cubit.dart';

sealed class ForgotPasswordState {}

final class ForgotPasswordInitial extends ForgotPasswordState {}

final class ForgotPasswordLoading extends ForgotPasswordState {}

final class ForgotPasswordSent extends ForgotPasswordState {
  ForgotPasswordSent({required this.email});

  final String email;
}

final class ForgotPasswordFailure extends ForgotPasswordState {
  ForgotPasswordFailure(this.exception);

  final AppException exception;
}
