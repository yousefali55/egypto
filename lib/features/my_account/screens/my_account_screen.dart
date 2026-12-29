import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/auth/login/persentation/cubit/login_cubit.dart';
import 'package:egypto/features/auth/login/persentation/login_screen.dart';
import 'package:egypto/features/auth/register/persentation/cubit/register_cubit.dart';
import 'package:egypto/features/auth/register/persentation/register_screen.dart';
import 'package:egypto/features/auth/widgets/login_or_register_button.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/data/models/identity_verification_status_response.dart';
import 'package:egypto/features/my_account/presentation/cubit/my_account_cubit.dart';
import 'package:egypto/features/my_account/presentation/cubit/change_password_cubit.dart';
import 'package:egypto/features/my_account/presentation/phone_number/edit_phone_cubit.dart';
import 'package:egypto/features/my_account/screens/edit_phone_number_screen.dart';
import 'package:egypto/features/my_account/screens/change_password_screen.dart';
import 'package:egypto/features/my_account/presentation/identity_verification/identity_verification_cubit.dart';
import 'package:egypto/features/my_account/screens/identity_verification_screen.dart';
import 'package:egypto/features/host_properties/screens/host_properties_screen.dart';
import 'package:egypto/features/bookings/presentation/screens/guest_bookings_screen.dart';
import 'package:egypto/features/bookings/presentation/screens/host_bookings_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const _accountBlue = AppColors.darkGlow;

class MyAccountScreen extends StatefulWidget {
  const MyAccountScreen({
    super.key,
    this.isActive = true,
    this.onProfileChanged,
    this.adminMode = false,
  });

  final bool isActive;
  final ValueChanged<UserProfileModel?>? onProfileChanged;
  final bool adminMode;

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen> {
  late final MyAccountCubit _cubit;
  bool _hasLoaded = false;

  @override
  void initState() {
    super.initState();
    _cubit = getIt<MyAccountCubit>();
    _cubit.restoreSession();
    _loadProfile();
  }

  @override
  void didUpdateWidget(covariant MyAccountScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      if (!_hasLoaded || _cubit.state is MyAccountUnauthenticated) {
        _hasLoaded = true;
        _cubit.loadProfile(
          forceSessionRestore: _cubit.state is MyAccountUnauthenticated,
        );
      }
    }
  }

  void _loadProfile() {
    _hasLoaded = true;
    _cubit.loadProfile();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<MyAccountCubit, MyAccountState>(
        listener: (context, state) {
          if (state is MyAccountLoaded) {
            widget.onProfileChanged?.call(state.profile);
          } else if (state is MyAccountUnauthenticated ||
              state is MyAccountFailure) {
            widget.onProfileChanged?.call(null);
          }
        },
        child: BlocBuilder<MyAccountCubit, MyAccountState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: SafeArea(
                child: switch (state) {
                  MyAccountUnauthenticated() => _GuestAccountView(
                    onLogin: () => _openLogin(context),
                    onRegister: () => _openRegister(context),
                  ),
                  MyAccountSessionRestored() ||
                  MyAccountLoading() => const _AccountLoadingView(),
                  MyAccountLoaded(:final profile, :final isDeletingAccount) =>
                    _AuthenticatedAccountView(
                      profile: profile,
                      adminMode: widget.adminMode,
                      isDeletingAccount: isDeletingAccount,
                      onLogout: _confirmLogout,
                      onDeleteAccount: _confirmDeleteAccount,
                      onEditPhone: () => _editPhoneNumber(profile.phone),
                      onEditInstapayIdentifier: () =>
                          _editInstapayIdentifier(profile.instapayIdentifier),
                      onChangePassword: () => _openChangePassword(),
                      onIdentityVerification: _openIdentityVerification,
                      onRefresh: _refreshProfile,
                      onHostProperties: _openHostProperties,
                      onBecomeHost: _confirmBecomeHost,
                    ),
                  MyAccountFailure(:final message, :final exception) =>
                    _AccountErrorView(
                      message: message,
                      exception: exception,
                      onRetry: _loadProfile,
                    ),
                  MyAccountInitial() => const _AccountLoadingView(),
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openLogin(BuildContext context) async {
    final loggedIn = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider(
          create: (_) => getIt<LoginCubit>(),
          child: const LoginScreen(),
        ),
      ),
    );
    if (!mounted || !context.mounted) return;
    if (loggedIn == true) {
      await _cubit.loadProfile(forceSessionRestore: true);
    }
  }

  Future<void> _openRegister(BuildContext context) async {
    final emailVerified = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider(
          create: (_) => getIt<RegisterCubit>(),
          child: const RegisterScreen(),
        ),
      ),
    );
    if (!mounted || !context.mounted) return;
    if (emailVerified == true) {
      await _openLogin(context);
    }
  }

