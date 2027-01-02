import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/widgets.dart';

String bookingApiErrorMessage(BuildContext context, BookingApiException error) {
  final strings = S.of(context);
  if (error.code == 'DatesUnavailable') return strings.bookingDatesUnavailable;
  if (error.code == 'PaymentReceiptResubmissionWindowExpired' ||
      error.code == 'ReceiptResubmissionWindowExpired') {
    return strings.paymentReceiptResubmissionWindowExpired;
  }
  if (error.code == 'InvalidStateTransition') {
    return strings.bookingStateNoLongerValid;
  }
  final statusCode = error.statusCode;
  if (statusCode != null && statusCode >= 500) {
    return strings.bookingServerError;
  }
  switch (statusCode) {
    case 400:
    case 422:
      return strings.bookingValidationFailed;
    case 401:
    case 403:
      return strings.bookingUnauthorized;
    case 404:
      return strings.bookingNotFound;
    case 409:
      return strings.bookingStateNoLongerValid;
    case 413:
      return strings.paymentReceiptPayloadTooLargeError;
    case 415:
      return strings.paymentReceiptUnsupportedMediaError;
  }
  final cause = error.cause;
  if (cause is AppException) return cause.localizedMessage(context);
  return strings.bookingGenericError;
}

String bookingErrorMessage(BuildContext context, Object error) {
  if (error is BookingApiException) {
    return bookingApiErrorMessage(context, error);
  }
  if (error is AppException) return error.localizedMessage(context);
  return S.of(context).bookingGenericError;
}
