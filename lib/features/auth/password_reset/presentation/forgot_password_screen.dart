import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/forgot_password_cubit.dart';
import 'package:egypto/features/auth/password_reset/presentation/cubit/reset_password_cubit.dart';
import 'package:egypto/features/auth/password_reset/presentation/reset_password_screen.dart';
import 'package:egypto/features/auth/widgets/login_or_register_button.dart';
import 'package:egypto/features/auth/widgets/main_text.dart';
import 'package:egypto/features/auth/widgets/sub_main_text.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _otpNavigationStarted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
          listener: (context, state) {
            if (state is ForgotPasswordFailure) {
              _showError(context, state.exception);
            }
          },
          builder: (context, state) {
            final strings = S.of(context);
            final isLoading = state is ForgotPasswordLoading;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 36.h),
                    MainText(text: strings.forgotPasswordTitle),
                    SizedBox(height: 8.h),
                    SubMainText(text: strings.forgotPasswordDescription),
                    SizedBox(height: 32.h),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      onFieldSubmitted: (_) => _sendResetCode(context),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return strings.emailRequired;
                        if (!_isValidEmail(email)) return strings.invalidEmail;
                        return null;
                      },
                      style: GoogleFonts.cairo(fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: strings.email,
                        hintStyle: GoogleFonts.cairo(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 15.sp,
                        ),
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15.r),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15.r),
                          borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15.r),
                          borderSide: BorderSide(
                            width: 2,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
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
                        buttonText: strings.sendResetCode,
                        onPressed: () => _sendResetCode(context),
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

  Future<void> _sendResetCode(BuildContext context) async {
    if (_otpNavigationStarted) return;
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    final cubit = context.read<ForgotPasswordCubit>();
    await cubit.sendResetCode(_emailController.text);
    if (!context.mounted ||
        _otpNavigationStarted ||
        cubit.state is! ForgotPasswordSent) {
      return;
    }

    _otpNavigationStarted = true;
    final email = (cubit.state as ForgotPasswordSent).email;
    final passwordReset = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider(
          create: (_) => getIt<ResetPasswordCubit>(),
          child: ResetPasswordScreen(email: email),
        ),
      ),
    );
    if (!context.mounted) return;
    if (passwordReset == true) {
      Navigator.of(context).pop(true);
    } else {
      _otpNavigationStarted = false;
    }
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);

  void _showError(BuildContext context, AppException exception) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.red,
        content: Text(exception.localizedMessage(context)),
      ),
    );
  }
}
