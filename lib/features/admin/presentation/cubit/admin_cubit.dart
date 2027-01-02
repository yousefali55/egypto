import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/admin/data/models/admin_identity_details.dart';
import 'package:egypto/features/admin/data/models/admin_booking.dart';
import 'package:egypto/features/admin/data/models/admin_pending_page.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/features/admin/data/repository/admin_repo.dart';
import 'package:egypto/features/bookings/data/models/property_details.dart';

class AdminState {
  const AdminState({
    this.identityPage,
    this.propertiesPage,
    this.identityLoading = false,
    this.propertiesLoading = false,
    this.identityError,
    this.propertiesError,
    this.detail,
    this.identityDetails,
    this.detailLoading = false,
    this.detailError,
    this.processing = false,
    this.actionError,
    this.payments = const [],
    this.paymentsLoading = false,
    this.paymentsError,
    this.manualReviewPayments = const [],
    this.manualReviewLoading = false,
    this.manualReviewError,
    this.paymentDetail,
    this.paymentDetailLoading = false,
    this.paymentDetailError,
    this.dashboardStats,
    this.dashboardLoading = false,
    this.dashboardError,
    this.financialQueue,
    this.financialQueueLoading = false,
    this.financialQueueError,
    this.bookingsPage,
    this.bookingsLoading = false,
    this.bookingsError,
    this.bookingDetail,
    this.bookingDetailLoading = false,
    this.bookingDetailError,
    this.paymentPropertyDetails,
  });

  final AdminPendingPage? identityPage;
  final AdminPendingPage? propertiesPage;
  final bool identityLoading;
  final bool propertiesLoading;
  final AppException? identityError;
  final AppException? propertiesError;
  final Map<String, dynamic>? detail;
  final AdminIdentityDetails? identityDetails;
  final bool detailLoading;
  final AppException? detailError;
  final bool processing;
  final AppException? actionError;
  final List<Map<String, dynamic>> payments;
  final bool paymentsLoading;
  final AppException? paymentsError;
  final List<Map<String, dynamic>> manualReviewPayments;
  final bool manualReviewLoading;
  final AppException? manualReviewError;
  final Map<String, dynamic>? paymentDetail;
  final bool paymentDetailLoading;
  final AppException? paymentDetailError;
  final Object? dashboardStats;
  final bool dashboardLoading;
  final AppException? dashboardError;
  final Object? financialQueue;
  final bool financialQueueLoading;
  final AppException? financialQueueError;
  final AdminBookingPage? bookingsPage;
  final bool bookingsLoading;
  final AppException? bookingsError;
  final AdminBookingDetails? bookingDetail;
  final bool bookingDetailLoading;
  final AppException? bookingDetailError;
  final PropertyDetails? paymentPropertyDetails;

