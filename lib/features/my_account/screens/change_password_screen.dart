import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/my_account/presentation/cubit/change_password_cubit.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _currentVisible = false;
  bool _newVisible = false;
  bool _confirmVisible = false;
  bool _allowPopAfterSuccess = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final colors = Theme.of(context).colorScheme;

    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listener: (context, state) {
        if (state is ChangePasswordSuccess) {
          _currentPasswordController.clear();
          _newPasswordController.clear();
          _confirmPasswordController.clear();
          setState(() => _allowPopAfterSuccess = true);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).pop(true);
          });
        } else if (state is ChangePasswordFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                backgroundColor: AppColors.red,
                content: Text(state.exception.localizedMessage(context)),
              ),
            );
        }
      },
      builder: (context, state) {
        final isLoading = state is ChangePasswordLoading;
        return PopScope(
          canPop: !isLoading || _allowPopAfterSuccess,
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Scaffold(
              appBar: AppBar(title: Text(strings.changePassword)),
              body: EgyptoLoadingOverlay(
                isLoading: isLoading,
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      20.w,
                      12.h,
                      20.w,
                      24.h,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            strings.changePasswordDescription,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 14.sp,
                              height: 1.6,
                            ),
                          ),
                          SizedBox(height: 28.h),
                          TextFormField(
                            controller: _currentPasswordController,
                            obscureText: !_currentVisible,
                            enabled: !isLoading,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.password],
                            decoration: _passwordDecoration(
                              context,
                              label: strings.currentPassword,
                              visible: _currentVisible,
                              onVisibilityChanged: () => setState(
                                () => _currentVisible = !_currentVisible,
                              ),
                            ),
                            validator: (value) => (value ?? '').isEmpty
                                ? strings.passwordRequired
                                : null,
                          ),
                          SizedBox(height: 18.h),
                          TextFormField(
                            controller: _newPasswordController,
                            obscureText: !_newVisible,
                            enabled: !isLoading,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            decoration: _passwordDecoration(
                              context,
                              label: strings.newPassword,
                              visible: _newVisible,
                              onVisibilityChanged: () =>
                                  setState(() => _newVisible = !_newVisible),
                            ),
                            validator: (value) {
                              final password = value ?? '';
                              if (password.isEmpty) {
                                return strings.passwordRequired;
                              }
                              if (password.length < 8) {
                                return strings.passwordTooShort;
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 18.h),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: !_confirmVisible,
                            enabled: !isLoading,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            onFieldSubmitted: (_) => _submit(context),
                            decoration: _passwordDecoration(
                              context,
                              label: strings.confirmNewPassword,
                              visible: _confirmVisible,
                              onVisibilityChanged: () => setState(
                                () => _confirmVisible = !_confirmVisible,
                              ),
                            ),
                            validator: (value) {
                              if ((value ?? '').isEmpty) {
                                return strings.passwordRequired;
                              }
                              if (value != _newPasswordController.text) {
                                return strings.passwordMismatch;
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 28.h),
                          FilledButton(
                            onPressed: isLoading
                                ? null
                                : () => _submit(context),
                            style: FilledButton.styleFrom(
                              minimumSize: Size.fromHeight(52.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                            ),
                            child: Text(strings.changePassword),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _passwordDecoration(
    BuildContext context, {
    required String label,
    required bool visible,
    required VoidCallback onVisibilityChanged,
  }) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(16.r);
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: radius),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: colors.primary, width: 1.5),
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
    if (_formKey.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    context.read<ChangePasswordCubit>().changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );
  }
}
