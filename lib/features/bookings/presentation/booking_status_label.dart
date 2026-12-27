import 'package:egypto/generated/l10n.dart';

String bookingStatusLabel(S strings, String? value) {
  final status = value?.trim();
  if (status == null || status.isEmpty) return strings.notAvailable;

  return switch (status.toLowerCase()) {
    'awaitingpayment' => strings.bookingAwaitingPayment,
    'pending' => strings.bookingPending,
    'pendingpaymentreview' => strings.bookingPendingPaymentReview,
    'confirmed' => strings.bookingConfirmed,
    'rejected' => strings.bookingRejected,
    'expired' => strings.bookingExpired,
    'cancelled' => strings.bookingCancelled,
    _ => strings.notAvailable,
  };
}
