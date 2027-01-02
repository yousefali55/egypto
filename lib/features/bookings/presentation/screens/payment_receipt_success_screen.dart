import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;

class PaymentReceiptSuccessScreen extends StatelessWidget {
  const PaymentReceiptSuccessScreen({
    super.key,
    required this.booking,
    required this.onOpenBookings,
    this.statusRefreshError,
  });

  final BookingDetails booking;
  final VoidCallback onOpenBookings;
  final Object? statusRefreshError;

  String _formatAmount(BuildContext context, double amount) =>
      intl.NumberFormat(
        '#,##0.00',
        Localizations.localeOf(context).toLanguageTag(),
      ).format(amount);

  String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) return S.of(context).notAvailable;
    return intl.DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    final amount = booking.financialSnapshot.grossAmount;

    return Scaffold(
      appBar: AppBar(title: Text(strings.paymentReceiptLabel)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 32.h),
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(24.r),
                child: Column(
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 68.sp,
                      color: AppColors.darkGlow,
                    ),
                    SizedBox(height: 18.h),
                    Text(
                      strings.paymentReceiptSuccessTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 30.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      strings.paymentReceiptAwaitingReview,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 16.sp,
                        height: 1.45,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (statusRefreshError != null) ...[
              SizedBox(height: 12.h),
              Text(
                strings.paymentReceiptStatusRefreshError,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            SizedBox(height: 14.h),
            Card(
              child: Padding(
                padding: EdgeInsets.all(20.r),
                child: Column(
                  children: [
                    _SuccessValue(
                      label: strings.checkInDate,
                      value: _formatDate(context, booking.checkInDate),
                      emphasize: true,
                    ),
                    SizedBox(height: 14.h),
                    _SuccessValue(
                      label: strings.checkOutDate,
                      value: _formatDate(context, booking.checkOutDate),
                      emphasize: true,
                    ),
                    if (amount != null) ...[
                      SizedBox(height: 18.h),
                      _SuccessValue(
                        label: strings.grossAmountLabel,
                        value:
                            '${_formatAmount(context, amount)} ${strings.egp}',
                        emphasize: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(height: 22.h),
            FilledButton.icon(
              onPressed: onOpenBookings,
              icon: const Icon(Icons.calendar_month_rounded),
              label: Text(strings.paymentReceiptOpenBookings),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15.h),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessValue extends StatelessWidget {
  const _SuccessValue({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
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
            fontSize: emphasize ? 14.sp : null,
          ),
        ),
      ),
      SizedBox(width: 12.w),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: TextStyle(
            fontSize: emphasize ? 15.sp : null,
            fontWeight: emphasize ? FontWeight.w700 : null,
          ),
        ),
      ),
    ],
  );
}