  AdminState copyWith({
    AdminPendingPage? identityPage,
    AdminPendingPage? propertiesPage,
    bool? identityLoading,
    bool? propertiesLoading,
    AppException? identityError,
    bool clearIdentityError = false,
    AppException? propertiesError,
    bool clearPropertiesError = false,
    Map<String, dynamic>? detail,
    bool clearDetail = false,
    AdminIdentityDetails? identityDetails,
    bool clearIdentityDetails = false,
    bool? detailLoading,
    AppException? detailError,
    bool clearDetailError = false,
    bool? processing,
    AppException? actionError,
    bool clearActionError = false,
    List<Map<String, dynamic>>? payments,
    bool? paymentsLoading,
    AppException? paymentsError,
    bool clearPaymentsError = false,
    List<Map<String, dynamic>>? manualReviewPayments,
    bool? manualReviewLoading,
    AppException? manualReviewError,
    bool clearManualReviewError = false,
    Map<String, dynamic>? paymentDetail,
    bool clearPaymentDetail = false,
    bool? paymentDetailLoading,
    AppException? paymentDetailError,
    bool clearPaymentDetailError = false,
    Object? dashboardStats,
    bool clearDashboardStats = false,
    bool? dashboardLoading,
    AppException? dashboardError,
    bool clearDashboardError = false,
    Object? financialQueue,
    bool clearFinancialQueue = false,
    bool? financialQueueLoading,
    AppException? financialQueueError,
    bool clearFinancialQueueError = false,
    AdminBookingPage? bookingsPage,
    bool? bookingsLoading,
    AppException? bookingsError,
    bool clearBookingsError = false,
    AdminBookingDetails? bookingDetail,
    bool clearBookingDetail = false,
    bool? bookingDetailLoading,
    AppException? bookingDetailError,
    bool clearBookingDetailError = false,
    PropertyDetails? paymentPropertyDetails,
    bool clearPaymentPropertyDetails = false,
  }) => AdminState(
    identityPage: identityPage ?? this.identityPage,
    propertiesPage: propertiesPage ?? this.propertiesPage,
    identityLoading: identityLoading ?? this.identityLoading,
    propertiesLoading: propertiesLoading ?? this.propertiesLoading,
    identityError: clearIdentityError
        ? null
        : identityError ?? this.identityError,
    propertiesError: clearPropertiesError
        ? null
        : propertiesError ?? this.propertiesError,
    detail: clearDetail ? null : detail ?? this.detail,
    identityDetails: clearIdentityDetails
        ? null
        : identityDetails ?? this.identityDetails,
    detailLoading: detailLoading ?? this.detailLoading,
    detailError: clearDetailError ? null : detailError ?? this.detailError,
    processing: processing ?? this.processing,
    actionError: clearActionError ? null : actionError ?? this.actionError,
    payments: payments ?? this.payments,
    paymentsLoading: paymentsLoading ?? this.paymentsLoading,
    paymentsError: clearPaymentsError
        ? null
        : paymentsError ?? this.paymentsError,
    manualReviewPayments: manualReviewPayments ?? this.manualReviewPayments,
    manualReviewLoading: manualReviewLoading ?? this.manualReviewLoading,
    manualReviewError: clearManualReviewError
        ? null
        : manualReviewError ?? this.manualReviewError,
    paymentDetail: clearPaymentDetail
        ? null
        : paymentDetail ?? this.paymentDetail,
    paymentDetailLoading: paymentDetailLoading ?? this.paymentDetailLoading,
    paymentDetailError: clearPaymentDetailError
        ? null
        : paymentDetailError ?? this.paymentDetailError,
    dashboardStats: clearDashboardStats
        ? null
        : dashboardStats ?? this.dashboardStats,
    dashboardLoading: dashboardLoading ?? this.dashboardLoading,
    dashboardError: clearDashboardError
        ? null
        : dashboardError ?? this.dashboardError,
    financialQueue: clearFinancialQueue
        ? null
        : financialQueue ?? this.financialQueue,
    financialQueueLoading: financialQueueLoading ?? this.financialQueueLoading,
    financialQueueError: clearFinancialQueueError
        ? null
        : financialQueueError ?? this.financialQueueError,
    bookingsPage: bookingsPage ?? this.bookingsPage,
    bookingsLoading: bookingsLoading ?? this.bookingsLoading,
    bookingsError: clearBookingsError
        ? null
        : bookingsError ?? this.bookingsError,
    bookingDetail: clearBookingDetail
        ? null
        : bookingDetail ?? this.bookingDetail,
    bookingDetailLoading: bookingDetailLoading ?? this.bookingDetailLoading,
    bookingDetailError: clearBookingDetailError
        ? null
        : bookingDetailError ?? this.bookingDetailError,
    paymentPropertyDetails: clearPaymentPropertyDetails
        ? null
        : paymentPropertyDetails ?? this.paymentPropertyDetails,
  );
}

class AdminCubit extends Cubit<AdminState> {
  AdminCubit(this._repository) : super(const AdminState());

  static const int pageSize = 20;
  final AdminRepo _repository;
  String? _financialType;
  String? _financialStatus;

