import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/core/networking/api_service.dart';
import 'package:egypto/features/admin/data/models/admin_booking.dart';
import 'package:egypto/features/admin/data/models/admin_pending_page.dart';
import 'package:egypto/features/admin/data/repository/admin_repo.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'confirmed identity approval removes the item and refreshes the queue',
    () async {
      const userId = 'user-1';
      final repository = _AdminRepo()
        ..identityPage = _page([
          {'userId': userId, 'status': 'Pending'},
        ]);
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadPendingIdentity();
      final succeeded = await cubit.approveIdentity(userId);

      expect(succeeded, isTrue);
      expect(repository.approvedUserIds, [userId]);
      expect(repository.identityLoads, 2);
      expect(cubit.state.identityPage?.items, isEmpty);
    },
  );

  test(
    'failed identity rejection leaves the item in the pending queue',
    () async {
      const userId = 'user-2';
      final repository = _AdminRepo()
        ..identityPage = _page([
          {'userId': userId, 'status': 'Pending'},
        ])
        ..rejectError = const AppException(
          errorType: AppErrorType.forbidden,
          message: 'Forbidden',
        );
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadPendingIdentity();
      final succeeded = await cubit.rejectIdentity(userId);

      expect(succeeded, isFalse);
      expect(repository.rejectedUserIds, [userId]);
      expect(repository.identityLoads, 1);
      expect(cubit.state.identityPage?.items.single['userId'], userId);
      expect(cubit.state.actionError?.errorType, AppErrorType.forbidden);
    },
  );

  test(
    'manual payment review uses its own queue and refreshes after acceptance',
    () async {
      const bookingId = 'booking-manual-1';
      final repository = _AdminRepo()
        ..manualReviewPayments = [
          {'bookingId': bookingId, 'paymentStatus': 'ManualReview'},
        ];
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadManualReviewPayments();
      expect(cubit.state.manualReviewPayments, hasLength(1));
      final succeeded = await cubit.acceptManualReviewPayment(
        bookingId,
        const AcceptManualReviewRequest(
          acceptedAmount: 125,
          currency: 'EGP',
          transactionTimestamp: '2026-11-20T12:30:00Z',
          externalReference: 'manual-1',
        ),
      );

      expect(succeeded, isTrue);
      expect(repository.acceptedManualIds, [bookingId]);
      expect(cubit.state.manualReviewPayments, isEmpty);
    },
  );

  test(
    'payment action success is separate from pending-list refresh failure',
    () async {
      const bookingId = 'booking-payment-1';
      final repository = _AdminRepo()
        ..pendingPayments = [
          {'bookingId': bookingId, 'paymentStatus': 'PendingReview'},
        ];
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadPendingPayments();
      repository.failPendingPaymentRefresh = true;
      final succeeded = await cubit.approvePayment(
        bookingId,
        const ConfirmReceiptRequest(
          actualAmount: 125,
          currency: 'EGP',
          transactionTimestamp: '2026-11-20T12:30:00Z',
          externalReference: 'receipt-1',
        ),
      );

      expect(succeeded, isTrue);
      expect(repository.approvedPaymentIds, [bookingId]);
      expect(cubit.state.actionError, isNull);
      expect(cubit.state.paymentsError?.errorType, AppErrorType.server);
      expect(cubit.state.processing, isFalse);
    },
  );

  test('failed payment approval keeps the item and does not confirm', () async {
    const bookingId = 'booking-payment-failure';
    final repository = _AdminRepo()
      ..pendingPayments = [
        {'bookingId': bookingId, 'paymentStatus': 'PendingReview'},
      ]
      ..approveError = const AppException(
        errorType: AppErrorType.server,
        message: 'Approval failed',
      );
    final cubit = AdminCubit(repository);
    addTearDown(cubit.close);

    await cubit.loadPendingPayments();
    final succeeded = await cubit.approvePayment(
      bookingId,
      const ConfirmReceiptRequest(actualAmount: 125),
    );

    expect(succeeded, isFalse);
    expect(repository.approvedPaymentIds, [bookingId]);
    expect(cubit.state.payments, hasLength(1));
    expect(cubit.state.actionError?.errorType, AppErrorType.server);
    expect(cubit.state.processing, isFalse);
  });

  test(
    'failed payment rejection keeps the item and does not confirm',
    () async {
      const bookingId = 'booking-rejection-failure';
      final repository = _AdminRepo()
        ..pendingPayments = [
          {'bookingId': bookingId, 'paymentStatus': 'PendingReview'},
        ]
        ..rejectError = const AppException(
          errorType: AppErrorType.server,
          message: 'Rejection failed',
        );
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadPendingPayments();
      final succeeded = await cubit.rejectPayment(bookingId, 'Invalid receipt');

      expect(succeeded, isFalse);
      expect(repository.rejectedPaymentIds, [bookingId]);
      expect(cubit.state.payments, hasLength(1));
      expect(cubit.state.actionError?.errorType, AppErrorType.server);
      expect(cubit.state.processing, isFalse);
    },
  );

  test('Admin booking list and details load through the Admin Cubit', () async {
    final repository = _AdminRepo()
      ..adminBookings = AdminBookingPage(
        items: [_adminBooking()],
        pageNumber: 1,
        pageSize: 20,
        totalPages: 1,
        totalCount: 1,
        hasPreviousPage: false,
        hasNextPage: false,
      )
      ..adminBookingDetail = _adminBookingDetails();
    final cubit = AdminCubit(repository);
    addTearDown(cubit.close);

    await cubit.loadAdminBookings();
    await cubit.loadAdminBookingDetails('booking-1');

    expect(cubit.state.bookingsPage?.items.single.id, 'booking-1');
    expect(cubit.state.bookingDetail?.guestEmail, 'guest@example.test');
  });

  test('dashboard stats load through the admin workflow state', () async {
    final repository = _AdminRepo()..dashboardStats = {'pending': 4};
    final cubit = AdminCubit(repository);
    addTearDown(cubit.close);

    await cubit.loadDashboardStats();

    expect(cubit.state.dashboardStats, {'pending': 4});
    expect(cubit.state.dashboardLoading, isFalse);
    expect(cubit.state.dashboardError, isNull);
  });

  test(
    'financial queue passes exact filters and refreshes after resolution',
    () async {
      final repository = _AdminRepo()
        ..financialQueue = [
          {'id': 'dispute-1'},
        ];
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadFinancialQueue(type: 'dispute', status: 'pending');
      final succeeded = await cubit.resolveFinancialDispute(
        'dispute-1',
        const ResolveDisputeRequest(
          resolution: 'Refund',
          notes: 'Evidence reviewed.',
        ),
      );

      expect(repository.financialFilters, [
        ('dispute', 'pending'),
        ('dispute', 'pending'),
      ]);
      expect(repository.resolvedDisputeIds, ['dispute-1']);
      expect(repository.resolveRequests.single.toJson(), {
        'resolution': 'Refund',
        'notes': 'Evidence reviewed.',
      });
      expect(succeeded, isTrue);
      expect(cubit.state.financialQueue, [
        {'id': 'dispute-1'},
      ]);
    },
  );

  test(
    'Admin state retains Retry-After details for localized feedback',
    () async {
      final repository = _AdminRepo()
        ..identityPage = _page([
          {'userId': 'user-rate-limited', 'status': 'Pending'},
        ])
        ..rejectError = const AppException(
          errorType: AppErrorType.rateLimited,
          code: AppErrorCode.rateLimited,
          message: 'Too many requests.',
          retryAfterSeconds: 37,
        );
      final cubit = AdminCubit(repository);
      addTearDown(cubit.close);

      await cubit.loadPendingIdentity();
      await cubit.rejectIdentity('user-rate-limited');

      expect(cubit.state.actionError?.errorType, AppErrorType.rateLimited);
      expect(cubit.state.actionError?.retryAfterSeconds, 37);
    },
  );

  test('payout and refund actions pass the evidence and exact IDs', () async {
    final repository = _AdminRepo();
    final cubit = AdminCubit(repository);
    addTearDown(cubit.close);
    final evidence = MultipartFile.fromBytes([1, 2, 3], filename: 'proof.pdf');
    final request = FinancialExecutionRequest(
      amount: 25,
      currency: 'EGP',
      transactionTimestamp: '2026-11-20T12:30:00Z',
      externalReference: 'external-1',
      recipientIdentifier: 'recipient-1',
    );

    expect(
      await cubit.executeFinancialPayout('payout-1', request, evidence),
      isTrue,
    );
    expect(
      await cubit.executeFinancialRefund('refund-1', request, evidence),
      isTrue,
    );
    expect(repository.executedPayoutIds, ['payout-1']);
    expect(repository.executedRefundIds, ['refund-1']);
    expect(repository.financialRequests, [request, request]);
  });
}