  Future<void> _editPhoneNumber(String? currentPhone) async {
    final updatedPhone = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => BlocProvider(
          create: (_) => getIt<EditPhoneCubit>(),
          child: EditPhoneNumberScreen(currentPhone: currentPhone),
        ),
      ),
    );
    if (!mounted || updatedPhone == null) return;

    _cubit.applyPhoneNumber(updatedPhone);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context).phoneUpdateSuccess)));
  }

  Future<void> _editInstapayIdentifier(String? currentIdentifier) async {
    final controller = TextEditingController(text: currentIdentifier ?? '');
    final identifier = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(dialogContext).updateInstapayIdentifier),
        content: TextField(
          controller: controller,
          autofocus: true,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: S.of(dialogContext).instapayIdentifierLabel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(S.of(dialogContext).cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: Text(S.of(dialogContext).save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || identifier == null) return;
    try {
      await _cubit.updateInstapayIdentifier(identifier);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).instapayIdentifierSaved)),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.of(context).profileRefreshError)),
      );
    }
  }

  Future<void> _openChangePassword() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider(
          create: (_) => getIt<ChangePasswordCubit>(),
          child: const ChangePasswordScreen(),
        ),
      ),
    );
    if (!mounted || changed != true) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(S.of(context).changePasswordSuccess)),
      );
  }

  Future<void> _openIdentityVerification() async {
    final submitted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider(
          create: (_) => getIt<IdentityVerificationCubit>(),
          child: const IdentityVerificationScreen(),
        ),
      ),
    );
    if (!mounted || submitted != true) return;
    await _cubit.loadProfile();
  }

  Future<void> _refreshProfile() async {
    final refreshed = await _cubit.refreshProfile();
    if (!mounted || refreshed) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(S.of(context).profileRefreshError)),
      );
  }

  Future<void> _openHostProperties() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(builder: (_) => const HostPropertiesScreen()),
  );

  Future<void> _confirmBecomeHost() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(dialogContext).becomeHostTitle),
        content: Text(S.of(dialogContext).becomeHostConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(S.of(dialogContext).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(S.of(dialogContext).becomeHost),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final activated = await _cubit.activateHost();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            activated
                ? S.of(context).hostActivationSuccess
                : S.of(context).hostActivationFailure,
          ),
        ),
      );
  }

  Future<void> _confirmLogout() async {
    if (_cubit.state case MyAccountLoaded(isDeletingAccount: true)) return;
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(dialogContext).logout),
        content: Text(S.of(dialogContext).logoutConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(S.of(dialogContext).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: _accountBlue),
            child: Text(S.of(dialogContext).logout),
          ),
        ],
      ),
    );
    if (shouldLogout != true || !mounted) return;

    try {
      await _cubit.logout();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.of(context).logoutFailed)));
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final continueDeletion = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(dialogContext).deleteAccount),
        content: Text(S.of(dialogContext).deleteAccountConfirmationMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(S.of(dialogContext).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(S.of(dialogContext).confirm),
          ),
        ],
      ),
    );
    if (continueDeletion != true || !mounted) return;

    final finalConfirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(S.of(dialogContext).deleteAccountFinalConfirmationTitle),
        content: Text(
          S.of(dialogContext).deleteAccountFinalConfirmationMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(S.of(dialogContext).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            child: Text(S.of(dialogContext).deleteAccount),
          ),
        ],
      ),
    );
    if (finalConfirmation != true || !mounted) return;

    try {
      await _cubit.deleteAccount();
    } on AppException catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(exception.localizedMessage(context))),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(S.of(context).deleteAccountFailure)),
        );
    }
  }
}

