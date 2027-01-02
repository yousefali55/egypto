import 'dart:async';

import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/navigation/app_route_observer.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/screens/payment_receipt_screen.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;
import 'package:url_launcher/url_launcher.dart';

typedef ExternalPaymentLauncher = Future<bool> Function(Uri uri);

class BookingPaymentScreen extends StatefulWidget {
  const BookingPaymentScreen({
    super.key,
    required this.booking,
    required this.profile,
    this.externalPaymentLauncher,
  });

  final BookingDetails booking;
  final UserProfileModel? profile;
  final ExternalPaymentLauncher? externalPaymentLauncher;

  @override
  State<BookingPaymentScreen> createState() => _BookingPaymentScreenState();
}

class _BookingPaymentScreenState extends State<BookingPaymentScreen>
    with WidgetsBindingObserver, RouteAware {
  Timer? _countdownTimer;
  PageRoute<dynamic>? _subscribedRoute;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startCountdown();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute<dynamic> && route != _subscribedRoute) {
      if (_subscribedRoute != null) appRouteObserver.unsubscribe(this);
      appRouteObserver.subscribe(this, route);
      _subscribedRoute = route;
    }
  }

  @override
  void didPushNext() => _countdownTimer?.cancel();

  @override
  void didPopNext() {
    _now = DateTime.now();
    _startCountdown();
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _now = DateTime.now();
      _startCountdown();
      if (mounted) setState(() {});
    } else {
      _countdownTimer?.cancel();
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    final deadline = widget.booking.expiresAt;
    if (deadline == null || !DateTime.now().isBefore(deadline)) return;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      if (_isExpired) _countdownTimer?.cancel();
    });
  }

  bool get _isExpired {
    final deadline = widget.booking.expiresAt;
    return deadline != null && !_now.isBefore(deadline);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    _countdownTimer?.cancel();
    super.dispose();
  }

  Future<void> _openInstaPay() async {
    final strings = S.of(context);
    final uri = _validPaymentUri;
    if (uri == null) {
      _showMessage(strings.paymentLinkUnavailable);
      return;
    }
    try {
      final launcher =
          widget.externalPaymentLauncher ??
          (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
      final launched = await launcher(uri);
      if (!mounted || launched) return;
      _showMessage(strings.paymentLinkOpenError);
    } on Object {
      if (mounted) _showMessage(strings.paymentLinkOpenError);
    }
  }

  Uri? get _validPaymentUri {
    for (final value in [
      widget.booking.qrCodeUrl,
      widget.booking.instapayUsername,
    ]) {
      final uri = Uri.tryParse(value?.trim() ?? '');
      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.hasAuthority &&
          uri.host.isNotEmpty) {
        return uri;
      }
    }
    return null;
  }

  Future<void> _openReceiptStep() async {
    if (_isExpired) {
      _showMessage(S.of(context).paymentExpired);
      return;
    }
    final booking = widget.booking;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              getIt<BookingDetailsCubit>()
                ..load(booking.id, fallbackBooking: booking),
          child: PaymentReceiptScreen(
            booking: booking,
            profile: widget.profile,
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatAmount(double amount) => intl.NumberFormat(
    '#,##0.00',
    Localizations.localeOf(context).toLanguageTag(),
  ).format(amount);

  String _formatDate(DateTime? date) {
    if (date == null) return S.of(context).notAvailable;
    return intl.DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date.toLocal());
  }

  String _formatRemaining(Duration remaining) {
    final seconds = remaining.inSeconds.clamp(0, 1 << 31);
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final rest = seconds % 60;
    final duration = hours > 0
        ? '${hours.toString().padLeft(2, '0')}:'
              '${minutes.toString().padLeft(2, '0')}:'
              '${rest.toString().padLeft(2, '0')}'
        : '${minutes.toString().padLeft(2, '0')}:'
              '${rest.toString().padLeft(2, '0')}';
    return duration;
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    final deadline = widget.booking.expiresAt;
    final remaining = deadline == null
        ? null
        : deadline.difference(_now).isNegative
        ? Duration.zero
        : deadline.difference(_now);
    final paymentUrlAvailable = _validPaymentUri != null;
    final amount = widget.booking.financialSnapshot.grossAmount;

    return Scaffold(
      appBar: AppBar(title: Text(strings.paymentInstructionsTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 30.h),
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: theme.colorScheme.primary,
                      size: 48.sp,
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      strings.bookingCreatedMessage,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      strings.paymentRequiredThroughInstapay,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (amount != null) ...[
                      SizedBox(height: 22.h),
                      Text(
                        strings.grossAmountLabel,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        '${_formatAmount(amount)} ${strings.egp}',
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.darkGlow,
                          fontSize: 25.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 14.h),
            Card(
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  children: [
                    _BookingPaymentValue(
                      label: strings.checkInDate,
                      value: _formatDate(widget.booking.checkInDate),
                    ),
                    const Divider(height: 20),
                    _BookingPaymentValue(
                      label: strings.checkOutDate,
                      value: _formatDate(widget.booking.checkOutDate),
                    ),
                    if (remaining != null) ...[
                      const Divider(height: 20),
                      _BookingPaymentValue(
                        label: _isExpired
                            ? strings.paymentExpired
                            : strings.paymentTimeRemaining,
                        value: _isExpired
                            ? strings.paymentExpired
                            : _formatRemaining(remaining),
                        ltr: true,
                        emphasize: _isExpired,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 18.h),
            FilledButton.icon(
              onPressed: _isExpired || !paymentUrlAvailable
                  ? null
                  : _openInstaPay,
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(strings.payWithInstapay),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15.h),
              ),
            ),
            if (!paymentUrlAvailable) ...[
              SizedBox(height: 8.h),
              Text(
                strings.paymentLinkUnavailable,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            SizedBox(height: 10.h),
            OutlinedButton.icon(
              onPressed: _isExpired ? null : _openReceiptStep,
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(strings.paidUploadReceipt),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14.h),
              ),
            ),
            SizedBox(height: 10.h),
            Text(
              strings.externalPaymentDoesNotConfirm,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingPaymentValue extends StatelessWidget {
  const _BookingPaymentValue({
    required this.label,
    required this.value,
    this.ltr = false,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool ltr;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      SizedBox(width: 12.w),
      Flexible(
        child: Directionality(
          textDirection: ltr ? TextDirection.ltr : Directionality.of(context),
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: emphasize ? Theme.of(context).colorScheme.error : null,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );
}
