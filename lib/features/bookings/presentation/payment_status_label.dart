import 'package:egypto/generated/l10n.dart';

String paymentStatusLabel(S strings, String? value) {
  final status = value?.trim();
  if (status == null || status.isEmpty) return strings.notAvailable;

  return switch (status.toLowerCase()) {
    'held' => strings.paymentHeld,
    'refunded' => strings.paymentRefunded,
    'awaitingpayment' || 'awaitingreceipt' => strings.paymentAwaitingReceipt,
    'pendingreview' || 'pendingpaymentreview' =>
      strings.paymentPendingReview,
    'collected' => strings.paymentCollected,
    'rejected' => strings.paymentRejected,
    'manualreview' || 'manualfinancialreview' => strings.paymentManualReview,
    'expired' => strings.paymentExpired,
    'unknown' => strings.notAvailable,
    _ => strings.notAvailable,
  };
}