AdminPendingPage _page(List<Map<String, dynamic>> items) => AdminPendingPage(
  items: items,
  pageNumber: 1,
  totalPages: 1,
  totalCount: items.length,
  hasPreviousPage: false,
  hasNextPage: false,
);

class _AdminRepo extends AdminRepo {
  _AdminRepo() : super(ApiService(Dio()), Dio());

  AdminPendingPage identityPage = _page([]);
  AdminBookingPage? adminBookings;
  AdminBookingDetails? adminBookingDetail;
  List<Map<String, dynamic>> manualReviewPayments = [];
  Object? dashboardStats = {'pending': 0};
  Object? financialQueue = [];
  AppException? rejectError;
  bool failPendingPaymentRefresh = false;
  AppException? approveError;
  List<Map<String, dynamic>> pendingPayments = [];
  final List<(String?, String?)> financialFilters = [];
  final List<String> resolvedDisputeIds = [];
  final List<ResolveDisputeRequest> resolveRequests = [];
  final List<String> executedPayoutIds = [];
  final List<String> executedRefundIds = [];
  final List<FinancialExecutionRequest> financialRequests = [];
  int identityLoads = 0;
  final List<String> approvedUserIds = [];
  final List<String> rejectedUserIds = [];
  final List<String> acceptedManualIds = [];
  final List<String> approvedPaymentIds = [];
  final List<String> rejectedPaymentIds = [];

