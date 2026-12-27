import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_error.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_file.dart';
import 'package:egypto/features/bookings/data/models/property_details.dart';
import 'package:egypto/features/bookings/data/models/raise_dispute_request.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';

class BookingRepository {
  BookingRepository(this._apiService);

  final ApiService _apiService;

  Future<PropertyDetails> getProperty(String propertyId) async {
    try {
      final response = await _apiService.getProperty(propertyId);
      if (response is! Map) {
        throw const FormatException('Property response must be an object.');
      }
      final property = PropertyDetails.fromJson(
        Map<String, dynamic>.from(response),
      );
      if (property.id != propertyId || property.title.isEmpty) {
        throw const FormatException('Property response is incomplete.');
      }
      return property;
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<BookingDetails> createBooking({
    required String propertyId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) async {
    try {
      final created = await _apiService.createBooking(
        CreateBookingRequest(
          propertyId: propertyId,
          checkInDate: dateOnly(checkInDate),
          checkOutDate: dateOnly(checkOutDate),
        ),
      );
      if (created.bookingId.isEmpty ||
          created.status.trim().toLowerCase() != 'awaitingpayment') {
        throw const FormatException(
          'Booking creation response must include an ID and AwaitingPayment status.',
        );
      }
      final booking = await getBookingDetails(created.bookingId);
      return booking.withFallbackPaymentWindowExpiry(
        created.paymentWindowExpiresAt,
      );
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<BookingPage> getGuestBookings({
    required int pageNumber,
    required int pageSize,
  }) async {
    try {
      return await _apiService.getGuestBookings(pageNumber, pageSize);
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<BookingDetails> getBookingDetails(String bookingId) async {
    try {
      final booking = await _apiService.getBookingDetails(bookingId);
      if (booking.id != bookingId) {
        throw const FormatException('Booking detail response ID mismatch.');
      }
      return booking;
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<HostBookingPage> getHostBookings({
    required int pageNumber,
    required int pageSize,
    String? status,
  }) async {
    try {
      return await _apiService.getHostBookings(
        pageNumber,
        pageSize,
        status: status,
      );
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<PropertyAvailability> getPropertyAvailability({
    required String propertyId,
    required int month,
    required int year,
  }) async {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Must be from 1 to 12.');
    }
    if (year < 1) {
      throw ArgumentError.value(year, 'year', 'Must be positive.');
    }
    try {
      final response = await _apiService.getPropertyAvailability(
        propertyId,
        month,
        year,
      );
      if (response is! Map) {
        throw const FormatException(
          'Property availability response must be an object.',
        );
      }
      final availability = PropertyAvailability.fromJson(
        Map<String, dynamic>.from(response),
      );
      if (availability.propertyId != propertyId ||
          availability.month != month ||
          availability.year != year) {
        throw const FormatException(
          'Property availability response does not match the request.',
        );
      }
      return availability;
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<void> raiseDispute({
    required String bookingId,
    required String reason,
  }) async {
    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty) {
      throw ArgumentError.value(reason, 'reason', 'Must not be empty.');
    }
    try {
      await _apiService.raiseDispute(
        RaiseDisputeRequest(bookingId: bookingId, reason: trimmedReason),
      );
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<void> submitPaymentReceipt({
    required String bookingId,
    required PaymentReceiptFile receipt,
    ProgressCallback? onSendProgress,
  }) async {
    _logReceipt(
      'POST ${ApiConstants.baseUrl}${ApiConstants.bookings}/{id}/payment-receipt '
      'file=${_safeFileName(receipt.fileName)} '
      'extension=${receipt.fileExtension} '
      'size=${receipt.sizeInBytes} '
      'mime=${receipt.mimeType}',
    );

    late final MultipartFile multipart;
    try {
      multipart = MultipartFile.fromBytes(
        receipt.bytes,
        filename: receipt.fileName,
        contentType: MediaType.parse(receipt.mimeType),
      );
    } on Object catch (error) {
      _logReceipt(
        'Multipart construction failed errorType=${error.runtimeType}',
      );
      throw PaymentReceiptException(
        failure: PaymentReceiptFailure.multipartConstruction,
        cause: error,
        fileName: receipt.fileName,
        fileExtension: receipt.fileExtension,
        fileSize: receipt.sizeInBytes,
        mimeType: receipt.mimeType,
      );
    }

    try {
      await _apiService.submitPaymentReceipt(
        bookingId,
        multipart,
        onSendProgress,
      );
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      _logReceipt(
        'Upload failed status=${statusCode ?? 'none'} '
        'backend=${_safeBackendError(error.response?.data)}',
      );
      throw PaymentReceiptException(
        failure: _receiptFailure(error),
        statusCode: statusCode,
        cause: error,
        fileName: receipt.fileName,
        fileExtension: receipt.fileExtension,
        fileSize: receipt.sizeInBytes,
        mimeType: receipt.mimeType,
      );
    } on Object catch (error) {
      _logReceipt('Upload failed errorType=${error.runtimeType}');
      throw PaymentReceiptException(
        failure: PaymentReceiptFailure.unknown,
        cause: error,
        fileName: receipt.fileName,
        fileExtension: receipt.fileExtension,
        fileSize: receipt.sizeInBytes,
        mimeType: receipt.mimeType,
      );
    }
  }

  PaymentReceiptFailure _receiptFailure(DioException error) {
    final statusCode = error.response?.statusCode;
    if (statusCode == 400 || statusCode == 422) {
      return PaymentReceiptFailure.validation;
    }
    if (statusCode == 401 || statusCode == 403) {
      return PaymentReceiptFailure.unauthorized;
    }
    if (statusCode == 404) {
      return PaymentReceiptFailure.notFound;
    }
    if (statusCode == 409) {
      return PaymentReceiptFailure.conflict;
    }
    if (statusCode == 413) {
      return PaymentReceiptFailure.payloadTooLarge;
    }
    if (statusCode == 415) {
      return PaymentReceiptFailure.unsupportedMediaType;
    }
    if (statusCode != null && statusCode >= 500) {
      return PaymentReceiptFailure.server;
    }

    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.badCertificate => PaymentReceiptFailure.network,
      _ => PaymentReceiptFailure.unknown,
    };
  }

  void _logReceipt(String message) {
    if (kDebugMode) debugPrint('[PaymentReceipt] $message');
  }

  String _safeFileName(String fileName) =>
      fileName.replaceAll(RegExp(r'[\r\n]'), '_');

  String _safeBackendError(Object? response) {
    if (response is Map) {
      final safe = <String, Object>{};
      for (final key in ['code', 'errorCode']) {
        final value = response[key];
        if (value is String || value is num) {
          safe[key] = value!;
        }
      }
      return 'keys=${response.keys.join(',')} safeFields=$safe';
    }
    if (response is String) return 'stringResponse(length=${response.length})';
    return response == null ? 'empty' : response.runtimeType.toString();
  }

  Future<BookingDecisionResponse> acceptBooking(String bookingId) async {
    try {
      final result = await _apiService.acceptHostBooking(bookingId);
      if (result.id != bookingId) {
        throw const FormatException('Booking decision response ID mismatch.');
      }
      return result;
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  Future<BookingDecisionResponse> rejectBooking(String bookingId) async {
    try {
      final result = await _apiService.rejectHostBooking(bookingId);
      if (result.id != bookingId) {
        throw const FormatException('Booking decision response ID mismatch.');
      }
      return result;
    } on DioException catch (error) {
      throw _bookingFailure(error);
    }
  }

  BookingApiException _bookingFailure(DioException exception) {
    final response = exception.response;
    final data = response?.data;
    final code = data is Map
        ? (data['code'] ?? data['errorCode'] ?? data['title'])?.toString()
        : null;
    return BookingApiException(
      code: code,
      statusCode: response?.statusCode,
      cause: ApiErrorHandler.handle(exception),
    );
  }
}
