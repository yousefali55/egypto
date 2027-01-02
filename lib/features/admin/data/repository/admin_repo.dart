import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/admin/data/models/admin_identity_details.dart';
import 'package:egypto/features/admin/data/models/admin_booking.dart';
import 'package:egypto/features/admin/data/models/admin_pending_page.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';

class AdminRepo {
  AdminRepo(this._apiService, this._dio);

  final ApiService _apiService;
  final Dio _dio;

  Future<dynamic> getDashboardStats() async {
    try {
      return await _apiService.getAdminDashboardStats();
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<AdminBookingPage> getAdminBookings({
    required int pageNumber,
    required int pageSize,
  }) async {
    try {
      final response = await _apiService.getAdminBookings(pageNumber, pageSize);
      if (response is! Map) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'The Admin bookings response was not an object.',
        );
      }
      return AdminBookingPage.fromJson(Map<String, dynamic>.from(response));
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<AdminBookingDetails> getAdminBookingDetails(String bookingId) async {
    try {
      final response = await _apiService.getAdminBookingDetails(bookingId);
      if (response is! Map) {
        throw const AppException(
          errorType: AppErrorType.validation,
          message: 'The Admin booking detail response was not an object.',
        );
      }
      return AdminBookingDetails.fromJson(Map<String, dynamic>.from(response));
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<dynamic> getFinancialQueue({String? type, String? status}) async {
    try {
      return await _apiService.getAdminFinancialQueue(type, status);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<Object?> resolveDispute(
    String disputeId,
    ResolveDisputeRequest request,
  ) => _runAction(() => _apiService.resolveAdminDispute(disputeId, request));

  Future<Object?> executePayout(
    String payoutId,
    FinancialExecutionRequest request,
    MultipartFile evidenceFile,
  ) {
    request.validate();
    return _runAction(
      () => _apiService.executeAdminPayout(
        payoutId,
        request.amount,
        request.currency,
        request.transactionTimestamp,
        request.externalReference,
        request.recipientIdentifier,
        evidenceFile,
      ),
    );
  }

  Future<Object?> executeRefund(
    String refundId,
    FinancialExecutionRequest request,
    MultipartFile evidenceFile,
  ) {
    request.validate();
    return _runAction(
      () => _apiService.executeAdminRefund(
        refundId,
        request.amount,
        request.currency,
        request.transactionTimestamp,
        request.externalReference,
        request.recipientIdentifier,
        evidenceFile,
      ),
    );
  }

  Future<List<Map<String, dynamic>>> getManualReviewPayments() async {
    try {
      return _parsePendingPayments(
        await _apiService.getAdminManualReviewPayments(),
      );
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<List<Map<String, dynamic>>> getPendingPayments() async {
    try {
      final response = await _apiService.getAdminPendingPayments();
      return _parsePendingPayments(response);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  List<Map<String, dynamic>> _parsePendingPayments(Object? response) {
    Object? value = response;
    for (var depth = 0; depth < 4; depth++) {
      if (value is List) {
        if (value.any((item) => item is! Map)) {
          throw const AppException(
            errorType: AppErrorType.validation,
            message: 'The pending payments response contains an invalid item.',
          );
        }
        return value
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(growable: false);
      }
      if (value is! Map) break;

      final map = Map<String, dynamic>.from(value);
      final list = map['items'] ?? map['payments'];
      if (list is List) {
        value = list;
        continue;
      }
      if (map.containsKey('data')) {
        value = map['data'];
        continue;
      }
      break;
    }

    throw const AppException(
      errorType: AppErrorType.validation,
      message: 'The pending payments response did not contain a list.',
    );
  }

  Future<Map<String, dynamic>> getPaymentReceipt(String bookingId) async {
    try {
      final response = await _apiService.getAdminPaymentReceipt(bookingId);
      if (response.data.isEmpty) {
        throw const AppException(
          errorType: AppErrorType.server,
          message: 'The payment receipt response was empty.',
        );
      }
      return {
        'receiptAvailable': true,
        'receiptBytes': Uint8List.fromList(response.data),
        'contentType': response.response.headers.value(
          Headers.contentTypeHeader,
        ),
      };
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<Object?> approvePayment(
    String bookingId,
    ConfirmReceiptRequest request,
  ) => _runAction(() => _apiService.approveAdminPayment(bookingId, request));

  Future<Object?> rejectPayment(String bookingId, String reason) => _runAction(
    () => _apiService.rejectAdminPayment(
      bookingId,
      RejectReceiptRequest(reason: reason.trim()),
    ),
  );

  Future<Object?> acceptManualReview(
    String bookingId,
    AcceptManualReviewRequest request,
  ) =>
      _runAction(() => _apiService.acceptAdminManualReview(bookingId, request));

  Future<Object?> rejectManualReview(
    String bookingId,
    RejectManualFinancialReviewRequest request,
  ) =>
      _runAction(() => _apiService.rejectAdminManualReview(bookingId, request));

  Future<AdminPendingPage> getPendingIdentity({
    required int pageNumber,
    required int pageSize,
  }) async {
    try {
      return AdminPendingPage.fromJson(
        await _apiService.getAdminPendingIdentity(pageNumber, pageSize),
      );
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<AdminPendingPage> getPendingProperties({
    required int pageNumber,
    required int pageSize,
  }) async {
    try {
      return AdminPendingPage.fromJson(
        await _apiService.getAdminPendingProperties(pageNumber, pageSize),
      );
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<AdminIdentityDetails> getIdentityDetails(String userId) async =>
      AdminIdentityDetails.fromJson(
        await _getDetails(() => _apiService.getAdminIdentityDetails(userId)),
      );

  Future<Uint8List> getIdentityDocumentImage(String path) async {
    final trimmedPath = path.trim();
    if (!trimmedPath.contains('/') &&
        Uri.tryParse(trimmedPath)?.hasScheme != true) {
      try {
        final bytes = await _apiService.getMedia(trimmedPath);
        if (bytes.isEmpty) {
          throw const AppException(
            errorType: AppErrorType.server,
            message: 'The identity document response was empty.',
          );
        }
        return Uint8List.fromList(bytes);
      } on DioException catch (exception) {
        throw ApiErrorHandler.handle(exception);
      }
    }

    final url = ApiConstants.resolveUploadUrl(path);
    if (url == null) {
      throw const AppException(
        errorType: AppErrorType.validation,
        message: 'The identity document URL is invalid.',
      );
    }

    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw const AppException(
          errorType: AppErrorType.server,
          message: 'The identity document response was empty.',
        );
      }
      final contentType = response.headers
          .value(Headers.contentTypeHeader)
          ?.toLowerCase();
      if (contentType != null &&
          (contentType.startsWith('text/') ||
              contentType.contains('json') ||
              contentType.contains('html'))) {
        throw const AppException(
          errorType: AppErrorType.server,
          message: 'The identity document endpoint did not return an image.',
        );
      }
      return Uint8List.fromList(bytes);
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<Map<String, dynamic>> getPropertyDetails(String propertyId) =>
      _getDetails(() => _apiService.getAdminPropertyDetails(propertyId));

  Future<Object?> approveIdentity(String userId) =>
      _runAction(() => _apiService.approveAdminIdentity(userId));

  Future<Object?> rejectIdentity(String userId) =>
      _runAction(() => _apiService.rejectAdminIdentity(userId));

  Future<Object?> approveProperty(String propertyId) =>
      _runAction(() => _apiService.approveAdminProperty(propertyId));

  Future<Object?> rejectProperty(String propertyId) =>
      _runAction(() => _apiService.rejectAdminProperty(propertyId));

  Future<Map<String, dynamic>> _getDetails(
    Future<dynamic> Function() request,
  ) async {
    try {
      final response = await request();
      if (response is Map) return Map<String, dynamic>.from(response);
      throw const AppException(
        errorType: AppErrorType.validation,
        message: 'The detail response did not contain an object.',
      );
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }

  Future<Object?> _runAction(Future<dynamic> Function() request) async {
    try {
      return await request();
    } on DioException catch (exception) {
      throw ApiErrorHandler.handle(exception);
    }
  }
}