class _GuestAccountView extends StatelessWidget {
  const _GuestAccountView({required this.onLogin, required this.onRegister});

  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24.w, 22.h, 24.w, 126.h),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              S.of(context).MyAccount,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 23.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 10.h),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(28.r),
            ),
            child: Image.asset(
              'assets/images/register_image.png',
              height: 270.h,
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            S.of(context).accountWaiting,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 25.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            S.of(context).accountWelcomeText,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 15.sp,
              height: 1.7,
            ),
          ),
          SizedBox(height: 26.h),
          LoginOrRegisterButton(
            onPressed: onLogin,
            buttonText: S.of(context).login,
          ),
          // SizedBox(
          //   width: double.infinity,
          //   height: 54.h,
          //   child: FilledButton(
          //     onPressed: onLogin,
          //     style: FilledButton.styleFrom(
          //       backgroundColor: _accountBlue,
          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.circular(16.r),
          //       ),
          //     ),
          //     child: Text(
          //       'تسجيل الدخول',
          //       style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
          //     ),
          //   ),
          // ),
          SizedBox(height: 13.h),
          TextButton(
            onPressed: onRegister,
            child: Text(
              S.of(context).createAccount,
              style: TextStyle(
                color: AppColors.darkGlow,
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthenticatedAccountView extends StatelessWidget {
  const _AuthenticatedAccountView({
    required this.profile,
    required this.adminMode,
    required this.isDeletingAccount,
    required this.onLogout,
    required this.onDeleteAccount,
    required this.onEditPhone,
    required this.onEditInstapayIdentifier,
    required this.onChangePassword,
    required this.onIdentityVerification,
    required this.onRefresh,
    required this.onHostProperties,
    required this.onBecomeHost,
  });

  final UserProfileModel profile;
  final bool adminMode;
  final bool isDeletingAccount;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;
  final VoidCallback onEditPhone;
  final VoidCallback onEditInstapayIdentifier;
  final VoidCallback onChangePassword;
  final VoidCallback onIdentityVerification;
  final Future<void> Function() onRefresh;
  final VoidCallback onHostProperties;
  final VoidCallback onBecomeHost;

  @override
  Widget build(BuildContext context) {
    final fullName = profile.fullName.isEmpty
        ? S.of(context).MyAccount
        : profile.fullName;
    final accountType = profile.isAdmin
        ? S.of(context).adminRole
        : profile.isHost
        ? S.of(context).host
        : S.of(context).guest;
    final identityStatus = _identityStatusLabel(
      context,
      profile.identityVerificationStatus,
    );

    return EgyptoRefreshIndicator(
      onRefresh: onRefresh,
      semanticsLabel: S.of(context).refreshProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 126.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              S.of(context).MyAccount,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 23.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 22.h),
            Container(
              padding: EdgeInsets.all(18.r),
              decoration: _surfaceDecoration(context),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32.r,
                    backgroundColor: Theme.of(context).colorScheme.primary
                        .withValues(alpha: 0.1),
                    child: Text(
                      _initials(fullName),
                      style: TextStyle(
                        color: _accountBlue,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (IdentityVerificationStatus.parse(
                                  profile.identityVerificationStatus,
                                ) ==
                                IdentityVerificationStatus.verified)
                              Padding(
                                padding: EdgeInsetsDirectional.only(start: 5.w),
                                child: Icon(
                                  Icons.verified_rounded,
                                  color: _accountBlue,
                                  size: 18.sp,
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          profile.email,
                          textDirection: TextDirection.ltr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.greyText,
                            fontSize: 13.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            accountType,
                            style: TextStyle(
                              color: _accountBlue,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              S.of(context).personalInfo,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 11.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              decoration: _surfaceDecoration(context),
              child: Column(
                children: [
                  _AccountInfoTile(
                    icon: Icons.person_outline_rounded,
                    label: S.of(context).fullName,
                    value: fullName,
                  ),
                  _accountDivider(context),
                  _AccountInfoTile(
                    icon: Icons.mail_outline_rounded,
                    label: S.of(context).email,
                    value: profile.email,
                    valueDirection: TextDirection.ltr,
                  ),
                  _accountDivider(context),
                  _AccountInfoTile(
                    icon: Icons.phone_outlined,
                    label: S.of(context).phone,
                    value: profile.phone?.trim().isNotEmpty == true
                        ? profile.phone!.trim()
                        : S.of(context).addPhoneNumber,
                    valueDirection: TextDirection.ltr,
                    onTap: onEditPhone,
                    trailing: Icon(
                      Icons.edit_outlined,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 18.sp,
                    ),
                  ),
                  _accountDivider(context),
                  if (profile.isHost && !adminMode) ...[
                    _AccountInfoTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: S.of(context).instapayIdentifierLabel,
                      value:
                          profile.instapayIdentifier?.trim().isNotEmpty == true
                          ? profile.instapayIdentifier!.trim()
                          : S.of(context).notAvailable,
                      valueDirection: TextDirection.ltr,
                      onTap: onEditInstapayIdentifier,
                      trailing: Icon(
                        Icons.edit_outlined,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 18.sp,
                      ),
                    ),
                    _accountDivider(context),
                  ],
                  _AccountInfoTile(
                    icon: Icons.badge_outlined,
                    label: S.of(context).accountType,
                    value: accountType,
                  ),
                  _accountDivider(context),
                  _AccountInfoTile(
                    icon: Icons.verified_user_outlined,
                    label: S.of(context).identityVerification,
                    value: identityStatus,
                    onTap: onIdentityVerification,
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 20.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            if (!adminMode) ...[
              _AccountActionTile(
                icon: Icons.lock_outline_rounded,
                label: S.of(context).changePassword,
                onTap: onChangePassword,
              ),
              SizedBox(height: 12.h),
            ],
            if (!adminMode && profile.isHost) ...[
              _AccountActionTile(
                icon: Icons.event_note_outlined,
                label: S.of(context).hostBookingsTitle,
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => HostBookingsScreen(profile: profile),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              _AccountActionTile(
                icon: Icons.home_work_outlined,
                label: S.of(context).hostPropertiesTitle,
                onTap: onHostProperties,
              ),
              SizedBox(height: 12.h),
              _AccountActionTile(
                icon: Icons.bookmark_border_rounded,
                label: S.of(context).guestBookingsTitle,
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => GuestBookingsScreen(profile: profile),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
            ] else if (!adminMode) ...[
              _AccountActionTile(
                icon: Icons.home_work_outlined,
                label: S.of(context).becomeHost,
                onTap: onBecomeHost,
                isLoading: context.select<MyAccountCubit, bool>(
                  (cubit) =>
                      cubit.state is MyAccountLoaded &&
                      (cubit.state as MyAccountLoaded).isActivatingHost,
                ),
              ),
              SizedBox(height: 12.h),
            ],
            _AccountActionTile(
              icon: Icons.delete_forever_outlined,
              label: S.of(context).deleteAccount,
              isDestructive: true,
              isLoading: isDeletingAccount,
              onTap: onDeleteAccount,
            ),
            SizedBox(height: 12.h),
            _AccountActionTile(
              icon: Icons.logout_rounded,
              label: S.of(context).logout,
              isDestructive: true,
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountErrorView extends StatelessWidget {
  const _AccountErrorView({
    required this.message,
    required this.onRetry,
    this.exception,
  });

  final String message;
  final AppException? exception;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(28.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: 52.sp,
            ),
            SizedBox(height: 16.h),
            Text(
              exception?.localizedMessage(context) ?? message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 16.sp,
              ),
            ),
            SizedBox(height: 16.h),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(S.of(context).retry),
              style: FilledButton.styleFrom(backgroundColor: _accountBlue),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountLoadingView extends StatelessWidget {
  const _AccountLoadingView();

  @override
  Widget build(BuildContext context) {
    return const EgyptoLoadingScreen();
  }
}

class _AccountInfoTile extends StatelessWidget {
  const _AccountInfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueDirection = TextDirection.rtl,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final TextDirection valueDirection;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 13.h),
          child: Row(
            children: [
              Icon(icon, color: _accountBlue, size: 20.sp),
              SizedBox(width: 11.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: AppColors.greyText,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      value,
                      textDirection: valueDirection,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[SizedBox(width: 10.w), trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountActionTile extends StatelessWidget {
  const _AccountActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
    this.isLoading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? const Color(0xFFD64C4C) : _accountBlue;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(16.r),
        onTap: isLoading ? null : onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Row(
            children: [
              if (isLoading)
                SizedBox(
                  width: 21.sp,
                  height: 21.sp,
                  child: const EgyptoLoadingIndicator(size: 5, spacing: 1),
                )
              else
                Icon(icon, color: color, size: 21.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_left_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 21.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _surfaceDecoration(BuildContext context) => BoxDecoration(
  color: Theme.of(context).colorScheme.surface,
  borderRadius: BorderRadius.circular(18.r),
  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
);

Widget _accountDivider(BuildContext context) =>
    Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant);

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length > 1) return '${parts.first[0]}${parts.last[0]}';
  return parts.first.isEmpty ? 'ح' : parts.first[0];
}

String _identityStatusLabel(BuildContext context, String? status) {
  final strings = S.of(context);
  return switch (IdentityVerificationStatus.parse(status)) {
    IdentityVerificationStatus.notSubmitted => strings.identityNotSubmitted,
    IdentityVerificationStatus.pending => strings.identityPending,
    IdentityVerificationStatus.verified => strings.identityVerified,
    IdentityVerificationStatus.rejected => strings.identityRejected,
    null => strings.identityUnknown,
  };
}
