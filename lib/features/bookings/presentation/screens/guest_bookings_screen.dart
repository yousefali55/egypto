import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/auth/login/persentation/cubit/login_cubit.dart';
import 'package:egypto/features/auth/login/persentation/login_screen.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/presentation/booking_status_label.dart';
import 'package:egypto/features/bookings/presentation/booking_error_localizer.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/payment_status_label.dart';
import 'package:egypto/features/bookings/presentation/screens/payment_receipt_screen.dart';
import 'package:egypto/features/bookings/presentation/widgets/booking_cover_image.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/presentation/cubit/my_account_cubit.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;

class GuestBookingsScreen extends StatelessWidget {
  const GuestBookingsScreen({super.key, this.profile, this.onProfileChanged});

  final UserProfileModel? profile;
  final ValueChanged<UserProfileModel?>? onProfileChanged;

  @override
  Widget build(BuildContext context) {
    final currentProfile = profile;
    if (currentProfile == null) {
      return _GuestBookingsLoginRequired(onLogin: () => _openLogin(context));
    }
    return BlocProvider(
      create: (_) => getIt<GuestBookingsCubit>()..loadFirstPage(),
      child: _GuestBookingsView(profile: currentProfile),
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
    if (!context.mounted || loggedIn != true) return;
    final accountCubit = getIt<MyAccountCubit>();
    await accountCubit.loadProfile(forceSessionRestore: true);
    final state = accountCubit.state;
    if (state is MyAccountLoaded) {
      onProfileChanged?.call(state.profile);
    }
  }
}

class _GuestBookingsView extends StatelessWidget {
  const _GuestBookingsView({required this.profile});

  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    if (profile.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(strings.guestBookingsTitle)),
        body: Center(child: Text(strings.guestBookingsUnauthorized)),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(strings.guestBookingsTitle)),
      body: SafeArea(
        child: BlocBuilder<GuestBookingsCubit, GuestBookingsState>(
          builder: (context, state) => switch (state) {
            GuestBookingsLoading() => const Center(
              child: EgyptoLoadingScreen(),
            ),
            GuestBookingsFailure(:final error) => _BookingsLoadError(
              message: _errorMessage(context, error),
              onRetry: () => context.read<GuestBookingsCubit>().loadFirstPage(),
            ),
            GuestBookingsLoaded(
              :final page,
              :final isLoadingMore,
              :final loadMoreError,
            ) =>
              page.items.isEmpty
                  ? _GuestBookingsEmptyState()
                  : EgyptoRefreshIndicator(
                      onRefresh: () =>
                          context.read<GuestBookingsCubit>().loadFirstPage(),
                      child: ListView.separated(
                        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 28.h),
                        itemCount:
                            page.items.length +
                            (page.hasNextPage ||
                                    isLoadingMore ||
                                    loadMoreError != null
                                ? 1
                                : 0),
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          if (index < page.items.length) {
                            final booking = page.items[index];
                            return _GuestBookingCard(
                              booking: booking,
                              profile: profile,
                            );
                          }
                          if (loadMoreError != null) {
                            return TextButton.icon(
                              onPressed: () => context
                                  .read<GuestBookingsCubit>()
                                  .loadNextPage(),
                              icon: const Icon(Icons.refresh_rounded),
                              label: Text(strings.retry),
                            );
                          }
                          if (isLoadingMore) {
                            return const Center(
                              child: EgyptoLoadingIndicator(
                                size: 10,
                                spacing: 5,
                              ),
                            );
                          }
                          return Center(
                            child: TextButton.icon(
                              onPressed: () => context
                                  .read<GuestBookingsCubit>()
                                  .loadNextPage(),
                              icon: const Icon(Icons.expand_more_rounded),
                              label: Text(strings.loadMore),
                            ),
                          );
                        },
                      ),
                    ),
          },
        ),
      ),
    );
  }
}