  Future<void> loadDashboardStats() async {
    if (state.dashboardLoading) return;
    emit(state.copyWith(dashboardLoading: true, clearDashboardError: true));
    try {
      final stats = await _repository.getDashboardStats();
      emit(state.copyWith(dashboardStats: stats, dashboardLoading: false));
    } on Object catch (error) {
      emit(
        state.copyWith(
          dashboardLoading: false,
          dashboardError: _asAppException(error),
        ),
      );
    }
  }

  Future<void> loadAdminBookings({bool append = false}) async {
    if (state.bookingsLoading) return;
    final currentPage = state.bookingsPage;
    final pageNumber = append && currentPage != null
        ? currentPage.pageNumber + 1
        : 1;
    if (append && (currentPage == null || !currentPage.hasNextPage)) return;
    emit(state.copyWith(bookingsLoading: true, clearBookingsError: true));
    try {
      final page = await _repository.getAdminBookings(
        pageNumber: pageNumber,
        pageSize: pageSize,
      );
      final items = append
          ? [...?currentPage?.items, ...page.items]
          : page.items;
      emit(
        state.copyWith(
          bookingsPage: AdminBookingPage(
            items: List.unmodifiable(items),
            pageNumber: page.pageNumber,
            pageSize: page.pageSize,
            totalPages: page.totalPages,
            totalCount: page.totalCount,
            hasPreviousPage: page.hasPreviousPage,
            hasNextPage: page.hasNextPage,
          ),
          bookingsLoading: false,
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          bookingsLoading: false,
          bookingsError: _asAppException(error),
        ),
      );
    }
  }

  Future<void> loadAdminBookingDetails(
    String bookingId, {
    bool includeProperty = false,
  }) async {
    emit(
      state.copyWith(
        bookingDetailLoading: true,
        clearBookingDetail: true,
        clearBookingDetailError: true,
        clearPaymentPropertyDetails: true,
      ),
    );
    try {
      final detail = await _repository.getAdminBookingDetails(bookingId);
      PropertyDetails? propertyDetails;
      if (includeProperty && detail.propertyId.isNotEmpty) {
        try {
          propertyDetails = PropertyDetails.fromJson(
            await _repository.getPropertyDetails(detail.propertyId),
          );
        } on Object {
          propertyDetails = null;
        }
      }
      emit(
        state.copyWith(
          bookingDetail: detail,
          paymentPropertyDetails: propertyDetails,
          bookingDetailLoading: false,
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          bookingDetailLoading: false,
          bookingDetailError: _asAppException(error),
        ),
      );
    }
  }

  Future<void> loadFinancialQueue({String? type, String? status}) async {
    if (type != null) _financialType = _normalizeFilter(type);
    if (status != null) _financialStatus = _normalizeFilter(status);
    if (state.financialQueueLoading) return;
    emit(
      state.copyWith(
        financialQueueLoading: true,
        clearFinancialQueueError: true,
      ),
    );
    try {
      final queue = await _repository.getFinancialQueue(
        type: _financialType,
        status: _financialStatus,
      );
      emit(state.copyWith(financialQueue: queue, financialQueueLoading: false));
    } on Object catch (error) {
      emit(
        state.copyWith(
          financialQueueLoading: false,
          financialQueueError: _asAppException(error),
        ),
      );
    }
  }

  Future<bool> resolveFinancialDispute(
    String disputeId,
    ResolveDisputeRequest request,
  ) =>
      _runFinancialAction(() => _repository.resolveDispute(disputeId, request));

  Future<bool> executeFinancialPayout(
    String payoutId,
    FinancialExecutionRequest request,
    MultipartFile evidenceFile,
  ) => _runFinancialAction(
    () => _repository.executePayout(payoutId, request, evidenceFile),
  );

  Future<bool> executeFinancialRefund(
    String refundId,
    FinancialExecutionRequest request,
    MultipartFile evidenceFile,
  ) => _runFinancialAction(
    () => _repository.executeRefund(refundId, request, evidenceFile),
  );

