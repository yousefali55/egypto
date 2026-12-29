import 'dart:async';

import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/auth/otp/persentaion/cubit/otp_cubit.dart';
import 'package:egypto/features/auth/widgets/login_or_register_button.dart';
import 'package:egypto/features/auth/widgets/main_text.dart';
import 'package:egypto/features/auth/widgets/pinput_otp_widget.dart';
import 'package:egypto/features/auth/widgets/sub_main_text.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class OTPEnterScreen extends StatefulWidget {
  const OTPEnterScreen({
    super.key,
    required this.email,
    this.autoResendOnOpen = false,
  });

  final String email;
  final bool autoResendOnOpen;

  @override
  State<OTPEnterScreen> createState() => _OTPEnterScreenState();
}

class _OTPEnterScreenState extends State<OTPEnterScreen> {
  final TextEditingController _otpController = TextEditingController();
  int _countdownRestartKey = 0;
  bool _isOtpExpired = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoResendOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<OtpCubit>().resend();
      });
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<OtpCubit, OtpState>(
          listener: (context, state) {
            if (state is OtpVerified) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.green,
                  content: Text(S.of(context).otpVerificationSuccess),
                ),
              );
              Navigator.of(context).pop(true);
            } else if (state is OtpResent) {
              _otpController.clear();
              setState(() {
                _countdownRestartKey++;
                _isOtpExpired = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.green,
                  content: Text(S.of(context).otpResendSuccess),
                ),
              );
            } else if (state is OtpVerificationFailure) {
              _showError(context, state.exception);
            } else if (state is OtpResendFailure) {
              _showError(context, state.exception);
            }
          },
          builder: (context, state) {
            final isVerifying = state is OtpVerifying;
            final isResending = state is OtpResending;
            final strings = S.of(context);
            return SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 60.h),
                  MainText(text: S.of(context).enterVerficationCode),
                  SizedBox(height: 10.h),
                  SubMainText(text: S.of(context).checkOtp),
                  SizedBox(height: 30.h),
                  Center(child: PinputOtpWidget(controller: _otpController)),
                  SizedBox(height: 18.h),
                  OtpCountdown(
                    key: ValueKey(_countdownRestartKey),
                    isResending: isResending,
                    onResend: context.read<OtpCubit>().resend,
                    onExpired: () => setState(() => _isOtpExpired = true),
                  ),
                  if (_isOtpExpired) ...[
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
                  isVerifying
                      ? SizedBox(
                          height: 60.h,
                          child: Center(
                            child: const EgyptoLoadingIndicator(
                              size: 8,
                              spacing: 4,
                            ),
                          ),
                        )
                      : LoginOrRegisterButton(
                          buttonText: strings.verify,
                          onPressed: _isOtpExpired
                              ? null
                              : () {
                                  if (_isOtpExpired) return;
                                  if (!RegExp(r'^[0-9]{6}$')
                                      .hasMatch(_otpController.text)) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        backgroundColor: AppColors.red,
                                        content: Text(strings.otpCodeRequired),
                                      ),
                                    );
                                    return;
                                  }
                                  context.read<OtpCubit>().submitOtp(
                                    _otpController.text,
                                  );
                                },
                        ),
                ],
              ),
            );
          },
        ),
      ),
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

class OtpCountdown extends StatefulWidget {
  const OtpCountdown({
    super.key,
    required this.isResending,
    required this.onResend,
    this.onExpired,
    this.duration = const Duration(minutes: 5),
  });

  final bool isResending;
  final VoidCallback onResend;
  final VoidCallback? onExpired;
  final Duration duration;

  @override
  State<OtpCountdown> createState() => _OtpCountdownState();
}

class _OtpCountdownState extends State<OtpCountdown>
    with WidgetsBindingObserver {
  Timer? _timer;
  late int _remainingSeconds;
  DateTime? _deadline;
  bool _expiredNotified = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _remainingSeconds = widget.duration.inSeconds;
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant OtpCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _remainingSeconds = widget.duration.inSeconds;
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _expiredNotified = false;
    _deadline = DateTime.now().add(widget.duration);
    if (_remainingSeconds <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final nextRemainingSeconds = _remainingSeconds - 1;
    setState(() {
      _remainingSeconds = nextRemainingSeconds < 0 ? 0 : nextRemainingSeconds;
    });
    if (_remainingSeconds == 0) {
      _timer?.cancel();
      _notifyExpired();
    }
  }

  void _syncWithDeadline() {
    if (!mounted || _deadline == null) return;
    final millisecondsRemaining = _deadline!
        .difference(DateTime.now())
        .inMilliseconds;
    final remainingSeconds = millisecondsRemaining <= 0
        ? 0
        : (millisecondsRemaining + 999) ~/ 1000;
    if (remainingSeconds == _remainingSeconds) return;

    setState(() => _remainingSeconds = remainingSeconds);
    if (remainingSeconds == 0) {
      _timer?.cancel();
      _notifyExpired();
    }
  }

  void _notifyExpired() {
    if (_expiredNotified || widget.onExpired == null) return;
    _expiredNotified = true;
    widget.onExpired!();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _timer?.cancel();
      return;
    }
    if (state == AppLifecycleState.resumed) {
      _syncWithDeadline();
      if (_remainingSeconds > 0) {
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    final expired = _remainingSeconds == 0;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: expired
          ? widget.isResending
                ? SizedBox(
                    key: const ValueKey('resending'),
                    height: 48.h,
                    child: const Center(
                      child: EgyptoLoadingIndicator(size: 8, spacing: 4),
                    ),
                  )
                : TextButton.icon(
                    key: const ValueKey('resend'),
                    onPressed: widget.onResend,
                    icon: Icon(
                      Icons.refresh_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    label: Text(
                      S.of(context).resendCode,
                      style: GoogleFonts.cairo(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
          : Row(
              key: const ValueKey('countdown'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.timer_outlined,
                  size: 18.sp,
                  color: theme.colorScheme.primary,
                ),
                SizedBox(width: 6.w),
                Text(
                  S.of(context).otpResendAvailableIn,
                  style: GoogleFonts.cairo(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 13.sp,
                  ),
                ),
                SizedBox(width: 7.w),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: Text(
                    '$minutes:$seconds',
                    key: ValueKey(_remainingSeconds),
                    style: GoogleFonts.cairo(
                      color: theme.colorScheme.primary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