  @override
  Future<dynamic> getDashboardStats() async => dashboardStats;

  @override
  Future<dynamic> getFinancialQueue({String? type, String? status}) async {
    financialFilters.add((type, status));
    return financialQueue;
  }

  @override
  Future<Object?> resolveDispute(
    String disputeId,
    ResolveDisputeRequest request,
  ) async {
    resolvedDisputeIds.add(disputeId);
    resolveRequests.add(request);
    return null;
  }

  @override
  Future<Object?> executePayout(
    String payoutId,
    FinancialExecutionRequest request,
    MultipartFile evidenceFile,
  ) async {
    executedPayoutIds.add(payoutId);
    financialRequests.add(request);
    return null;
  }

  @override
  Future<Object?> executeRefund(
    String refundId,
    FinancialExecutionRequest request,
    MultipartFile evidenceFile,
  ) async {
    executedRefundIds.add(refundId);
    financialRequests.add(request);
    return null;
  }

  @override
  Future<List<Map<String, dynamic>>> getManualReviewPayments() async =>
      List.of(manualReviewPayments);

  @override
  Future<List<Map<String, dynamic>>> getPendingPayments() async {
    if (failPendingPaymentRefresh) {
      throw const AppException(
        errorType: AppErrorType.server,
        message: 'Server error',
        code: AppErrorCode.server,
      );
    }
    return List.of(pendingPayments);
  }

  @override
  Future<Object?> approvePayment(
    String bookingId,
    ConfirmReceiptRequest request,
  ) async {
    approvedPaymentIds.add(bookingId);
    final error = approveError;
    if (error != null) throw error;
    return null;
  }

  @override
  Future<Object?> rejectPayment(String bookingId, String reason) async {
    rejectedPaymentIds.add(bookingId);
    final error = rejectError;
    if (error != null) throw error;
    return null;
  }

  @override
  Future<Object?> acceptManualReview(
    String bookingId,
    AcceptManualReviewRequest request,
  ) async {
    acceptedManualIds.add(bookingId);
    manualReviewPayments = [];
    return null;
  }

  @override
  Future<AdminPendingPage> getPendingIdentity({
    required int pageNumber,
    required int pageSize,
  }) async {
    identityLoads++;
    return identityPage;
  }

  @override
  Future<AdminBookingPage> getAdminBookings({
    required int pageNumber,
    required int pageSize,
  }) async =>
      adminBookings ??
      AdminBookingPage(
        items: const [],
        pageNumber: pageNumber,
        pageSize: pageSize,
        totalPages: 0,
        totalCount: 0,
        hasPreviousPage: false,
        hasNextPage: false,
      );

  @override
  Future<AdminBookingDetails> getAdminBookingDetails(String bookingId) async =>
      adminBookingDetail!;

  @override
  Future<Object?> approveIdentity(String userId) async {
    approvedUserIds.add(userId);
    identityPage = _page([]);
    return null;
  }

  @override
  Future<Object?> rejectIdentity(String userId) async {
    rejectedUserIds.add(userId);
    final error = rejectError;
    if (error != null) throw error;
    identityPage = _page([]);
    return null;
  }
}

AdminBooking _adminBooking() => const AdminBooking(
  id: 'booking-1',
  propertyId: 'property-1',
  propertyTitle: 'Cairo apartment',
  checkInDate: null,
  checkOutDate: null,
  status: 'Pending',
  financialSnapshot: BookingFinancialSnapshot(),
  createdAt: null,
  guestId: 'guest-1',
  guestName: 'Guest User',
);

AdminBookingDetails _adminBookingDetails() => const AdminBookingDetails(
  id: 'booking-1',
  propertyId: 'property-1',
  propertyTitle: 'Cairo apartment',
  checkInDate: null,
  checkOutDate: null,
  status: 'Pending',
  financialSnapshot: BookingFinancialSnapshot(),
  createdAt: null,
  guestId: 'guest-1',
  guestName: 'Guest User',
  guestEmail: 'guest@example.test',
  propertyCity: 'Cairo',
  propertyAddress: 'Address',
  paymentWindowExpiresAt: null,
  receiptAttempts: 0,
  collectionStatus: 'AwaitingPayment',
);