  Future<bool> _runFinancialAction(Future<Object?> Function() action) async {
    if (state.processing) return false;
    emit(state.copyWith(processing: true, clearActionError: true));
    try {
      await action();
      emit(state.copyWith(processing: false));
      await loadFinancialQueue();
      return true;
    } on Object catch (error) {
      emit(
        state.copyWith(processing: false, actionError: _asAppException(error)),
      );
      return false;
    }
  }

  String? _normalizeFilter(String filter) {
    final trimmed = filter.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> loadPendingPayments() async {
    if (state.paymentsLoading) return;
    emit(state.copyWith(paymentsLoading: true, clearPaymentsError: true));
    try {
      final payments = await _repository.getPendingPayments();
      emit(state.copyWith(payments: payments, paymentsLoading: false));
    } on Object catch (error) {
      emit(
        state.copyWith(
          paymentsLoading: false,
          paymentsError: _asAppException(error),
        ),
      );
    }
  }

  Future<void> loadManualReviewPayments() async {
    if (state.manualReviewLoading) return;
    emit(
      state.copyWith(manualReviewLoading: true, clearManualReviewError: true),
    );
    try {
      final payments = await _repository.getManualReviewPayments();
      emit(
        state.copyWith(
          manualReviewPayments: payments,
          manualReviewLoading: false,
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          manualReviewLoading: false,
          manualReviewError: _asAppException(error),
        ),
      );
    }
  }

  Future<void> loadPaymentReceipt(String bookingId) async {
    emit(
      state.copyWith(
        paymentDetailLoading: true,
        clearPaymentDetail: true,
        clearPaymentDetailError: true,
      ),
    );
    try {
      final detail = await _repository.getPaymentReceipt(bookingId);
      emit(state.copyWith(paymentDetail: detail, paymentDetailLoading: false));
    } on Object catch (error) {
      emit(
        state.copyWith(
          paymentDetailLoading: false,
          paymentDetailError: _asAppException(error),
        ),
      );
    }
  }

  Future<bool> approvePayment(
    String bookingId,
    ConfirmReceiptRequest request,
  ) => _review(
    action: () => _repository.approvePayment(bookingId, request),
    refresh: loadPendingPayments,
    onConfirmed: () => _removePayment(bookingId),
    onRefreshError: (error) => emit(
      state.copyWith(processing: false, paymentsError: _asAppException(error)),
    ),
  );

  Future<bool> rejectPayment(String bookingId, String reason) => _review(
    action: () => _repository.rejectPayment(bookingId, reason),
    refresh: loadPendingPayments,
    onConfirmed: () => _removePayment(bookingId),
    onRefreshError: (error) => emit(
      state.copyWith(processing: false, paymentsError: _asAppException(error)),
    ),
  );

  Future<bool> acceptManualReviewPayment(
    String bookingId,
    AcceptManualReviewRequest request,
  ) => _review(
    action: () => _repository.acceptManualReview(bookingId, request),
    refresh: loadManualReviewPayments,
    onConfirmed: () => _removeManualReviewPayment(bookingId),
    onRefreshError: (error) => emit(
      state.copyWith(
        processing: false,
        manualReviewError: _asAppException(error),
      ),
    ),
  );

  Future<bool> rejectManualReviewPayment(
    String bookingId,
    RejectManualFinancialReviewRequest request,
  ) => _review(
    action: () => _repository.rejectManualReview(bookingId, request),
    refresh: loadManualReviewPayments,
    onConfirmed: () => _removeManualReviewPayment(bookingId),
    onRefreshError: (error) => emit(
      state.copyWith(
        processing: false,
        manualReviewError: _asAppException(error),
      ),
    ),
  );

  void _removePayment(String bookingId) {
    final items = state.payments
        .where((item) {
          final directId = item['bookingId'] ?? item['id'];
          final nestedBooking = item['booking'];
          final nestedId = nestedBooking is Map ? nestedBooking['id'] : null;
          final id = directId is String
              ? directId
              : nestedId is String
              ? nestedId
              : null;
          return id?.trim() != bookingId;
        })
        .toList(growable: false);
    emit(state.copyWith(payments: items));
  }

  void _removeManualReviewPayment(String bookingId) {
    final items = state.manualReviewPayments
        .where((item) {
          final directId = item['bookingId'] ?? item['id'];
          final nestedBooking = item['booking'];
          final nestedId = nestedBooking is Map ? nestedBooking['id'] : null;
          final id = directId is String
              ? directId
              : nestedId is String
              ? nestedId
              : null;
          return id?.trim() != bookingId;
        })
        .toList(growable: false);
    emit(state.copyWith(manualReviewPayments: items));
  }

  Future<void> loadPendingIdentity({bool append = false}) async {
    if (state.identityLoading) return;
    final currentPage = state.identityPage;
    final pageNumber = append && currentPage != null
        ? currentPage.pageNumber + 1
        : 1;
    if (append && (currentPage == null || !currentPage.hasNextPage)) return;
    emit(state.copyWith(identityLoading: true, clearIdentityError: true));
    try {
      final page = await _repository.getPendingIdentity(
        pageNumber: pageNumber,
        pageSize: pageSize,
      );
      final items = append
          ? [...?currentPage?.items, ...page.items]
          : page.items;
      emit(
        state.copyWith(
          identityPage: AdminPendingPage(
            items: List.unmodifiable(items),
            pageNumber: page.pageNumber,
            totalPages: page.totalPages,
            totalCount: page.totalCount,
            hasPreviousPage: page.hasPreviousPage,
            hasNextPage: page.hasNextPage,
          ),
          identityLoading: false,
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          identityLoading: false,
          identityError: _asAppException(error),
        ),
      );
    }
  }

  Future<void> loadPendingProperties({bool append = false}) async {
    if (state.propertiesLoading) return;
    final currentPage = state.propertiesPage;
    final pageNumber = append && currentPage != null
        ? currentPage.pageNumber + 1
        : 1;
    if (append && (currentPage == null || !currentPage.hasNextPage)) return;
    emit(state.copyWith(propertiesLoading: true, clearPropertiesError: true));
    try {
      final page = await _repository.getPendingProperties(
        pageNumber: pageNumber,
        pageSize: pageSize,
      );
      final items = append
          ? [...?currentPage?.items, ...page.items]
          : page.items;
      emit(
        state.copyWith(
          propertiesPage: AdminPendingPage(
            items: List.unmodifiable(items),
            pageNumber: page.pageNumber,
            totalPages: page.totalPages,
            totalCount: page.totalCount,
            hasPreviousPage: page.hasPreviousPage,
            hasNextPage: page.hasNextPage,
          ),
          propertiesLoading: false,
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          propertiesLoading: false,
          propertiesError: _asAppException(error),
        ),
      );
    }
  }

  Future<void> loadIdentityDetails(String userId) async {
    emit(
      state.copyWith(
        detailLoading: true,
        clearDetail: true,
        clearIdentityDetails: true,
        clearDetailError: true,
      ),
    );
    try {
      final details = await _repository.getIdentityDetails(userId);
      emit(state.copyWith(identityDetails: details, detailLoading: false));
    } on Object catch (error) {
      emit(
        state.copyWith(
          detailLoading: false,
          detailError: _asAppException(error),
        ),
      );
    }
  }

  Future<Uint8List> loadIdentityDocumentImage(String path) =>
      _repository.getIdentityDocumentImage(path);

  Future<void> loadPropertyDetails(String propertyId) => _loadDetails(
    () => _repository.getPropertyDetails(propertyId),
    clearIdentityDetails: true,
  );

  Future<void> _loadDetails(
    Future<Map<String, dynamic>> Function() request, {
    bool clearIdentityDetails = false,
  }) async {
    emit(
      state.copyWith(
        detailLoading: true,
        clearDetail: true,
        clearIdentityDetails: clearIdentityDetails,
        clearDetailError: true,
      ),
    );
    try {
      final detail = await request();
      emit(state.copyWith(detail: detail, detailLoading: false));
    } on Object catch (error) {
      emit(
        state.copyWith(
          detailLoading: false,
          detailError: _asAppException(error),
        ),
      );
    }
  }

  Future<bool> approveIdentity(String userId) => _review(
    action: () => _repository.approveIdentity(userId),
    refresh: loadPendingIdentity,
    onConfirmed: () => _removeIdentity(userId),
    onRefreshError: (error) => emit(
      state.copyWith(processing: false, identityError: _asAppException(error)),
    ),
  );

  Future<bool> rejectIdentity(String userId) => _review(
    action: () => _repository.rejectIdentity(userId),
    refresh: loadPendingIdentity,
    onConfirmed: () => _removeIdentity(userId),
    onRefreshError: (error) => emit(
      state.copyWith(processing: false, identityError: _asAppException(error)),
    ),
  );

  Future<bool> approveProperty(String propertyId) => _review(
    action: () => _repository.approveProperty(propertyId),
    refresh: loadPendingProperties,
    onConfirmed: () => _removeProperty(propertyId),
    onRefreshError: (error) => emit(
      state.copyWith(
        processing: false,
        propertiesError: _asAppException(error),
      ),
    ),
  );

  Future<bool> rejectProperty(String propertyId) => _review(
    action: () => _repository.rejectProperty(propertyId),
    refresh: loadPendingProperties,
    onConfirmed: () => _removeProperty(propertyId),
    onRefreshError: (error) => emit(
      state.copyWith(
        processing: false,
        propertiesError: _asAppException(error),
      ),
    ),
  );

  void _removeIdentity(String userId) {
    final page = state.identityPage;
    if (page == null) return;
    final items = page.items
        .where((item) => item['userId']?.toString() != userId)
        .toList(growable: false);
    if (items.length == page.items.length) return;
    emit(
      state.copyWith(
        identityPage: AdminPendingPage(
          items: items,
          pageNumber: page.pageNumber,
          totalPages: page.totalPages,
          totalCount: page.totalCount > 0 ? page.totalCount - 1 : 0,
          hasPreviousPage: page.hasPreviousPage,
          hasNextPage: page.hasNextPage,
        ),
      ),
    );
  }

  void _removeProperty(String propertyId) {
    final page = state.propertiesPage;
    if (page == null) return;
    final items = page.items
        .where((item) => item['id']?.toString() != propertyId)
        .toList(growable: false);
    if (items.length == page.items.length) return;
    emit(
      state.copyWith(
        propertiesPage: AdminPendingPage(
          items: items,
          pageNumber: page.pageNumber,
          totalPages: page.totalPages,
          totalCount: page.totalCount > 0 ? page.totalCount - 1 : 0,
          hasPreviousPage: page.hasPreviousPage,
          hasNextPage: page.hasNextPage,
        ),
      ),
    );
  }

  Future<bool> _review({
    required Future<Object?> Function() action,
    required Future<void> Function() refresh,
    required void Function() onConfirmed,
    required void Function(Object error) onRefreshError,
  }) async {
    if (state.processing) return false;
    emit(state.copyWith(processing: true, clearActionError: true));
    try {
      await action();
    } on Object catch (error) {
      emit(
        state.copyWith(processing: false, actionError: _asAppException(error)),
      );
      return false;
    }
    onConfirmed();
    emit(state.copyWith(processing: false));
    try {
      await refresh();
    } on Object catch (error) {
      onRefreshError(error);
    }
    return true;
  }

  AppException _asAppException(Object error) => error is AppException
      ? error
      : const AppException(
          errorType: AppErrorType.unknown,
          message: 'Something went wrong. Please try again.',
        );
}