class _GuestBookingsEmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 110.h),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.hotel_outlined,
                size: 82.sp,
                color: theme.colorScheme.primary,
              ),
              SizedBox(height: 22.h),
              Text(
                strings.bookingsEmptyTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                strings.bookingsEmptyDescription,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  height: 1.5,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestBookingCard extends StatelessWidget {
  const _GuestBookingCard({required this.booking, required this.profile});

  final BookingDetails booking;
  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    final canUploadReceipt = isPaymentReceiptUploadEligible(booking);
    final openReceiptScreen = canUploadReceipt
        ? () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider(
                create: (_) =>
                    getIt<BookingDetailsCubit>()
                      ..load(booking.id, fallbackBooking: booking),
                child: PaymentReceiptScreen(booking: booking, profile: profile),
              ),
            ),
          )
        : null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: openReceiptScreen,
        splashColor: theme.colorScheme.primary.withValues(alpha: 0.08),
        highlightColor: theme.colorScheme.primary.withValues(alpha: 0.04),
        child: Padding(
          padding: EdgeInsets.all(18.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (booking.coverImageUrl != null) ...[
                    BookingCoverImage(
                      path: booking.coverImageUrl,
                      width: 72.w,
                      height: 66.h,
                    ),
                    SizedBox(width: 10.w),
                  ],
                  Expanded(
                    child: Text(
                      booking.propertyTitle.isEmpty
                          ? strings.propertyDetailsTitle
                          : booking.propertyTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _StatusChip(status: booking.status),
                ],
              ),
              SizedBox(height: 10.h),
              Text(
                '${strings.checkInDate}: ${_date(context, booking.checkInDate)}',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 4.h),
              Text(
                '${strings.checkOutDate}: ${_date(context, booking.checkOutDate)}',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
              ),
              if (booking.financialSnapshot.grossAmount != null) ...[
                SizedBox(height: 8.h),
                Text(
                  '${strings.grossAmountLabel}: ${_money(context, booking.financialSnapshot.grossAmount!)} ${strings.egp}',
                  style: TextStyle(
                    color: AppColors.darkGlow,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
              if (booking.createdAt != null) ...[
                SizedBox(height: 5.h),
                Text(
                  '${strings.bookingCreatedAt}: ${_date(context, booking.createdAt)}',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12.sp,
                  ),
                ),
              ],
              if (canUploadReceipt && !_isRejectedPayment(booking)) ...[
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 18.sp,
                      color: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        strings.paidUploadReceipt,
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ],
              if (_isRejectedPayment(booking) && canUploadReceipt) ...[
                SizedBox(height: 14.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.paymentRejected,
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        strings.paymentReceiptRejectedResubmitMessage,
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                          height: 1.45,
                        ),
                      ),
                      if (booking.paymentRejectionReason?.trim().isNotEmpty ==
                          true) ...[
                        SizedBox(height: 8.h),
                        Text(
                          '${strings.bookingPaymentRejectionReason}: ${booking.paymentRejectionReason!.trim()}',
                          style: TextStyle(
                            color: theme.colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      SizedBox(height: 12.h),
                      FilledButton.icon(
                        onPressed: openReceiptScreen,
                        icon: const Icon(Icons.receipt_long_rounded),
                        label: Text(strings.paymentReceiptUploadReplacement),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

bool _isRejectedPayment(BookingDetails booking) =>
    booking.paymentReceiptStatus?.trim().toLowerCase() == 'rejected' ||
    booking.paymentRejectionReason?.trim().isNotEmpty == true;

class BookingDetailScreen extends StatelessWidget {
  const BookingDetailScreen({
    super.key,
    required this.bookingId,
    required this.profile,
  });

  final String bookingId;
  final UserProfileModel profile;

  @override
  Widget build(BuildContext context) => profile.isAdmin
      ? Scaffold(
          appBar: AppBar(title: Text(S.of(context).bookingDetailsTitle)),
          body: Center(child: Text(S.of(context).guestBookingsUnauthorized)),
        )
      : BlocProvider(
          create: (_) => getIt<BookingDetailsCubit>()..load(bookingId),
          child: Scaffold(
            appBar: AppBar(title: Text(S.of(context).bookingDetailsTitle)),
            body: SafeArea(
              child: BlocBuilder<BookingDetailsCubit, BookingDetailsState>(
                builder: (context, state) => switch (state) {
                  BookingDetailsLoading() => const EgyptoLoadingScreen(),
                  BookingDetailsFailure(:final error) => _BookingsLoadError(
                    message: _errorMessage(context, error),
                    onRetry: () =>
                        context.read<BookingDetailsCubit>().load(bookingId),
                  ),
                  BookingDetailsLoaded(
                    :final booking,
                    :final disputeSubmitting,
                    :final disputeSubmitted,
                    :final disputeError,
                  ) =>
                    _BookingDetailContent(
                      booking: booking,
                      profile: profile,
                      disputeSubmitting: disputeSubmitting,
                      disputeSubmitted: disputeSubmitted,
                      disputeError: disputeError,
                    ),
                },
              ),
            ),
          ),
        );
}

class _BookingDetailContent extends StatelessWidget {
  const _BookingDetailContent({
    required this.booking,
    required this.profile,
    required this.disputeSubmitting,
    required this.disputeSubmitted,
    required this.disputeError,
  });

  final BookingDetails booking;
  final UserProfileModel profile;
  final bool disputeSubmitting;
  final bool disputeSubmitted;
  final Object? disputeError;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final snapshot = booking.financialSnapshot;
    return ListView(
      padding: EdgeInsets.all(18.r),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (booking.coverImageUrl?.trim().isNotEmpty == true) ...[
                      BookingCoverImage(
                        path: booking.coverImageUrl,
                        width: 72.w,
                        height: 66.h,
                      ),
                      SizedBox(width: 10.w),
                    ],
                    Expanded(
                      child: Text(
                        booking.propertyTitle.isEmpty
                            ? strings.propertyDetailsTitle
                            : booking.propertyTitle,
                        style: TextStyle(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                if (booking.propertyAddress?.isNotEmpty == true) ...[
                  SizedBox(height: 5.h),
                  Text(booking.propertyAddress!),
                ],
                SizedBox(height: 14.h),
                _BookingValueRow(
                  strings.checkInDate,
                  _date(context, booking.checkInDate),
                ),
                _BookingValueRow(
                  strings.checkOutDate,
                  _date(context, booking.checkOutDate),
                ),
                if (snapshot.numberOfNights != null)
                  _BookingValueRow(
                    strings.bookingNightsLabel,
                    snapshot.numberOfNights.toString(),
                  ),
                _BookingValueRow(
                  strings.bookingStatusLabel,
                  _bookingStatus(context, booking.status),
                ),
                if (booking.status?.trim().toLowerCase() == 'rejected' &&
                    booking.rejectionReason?.trim().isNotEmpty == true)
                  _BookingValueRow(
                    strings.bookingRejectionReason,
                    booking.rejectionReason!.trim(),
                  ),
                _BookingValueRow(
                  strings.paymentStatusLabel,
                  paymentStatusLabel(
                    strings,
                    booking.paymentReceiptStatus ?? booking.paymentStatus,
                  ),
                ),
                if (booking.paymentRejectionReason?.trim().isNotEmpty == true)
                  _BookingValueRow(
                    strings.bookingPaymentRejectionReason,
                    booking.paymentRejectionReason!.trim(),
                  ),
                if (booking.createdAt != null)
                  _BookingValueRow(
                    strings.bookingCreatedAt,
                    _date(context, booking.createdAt),
                  ),
                if (booking.decidedAt != null)
                  _BookingValueRow(
                    strings.bookingDecidedAt,
                    _date(context, booking.decidedAt),
                  ),
                if (booking.expiresAt != null)
                  _BookingValueRow(
                    strings.bookingExpiresAt,
                    _dateTime(context, booking.expiresAt!),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Card(
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.financialSnapshotTitle,
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (snapshot.nightlyPrice != null)
                  _BookingValueRow(
                    strings.nightlyPriceLabel,
                    _money(context, snapshot.nightlyPrice!),
                  ),
                if (snapshot.numberOfNights != null)
                  _BookingValueRow(
                    strings.bookingNightsLabel,
                    snapshot.numberOfNights.toString(),
                  ),
                if (snapshot.grossAmount != null)
                  _BookingValueRow(
                    strings.grossAmountLabel,
                    _money(context, snapshot.grossAmount!),
                  ),
                if (snapshot.serviceFee != null)
                  _BookingValueRow(
                    strings.serviceFeeLabel,
                    _money(context, snapshot.serviceFee!),
                  ),
                if (snapshot.hostAmount != null)
                  _BookingValueRow(
                    strings.hostAmountLabel,
                    _money(context, snapshot.hostAmount!),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        if (isPaymentReceiptUploadEligible(booking))
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => BlocProvider.value(
                  value: context.read<BookingDetailsCubit>(),
                  child: PaymentReceiptScreen(
                    booking: booking,
                    profile: profile,
                  ),
                ),
              ),
            ),
            icon: const Icon(Icons.receipt_long_rounded),
            label: Text(S.of(context).completePayment),
          ),
        if (isPaymentReceiptAwaitingReview(booking))
          Text(
            S.of(context).paymentReceiptSubmitted,
            textAlign: TextAlign.center,
          )
        else if (isPaymentWindowExpired(booking))
          Text(S.of(context).paymentExpired, textAlign: TextAlign.center)
        else if (booking.status?.trim().toLowerCase() == 'awaitingpayment' &&
            !isPaymentReceiptUploadEligible(booking))
          Text(
            S.of(context).paymentReceiptNotEligibleError,
            textAlign: TextAlign.center,
          ),
        SizedBox(height: 10.h),
        if (disputeSubmitted)
          ListTile(
            leading: const Icon(Icons.check_circle_outline_rounded),
            title: Text(strings.disputeSubmitted),
          )
        else
          OutlinedButton.icon(
            onPressed: disputeSubmitting
                ? null
                : () => _openDisputeDialog(context, booking.id),
            icon: disputeSubmitting
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.report_problem_outlined),
            label: Text(strings.raiseDispute),
          ),
        if (disputeError != null) ...[
          SizedBox(height: 6.h),
          Text(
            _errorMessage(context, disputeError!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ],
    );
  }
}

class _GuestBookingsLoginRequired extends StatelessWidget {
  const _GuestBookingsLoginRequired({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.guestBookingsTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 110.h),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.event_note_outlined,
                    size: 82.sp,
                    color: theme.colorScheme.primary,
                  ),
                  SizedBox(height: 22.h),
                  Text(
                    strings.bookingsLoginRequiredTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    strings.bookingsLoginRequiredDescription,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  FilledButton.icon(
                    onPressed: onLogin,
                    icon: const Icon(Icons.login_rounded),
                    label: Text(strings.login),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _openDisputeDialog(BuildContext context, String bookingId) async {
  final controller = TextEditingController();
  final reason = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(S.of(dialogContext).disputeDialogTitle),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(
          labelText: S.of(dialogContext).raiseDisputeReason,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(S.of(dialogContext).cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text),
          child: Text(S.of(dialogContext).raiseDispute),
        ),
      ],
    ),
  );
  controller.dispose();
  if (!context.mounted || reason == null) return;
  if (reason.trim().isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.of(context).disputeRequired)));
    return;
  }
  final cubit = context.read<BookingDetailsCubit>();
  final submitted = await cubit.raiseDispute(
    bookingId: bookingId,
    reason: reason,
  );
  if (!context.mounted || submitted) return;
  final state = cubit.state;
  final error = state is BookingDetailsLoaded ? state.disputeError : null;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        error == null
            ? S.of(context).bookingGenericError
            : _errorMessage(context, error),
      ),
    ),
  );
}

class _BookingValueRow extends StatelessWidget {
  const _BookingValueRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 7.h),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final label = _bookingStatus(context, status);
    final color = status?.toLowerCase() == 'rejected'
        ? Theme.of(context).colorScheme.error
        : AppColors.darkGlow;
    return Chip(
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide.none,
      labelStyle: TextStyle(color: color, fontSize: 11.sp),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _BookingsLoadError extends StatelessWidget {
  const _BookingsLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(24.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          SizedBox(height: 12.h),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(S.of(context).retry),
          ),
        ],
      ),
    ),
  );
}

String _date(BuildContext context, DateTime? value) => value == null
    ? S.of(context).notAvailable
    : intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
          .format(value);

String _dateTime(BuildContext context, DateTime value) =>
    intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .add_jm()
        .format(value.toLocal());

String _money(BuildContext context, double value) => intl.NumberFormat(
  '#,##0.##',
  Localizations.localeOf(context).toLanguageTag(),
).format(value);

String _bookingStatus(BuildContext context, String? status) =>
    bookingStatusLabel(S.of(context), status);

String _errorMessage(BuildContext context, Object error) {
  return bookingErrorMessage(context, error);
}
