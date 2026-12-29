import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/reset_password_cubit.dart';
import 'package:egypto/features/auth/otp/persentaion/otp_screen.dart';
import 'package:egypto/features/auth/widgets/login_or_register_button.dart';
import 'package:egypto/features/auth/widgets/main_text.dart';
import 'package:egypto/features/auth/widgets/pinput_otp_widget.dart';
import 'package:egypto/features/auth/widgets/sub_main_text.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.email});

  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  int _countdownRestartKey = 0;
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _isCodeExpired = false;

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
          listener: (context, state) {
            if (state is ResetPasswordSuccess) {
              Navigator.of(context).pop(true);
            } else if (state is ResetPasswordResent) {
              _otpController.clear();
              setState(() {
                _countdownRestartKey++;
                _isCodeExpired = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.green,
                  content: Text(S.of(context).otpResendSuccess),
                ),
              );
            } else if (state is ResetPasswordFailure) {
              _showError(context, state.exception);
            } else if (state is ResetPasswordResendFailure) {
              _showError(context, state.exception);
            }
          },
          builder: (context, state) {
            final strings = S.of(context);
            final isLoading = state is ResetPasswordLoading;
            final isResending = state is ResetPasswordResending;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 36.h),
                    MainText(text: strings.resetPassword),
                    SizedBox(height: 8.h),
                    SubMainText(text: strings.resetPasswordDescription),
                    SizedBox(height: 32.h),
                    Center(child: PinputOtpWidget(controller: _otpController)),
                    SizedBox(height: 18.h),
                    OtpCountdown(
                      key: ValueKey(_countdownRestartKey),
                      isResending: isResending,
                      onResend: () => context
                          .read<ResetPasswordCubit>()
                          .resendResetCode(widget.email),
                      onExpired: () {
                        setState(() => _isCodeExpired = true);
                        context.read<ResetPasswordCubit>().resendResetCode(
                          widget.email,
                        );
                      },
                    ),
                    if (_isCodeExpired) ...[
                      SizedBox(height: 8.h),
                      Text(
                        strings.otpVerificationTimerExpired,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cairo(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                    SizedBox(height: 30.h),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: !_passwordVisible,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: (value) {
                        if ((value ?? '').isEmpty) {
                          return strings.passwordRequired;
                        }
                        if (value!.length < 8) {
                          return strings.passwordTooShort;
                        }
                        return null;
                      },
                      style: GoogleFonts.cairo(fontSize: 15.sp),
                      decoration: _passwordDecoration(
                        context,
                        label: strings.newPassword,
                        visible: _passwordVisible,
                        onVisibilityChanged: () {
                          setState(() => _passwordVisible = !_passwordVisible);
                        },
                      ),
                    ),
                    SizedBox(height: 18.h),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: !_confirmPasswordVisible,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      onFieldSubmitted: (_) => _submit(context),
                      validator: (value) {
                        if ((value ?? '').isEmpty) {
                          return strings.passwordRequired;
                        }
                        if (value != _passwordController.text) {
                          return strings.passwordMismatch;
                        }
                        return null;
                      },
                      style: GoogleFonts.cairo(fontSize: 15.sp),
                      decoration: _passwordDecoration(
                        context,
                        label: strings.confirmPassword,
                        visible: _confirmPasswordVisible,
                        onVisibilityChanged: () {
                          setState(
                            () => _confirmPasswordVisible =
                                !_confirmPasswordVisible,
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 28.h),
                    if (isLoading)
                      SizedBox(
                        height: 60.h,
                        child: Center(
                          child: const EgyptoLoadingIndicator(
                            size: 8,
                            spacing: 4,
                          ),
                        ),
                      )
                    else
                      LoginOrRegisterButton(
                        buttonText: strings.resetPassword,
                        onPressed: _isCodeExpired
                            ? null
                            : () => _submit(context),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  InputDecoration _passwordDecoration(
    BuildContext context, {
    required String label,
    required bool visible,
    required VoidCallback onVisibilityChanged,
  }) {
    final radius = BorderRadius.circular(15.r);
    final colorScheme = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.cairo(
        color: colorScheme.onSurfaceVariant,
        fontSize: 15.sp,
      ),
      border: OutlineInputBorder(borderRadius: radius),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(width: 2, color: colorScheme.primary),
      ),
      suffixIcon: IconButton(
        onPressed: onVisibilityChanged,
        tooltip: visible
            ? S.of(context).hidePassword
            : S.of(context).showPassword,
        icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (_isCodeExpired) return;
    if (_formKey.currentState?.validate() != true) return;
    if (!RegExp(r'^[0-9]{6}$').hasMatch(_otpController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.red,
          content: Text(S.of(context).otpCodeRequired),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<ResetPasswordCubit>().resetPassword(
      email: widget.email,
      code: _otpController.text,
      newPassword: _passwordController.text,
    );
  }

  void _showError(BuildContext context, AppException exception) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.red,
        content: Text(exception.localizedMessage(context)),
      ),
    );
  }
}
