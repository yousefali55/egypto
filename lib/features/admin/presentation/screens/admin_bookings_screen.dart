import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/admin/data/models/admin_booking.dart';
import 'package:egypto/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:egypto/features/bookings/presentation/booking_status_label.dart';
import 'package:egypto/features/bookings/presentation/payment_status_label.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AdminCubit>().loadAdminBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.adminBookingsTitle),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: () => context.read<AdminCubit>().loadAdminBookings(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AdminCubit, AdminState>(
          builder: (context, state) {
            final page = state.bookingsPage;
            if (state.bookingsLoading && page == null) {
              return const Center(child: EgyptoLoadingScreen());
            }
            if (state.bookingsError != null && page == null) {
              return _AdminBookingsError(
                onRetry: () => context.read<AdminCubit>().loadAdminBookings(),
              );
            }
            if (page == null || page.items.isEmpty) {
              return _AdminBookingsEmpty(
                onRefresh: () => context.read<AdminCubit>().loadAdminBookings(),
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AdminCubit>().loadAdminBookings(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 100.h),
                children: [
                  if (state.bookingsError != null)
                    _InlineError(
                      onRetry: () =>
                          context.read<AdminCubit>().loadAdminBookings(),
                    ),
                  if (state.bookingsLoading) const LinearProgressIndicator(),
                  for (final booking in page.items)
                    _AdminBookingCard(
                      booking: booking,
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => BlocProvider.value(
                            value: context.read<AdminCubit>(),
                            child: AdminBookingDetailsScreen(
                              bookingId: booking.id,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (page.hasNextPage)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: FilledButton(
                        onPressed: state.bookingsLoading
                            ? null
                            : () => context
                                  .read<AdminCubit>()
                                  .loadAdminBookings(append: true),
                        child: Text(strings.loadMore),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdminBookingDetailsScreen extends StatefulWidget {
  const AdminBookingDetailsScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  State<AdminBookingDetailsScreen> createState() =>
      _AdminBookingDetailsScreenState();
}

class _AdminBookingDetailsScreenState extends State<AdminBookingDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AdminCubit>().loadAdminBookingDetails(widget.bookingId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.adminBookingDetailsTitle)),
      body: SafeArea(
        child: BlocBuilder<AdminCubit, AdminState>(
          builder: (context, state) {
            if (state.bookingDetailLoading) {
              return const Center(child: EgyptoLoadingScreen());
            }
            if (state.bookingDetailError != null) {
              return _AdminBookingsError(
                onRetry: () => context
                    .read<AdminCubit>()
                    .loadAdminBookingDetails(widget.bookingId),
              );
            }
            final booking = state.bookingDetail;
            if (booking == null || booking.id != widget.bookingId) {
              return _AdminBookingsEmpty(
                onRefresh: () => context
                    .read<AdminCubit>()
                    .loadAdminBookingDetails(widget.bookingId),
              );
            }
            return RefreshIndicator(
              onRefresh: () => context
                  .read<AdminCubit>()
                  .loadAdminBookingDetails(widget.bookingId),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                children: [
                  Text(
                    booking.propertyTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  SizedBox(height: 12.h),
                  _DetailRow(
                    label: strings.adminBookingStatusLabel,
                    value: bookingStatusLabel(strings, booking.status),
                  ),
                  _DetailRow(
                    label: strings.adminGuestEmailLabel,
                    value: booking.guestEmail,
                  ),
                  _DetailRow(
                    label: strings.adminBookingGuestLabel,
                    value: booking.guestName,
                  ),
                  _DetailRow(
                    label: strings.bookingDatesLabel,
                    value:
                        '${_date(context, booking.checkInDate)} - ${_date(context, booking.checkOutDate)}',
                  ),
                  _DetailRow(
                    label: strings.adminPaymentStatusLabel,
                    value: paymentStatusLabel(
                      strings,
                      booking.collectionStatus,
                    ),
                  ),
                  _DetailRow(
                    label: strings.adminBookingReceiptAttemptsLabel,
                    value: '${booking.receiptAttempts}',
                  ),
                  if (booking.paymentWindowExpiresAt != null)
                    _DetailRow(
                      label: strings.adminBookingPaymentWindowLabel,
                      value: _dateTime(
                        context,
                        booking.paymentWindowExpiresAt!,
                      ),
                    ),
                  if (booking.paymentRejectionReason?.isNotEmpty == true)
                    _DetailRow(
                      label: strings.adminBookingPaymentRejectionLabel,
                      value: booking.paymentRejectionReason!,
                    ),
                  if (booking.propertyAddress.isNotEmpty)
                    _DetailRow(
                      label: strings.addressLabel,
                      value: booking.propertyAddress,
                    ),
                  _DetailRow(
                    label: strings.grossAmountLabel,
                    value:
                        '${booking.financialSnapshot.grossAmount ?? 0} ${strings.egp}',
                  ),
                  _DetailRow(
                    label: strings.serviceFeeLabel,
                    value:
                        '${booking.financialSnapshot.serviceFee ?? 0} ${strings.egp}',
                  ),
                  _DetailRow(
                    label: strings.hostAmountLabel,
                    value:
                        '${booking.financialSnapshot.hostAmount ?? 0} ${strings.egp}',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AdminBookingCard extends StatelessWidget {
  const _AdminBookingCard({required this.booking, required this.onTap});

  final AdminBooking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(booking.propertyTitle),
        subtitle: Text(
          '${booking.guestName}\n'
          '${_date(context, booking.checkInDate)} - ${_date(context, booking.checkOutDate)}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(bookingStatusLabel(strings, booking.status)),
            Text(
              '${booking.financialSnapshot.grossAmount ?? 0} ${strings.egp}',
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        SizedBox(height: 3.h),
        Text(value),
      ],
    ),
  );
}

class _AdminBookingsError extends StatelessWidget {
  const _AdminBookingsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(24.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(S.of(context).adminBookingsLoadError),
          SizedBox(height: 12.h),
          FilledButton(onPressed: onRetry, child: Text(S.of(context).retry)),
        ],
      ),
    ),
  );
}

class _AdminBookingsEmpty extends StatelessWidget {
  const _AdminBookingsEmpty({required this.onRefresh});

  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(24.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(S.of(context).adminBookingsEmpty),
          SizedBox(height: 12.h),
          FilledButton(
            onPressed: onRefresh,
            child: Text(S.of(context).refresh),
          ),
        ],
      ),
    ),
  );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Row(
      children: [
        Expanded(child: Text(S.of(context).adminBookingsLoadError)),
        IconButton(
          onPressed: onRetry,
          tooltip: S.of(context).retry,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
  );
}

String _date(BuildContext context, DateTime? date) => date == null
    ? S.of(context).selectDate
    : intl.DateFormat.yMd(Localizations.localeOf(context).toLanguageTag())
          .format(date);

String _dateTime(BuildContext context, DateTime date) =>
    intl.DateFormat.yMd(Localizations.localeOf(context).toLanguageTag())
        .add_jm()
        .format(date);
