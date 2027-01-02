import 'dart:typed_data';

import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/navigation/floating_bottom_nav_bar.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/networking/api_error_handler.dart';
import 'package:egypto/core/networking/api_error_localizer.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/features/admin/presentation/screens/admin_workflows_screen.dart';
import 'package:egypto/features/admin/presentation/screens/admin_bookings_screen.dart';
import 'package:egypto/features/admin/presentation/widgets/admin_document_image.dart';
import 'package:egypto/features/bookings/data/models/property_details.dart';
import 'package:egypto/features/bookings/presentation/payment_status_label.dart';
import 'package:egypto/features/host_properties/screens/add_property_screen.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/screens/my_account_screen.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;

enum _AdminQueueKind { identity, properties, payments, manualPayments }

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({
    super.key,
    required this.profile,
    required this.onProfileChanged,
  });

  final UserProfileModel profile;
  final ValueChanged<UserProfileModel?> onProfileChanged;

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;

  void _openQueueDetails(
    BuildContext context,
    _AdminQueueKind kind,
    String id,
  ) async {
    if (kind == _AdminQueueKind.payments ||
        kind == _AdminQueueKind.manualPayments) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => BlocProvider.value(
            value: context.read<AdminCubit>(),
            child: AdminPaymentReviewScreen(
              bookingId: id,
              manualReview: kind == _AdminQueueKind.manualPayments,
            ),
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider.value(
          value: context.read<AdminCubit>(),
          child: _AdminReviewDetailsScreen(kind: kind, id: id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    return BlocProvider(
      create: (_) => getIt<AdminCubit>()
        ..loadPendingIdentity()
        ..loadPendingProperties()
        ..loadPendingPayments()
        ..loadAdminBookings(),
      child: Builder(
        builder: (context) {
          final screens = <Widget>[
            _AdminQueueScreen(
              kind: _AdminQueueKind.identity,
              onOpenDetails: (id) =>
                  _openQueueDetails(context, _AdminQueueKind.identity, id),
            ),
            _AdminQueueScreen(
              kind: _AdminQueueKind.properties,
              onOpenDetails: (id) =>
                  _openQueueDetails(context, _AdminQueueKind.properties, id),
            ),
            _AdminPaymentQueueScreen(
              onOpenDetails: (id, manualReview) => _openQueueDetails(
                context,
                manualReview
                    ? _AdminQueueKind.manualPayments
                    : _AdminQueueKind.payments,
                id,
              ),
            ),
            const AdminBookingsScreen(),
            AddPropertyScreen(
              profile: widget.profile,
              allowAdmin: true,
              onSubmitted: () {
                context.read<AdminCubit>().loadPendingProperties();
                setState(() => _currentIndex = 1);
              },
            ),
            MyAccountScreen(
              isActive: _currentIndex == 5,
              adminMode: true,
              onProfileChanged: widget.onProfileChanged,
            ),
          ];
          return Scaffold(
            body: Stack(
              children: [
                IndexedStack(index: _currentIndex, children: screens),
                Positioned(
                  left: 20.w,
                  right: 20.w,
                  bottom: MediaQuery.paddingOf(context).bottom + 16.h,
                  child: FloatingBottomNavBar(
                    currentIndex: _currentIndex,
                    onItemSelected: (index) =>
                        setState(() => _currentIndex = index),
                    items: [
                      FloatingBottomNavItem(
                        icon: const Icon(Icons.verified_user_outlined),
                        label: strings.adminIdentityTab,
                      ),
                      FloatingBottomNavItem(
                        icon: const Icon(Icons.apartment_rounded),
                        label: strings.adminPendingPropertiesTab,
                      ),
                      FloatingBottomNavItem(
                        icon: const Icon(Icons.receipt_long_rounded),
                        label: strings.adminPendingPaymentsTab,
                      ),
                      FloatingBottomNavItem(
                        icon: const Icon(Icons.event_note_rounded),
                        label: strings.adminBookingsTab,
                      ),
                      FloatingBottomNavItem(
                        icon: const Icon(Icons.add_home_work_outlined),
                        label: strings.addPropertyTitle,
                      ),
                      FloatingBottomNavItem(
                        icon: const Icon(Icons.account_circle_outlined),
                        label: strings.adminProfileTab,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: theme.scaffoldBackgroundColor,
          );
        },
      ),
    );
  }
}

class _AdminQueueScreen extends StatelessWidget {
  const _AdminQueueScreen({required this.kind, required this.onOpenDetails});

  final _AdminQueueKind kind;
  final ValueChanged<String> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final strings = S.of(context);
        final isIdentity = kind == _AdminQueueKind.identity;
        final page = isIdentity ? state.identityPage : state.propertiesPage;
        final loading = isIdentity
            ? state.identityLoading
            : state.propertiesLoading;
        final error = isIdentity ? state.identityError : state.propertiesError;
        final title = isIdentity
            ? strings.adminIdentityTitle
            : strings.adminPropertiesTitle;
        final emptyMessage = isIdentity
            ? strings.adminNoIdentityRequests
            : strings.adminNoPendingProperties;

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: isIdentity
                ? [
                    IconButton(
                      tooltip: strings.adminDashboardTitle,
                      onPressed: () {
                        final cubit = context.read<AdminCubit>();
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider.value(
                              value: cubit,
                              child: const AdminDashboardScreen(),
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.analytics_outlined),
                    ),
                  ]
                : null,
          ),
          body: _QueueContent(
            kind: kind,
            page: page,
            loading: loading,
            error: error,
            emptyMessage: emptyMessage,
            onRetry: () => _loadPage(context, kind),
            onRefresh: () => _loadPage(context, kind),
            onLoadMore: () => _loadPage(context, kind, append: true),
            onOpenDetails: onOpenDetails,
          ),
        );
      },
    );
  }

  Future<void> _loadPage(
    BuildContext context,
    _AdminQueueKind kind, {
    bool append = false,
  }) => kind == _AdminQueueKind.identity
      ? context.read<AdminCubit>().loadPendingIdentity(append: append)
      : context.read<AdminCubit>().loadPendingProperties(append: append);
}

class _AdminPaymentQueueScreen extends StatefulWidget {
  const _AdminPaymentQueueScreen({required this.onOpenDetails});

  final void Function(String, bool) onOpenDetails;

  @override
  State<_AdminPaymentQueueScreen> createState() =>
      _AdminPaymentQueueScreenState();
}

class _AdminPaymentQueueScreenState extends State<_AdminPaymentQueueScreen> {
  bool _manualReview = false;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final payments = _manualReview
            ? state.manualReviewPayments
            : state.payments;
        final loading = _manualReview
            ? state.manualReviewLoading
            : state.paymentsLoading;
        final error = _manualReview
            ? state.manualReviewError
            : state.paymentsError;
        final load = _manualReview
            ? context.read<AdminCubit>().loadManualReviewPayments
            : context.read<AdminCubit>().loadPendingPayments;
        if (loading && payments.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                _manualReview
                    ? strings.adminManualReviewTab
                    : strings.adminPendingPaymentsTab,
              ),
              actions: [_financialQueueAction(context, strings)],
            ),
            body: Column(
              children: [
                _queueSelector(context, strings),
                const Expanded(child: EgyptoLoadingScreen()),
              ],
            ),
          );
        }
        if (error != null && payments.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                _manualReview
                    ? strings.adminManualReviewTab
                    : strings.adminPendingPaymentsTab,
              ),
              actions: [_financialQueueAction(context, strings)],
            ),
            body: Column(
              children: [
                _queueSelector(context, strings),
                Expanded(
                  child: _AdminErrorView(
                    message: adminErrorMessage(
                      context,
                      error,
                      strings.adminLoadError,
                    ),
                    onRetry: load,
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _manualReview
                  ? strings.adminManualReviewTab
                  : strings.adminPendingPaymentsTab,
            ),
            actions: [_financialQueueAction(context, strings)],
          ),
          body: Column(
            children: [
              _queueSelector(context, strings),
              Expanded(
                child: EgyptoRefreshIndicator(
                  onRefresh: load,
                  child: payments.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.all(24.r),
                          children: [
                            SizedBox(height: 300.h),
                            Center(
                              child: Text(
                                _manualReview
                                    ? strings.adminManualReviewEmpty
                                    : strings.adminNoPendingPayments,
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 120.h),
                          itemCount:
                              payments.length +
                              (loading || error != null ? 1 : 0),
                          separatorBuilder: (_, _) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            if ((loading || error != null) && index == 0) {
                              if (loading) {
                                return const Center(
                                  child: EgyptoLoadingIndicator(
                                    size: 10,
                                    spacing: 5,
                                  ),
                                );
                              }
                              return Text(
                                adminErrorMessage(
                                  context,
                                  error,
                                  strings.adminLoadError,
                                ),
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              );
                            }
                            final itemIndex =
                                index - (loading || error != null ? 1 : 0);
                            final item = payments[itemIndex];
                            final id = _paymentBookingId(item);
                            final propertyRecord = _firstMap(item, const [
                              'property',
                              'propertyDetails',
                            ]);
                            final propertyId = _firstString(item, const [
                              'propertyId',
                              'propertyID',
                            ]);
                            final cachedProperty = propertyId == null
                                ? null
                                : state.bookingsPage?.items
                                      .where(
                                        (booking) =>
                                            booking.propertyId == propertyId,
                                      )
                                      .firstOrNull;
                            final property =
                                _firstString(item, const [
                                  'propertyTitle',
                                  'propertyName',
                                ]) ??
                                _firstString(propertyRecord ?? const {}, const [
                                  'title',
                                  'name',
                                ]) ??
                                _scalarString(item['title']) ??
                                cachedProperty?.propertyTitle;
                            final amount = _firstValue(item, const [
                              'grossAmount',
                              'totalAmount',
                              'paymentAmount',
                              'amount',
                            ]);
                            final submittedAt = _firstString(item, const [
                              'receiptSubmittedAt',
                              'receiptUploadedAt',
                              'paymentSubmittedAt',
                              'submittedAt',
                            ]);
                            final paymentStatus = _firstString(item, const [
                              'paymentStatus',
                              'paymentReviewStatus',
                              'receiptStatus',
                              'reviewStatus',
                            ]);
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: id == null
                                    ? null
                                    : () => widget.onOpenDetails(
                                        id,
                                        _manualReview,
                                      ),
                                child: Padding(
                                  padding: EdgeInsets.all(14.r),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              property ?? strings.notAvailable,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 17.sp,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                          const Icon(
                                            Icons.receipt_long_rounded,
                                            size: 22,
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 10.h),
                                      if (amount != null)
                                        Text(
                                          '${_formatAmount(amount)} ${strings.egp}',
                                          textDirection: TextDirection.ltr,
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      SizedBox(height: 10.h),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10.w,
                                          vertical: 7.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primaryContainer
                                              .withValues(alpha: 0.45),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                        child: Text(
                                          paymentStatusLabel(
                                            strings,
                                            paymentStatus ??
                                                'PendingPaymentReview',
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      if (submittedAt != null) ...[
                                        SizedBox(height: 10.h),
                                        Text(
                                          '${strings.adminSubmittedAt}: ${_formatPaymentSubmittedAt(submittedAt, Localizations.localeOf(context))}',
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _financialQueueAction(BuildContext context, S strings) => IconButton(
    tooltip: strings.adminFinancialQueueTitle,
    onPressed: () {
      final cubit = context.read<AdminCubit>();
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider.value(
            value: cubit,
            child: const AdminFinancialScreen(),
          ),
        ),
      );
    },
    icon: const Icon(Icons.account_balance_wallet_outlined),
  );

  Widget _queueSelector(BuildContext context, S strings) => Padding(
    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
    child: SegmentedButton<bool>(
      segments: [
        ButtonSegment<bool>(
          value: false,
          label: Text(strings.adminPendingPaymentsTab),
        ),
        ButtonSegment<bool>(
          value: true,
          label: Text(strings.adminManualReviewTab),
        ),
      ],
      selected: {_manualReview},
      onSelectionChanged: (selection) {
        final manualReview = selection.first;
        if (manualReview == _manualReview) return;
        setState(() => _manualReview = manualReview);
        if (manualReview) {
          context.read<AdminCubit>().loadManualReviewPayments();
        } else {
          context.read<AdminCubit>().loadPendingPayments();
        }
      },
    ),
  );
}

class AdminPaymentReviewScreen extends StatefulWidget {
  const AdminPaymentReviewScreen({
    super.key,
    required this.bookingId,
    required this.manualReview,
  });

  final String bookingId;
  final bool manualReview;

  @override
  State<AdminPaymentReviewScreen> createState() =>
      _AdminPaymentReviewScreenState();
}

class _AdminPaymentReviewScreenState extends State<AdminPaymentReviewScreen> {
  bool _reviewInFlight = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<AdminCubit>();
    cubit.loadPaymentReceipt(widget.bookingId);
    cubit.loadAdminBookingDetails(widget.bookingId, includeProperty: true);
  }

  Future<bool> _confirmAndReview(bool approve) async {
    if (_reviewInFlight) return false;
    _reviewInFlight = true;
    final strings = S.of(context);
    try {
      final ConfirmReceiptRequest? approvalRequest;
      String? rejectionReason;
      RejectManualFinancialReviewRequest? manualRejectionRequest;
      if (approve) {
        final actualAmount = await showDialog<double>(
          context: context,
          builder: (dialogContext) => const AdminPaymentApprovalDialog(),
        );
        approvalRequest = actualAmount == null
            ? null
            : ConfirmReceiptRequest(actualAmount: actualAmount);
        if (approvalRequest == null) return false;
      } else {
        approvalRequest = null;
        if (widget.manualReview) {
          manualRejectionRequest = await _promptManualReviewRejection(context);
          if (manualRejectionRequest == null) return false;
        } else {
          rejectionReason = await showDialog<String>(
            context: context,
            builder: (dialogContext) => const AdminPaymentRejectionDialog(),
          );
          if (rejectionReason == null) return false;
        }
      }
      if (!mounted) return false;
      final cubit = context.read<AdminCubit>();
      final success = switch ((widget.manualReview, approve)) {
        (false, true) => await cubit.approvePayment(
          widget.bookingId,
          approvalRequest!,
        ),
        (false, false) => await cubit.rejectPayment(
          widget.bookingId,
          rejectionReason!,
        ),
        (true, true) => await cubit.acceptManualReviewPayment(
          widget.bookingId,
          AcceptManualReviewRequest(
            acceptedAmount: approvalRequest!.actualAmount,
          ),
        ),
        (true, false) => await cubit.rejectManualReviewPayment(
          widget.bookingId,
          manualRejectionRequest!,
        ),
      };
      if (!mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? (approve
                      ? strings.adminApproveSuccess
                      : strings.adminRejectSuccess)
                : adminErrorMessage(
                    context,
                    cubit.state.actionError,
                    strings.adminActionError,
                  ),
          ),
        ),
      );
      if (success) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).pop(true);
        });
      }
      return success;
    } finally {
      _reviewInFlight = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final detail = state.paymentDetail;
        final bookingDetail = state.bookingDetail;
        final propertyDetails = state.paymentPropertyDetails;
        final receiptAvailable = detail?['receiptAvailable'] == true;
        final receiptBytes = detail?['receiptBytes'];
        final receiptContentType = detail?['contentType'];
        return Scaffold(
          appBar: AppBar(title: Text(strings.adminPaymentReviewTitle)),
          body: state.paymentDetailLoading
              ? const EgyptoLoadingScreen()
              : state.paymentDetailError != null
              ? _AdminErrorView(
                  message: adminErrorMessage(
                    context,
                    state.paymentDetailError,
                    strings.adminDetailsError,
                  ),
                  onRetry: () => context.read<AdminCubit>().loadPaymentReceipt(
                    widget.bookingId,
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                        children: [
                          if (bookingDetail != null) ...[
                            Card(
                              child: Padding(
                                padding: EdgeInsets.all(16.r),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      bookingDetail.propertyTitle.isNotEmpty
                                          ? bookingDetail.propertyTitle
                                          : strings.notAvailable,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    SizedBox(height: 14.h),
                                    _DetailValue(
                                      label: strings.guestNameLabel,
                                      value: bookingDetail.guestName.isNotEmpty
                                          ? bookingDetail.guestName
                                          : strings.notAvailable,
                                    ),
                                    _DetailValue(
                                      label: strings.hostNameLabel,
                                      value:
                                          _hostName(propertyDetails) ??
                                          strings.notAvailable,
                                    ),
                                    _DetailValue(
                                      label: strings.bookingCreatedAt,
                                      value: _formatAdminDate(
                                        context,
                                        bookingDetail.createdAt,
                                      ),
                                    ),
                                    _DetailValue(
                                      label: strings.checkInDate,
                                      value: _formatAdminDate(
                                        context,
                                        bookingDetail.checkInDate,
                                      ),
                                    ),
                                    _DetailValue(
                                      label: strings.checkOutDate,
                                      value: _formatAdminDate(
                                        context,
                                        bookingDetail.checkOutDate,
                                      ),
                                    ),
                                    _DetailValue(
                                      label: strings.grossAmountLabel,
                                      value:
                                          '${_formatAdminAmount(context, bookingDetail.financialSnapshot.grossAmount ?? 0)} ${strings.egp}',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                          if (receiptAvailable &&
                              receiptBytes is Uint8List) ...[
                            SizedBox(height: 12.h),
                            AdminPaymentReceiptDocument(
                              label: strings.paymentReceiptLabel,
                              bytes: receiptBytes,
                              contentType: receiptContentType is String
                                  ? receiptContentType
                                  : null,
                            ),
                          ] else
                            _DocumentMissingText(
                              message: strings.paymentReceiptMissing,
                            ),
                        ],
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: state.processing
                                    ? null
                                    : () => _confirmAndReview(false),
                                child: Text(strings.adminReject),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: FilledButton(
                                onPressed: state.processing
                                    ? null
                                    : () => _confirmAndReview(true),
                                child: Text(strings.adminApprove),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  String _formatAdminDate(BuildContext context, DateTime? date) {
    if (date == null) return S.of(context).notAvailable;
    return intl.DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date.toLocal());
  }

  String _formatAdminAmount(BuildContext context, double amount) =>
      intl.NumberFormat(
        '#,##0.00',
        Localizations.localeOf(context).toLanguageTag(),
      ).format(amount);
}

String? _hostName(PropertyDetails? property) {
  if (property == null) return null;
  final name = [property.hostFirstName, property.hostLastName]
      .whereType<String>()
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .join(' ')
      .trim();
  return name.isEmpty ? null : name;
}

class AdminPaymentApprovalDialog extends StatefulWidget {
  const AdminPaymentApprovalDialog({super.key});

  @override
  State<AdminPaymentApprovalDialog> createState() =>
      _AdminPaymentApprovalDialogState();
}

class _AdminPaymentApprovalDialogState
    extends State<AdminPaymentApprovalDialog> {
  final _amount = TextEditingController();
  final _focusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _amount.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    final normalized = _normalizeArabicDigits(_amount.text.trim());
    final amount = double.parse(normalized);
    Navigator.of(context).pop<double>(amount);
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return AlertDialog(
      title: Text(strings.receiptApprovalDetailsTitle),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: TextFormField(
            controller: _amount,
            focusNode: _focusNode,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: strings.actualAmountReceivedLabel,
            ),
            validator: (value) {
              final normalized = _normalizeArabicDigits(value?.trim() ?? '');
              final number = double.tryParse(normalized);
              return number == null || !number.isFinite || number <= 0
                  ? strings.invalidAmountNumber
                  : null;
            },
            onFieldSubmitted: (_) => _submit(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(strings.adminApprove)),
      ],
    );
  }
}

String _normalizeArabicDigits(String value) {
  const western = '0123456789';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  var normalized = value;
  for (var index = 0; index < western.length; index++) {
    normalized = normalized
        .replaceAll(arabic[index], western[index])
        .replaceAll(persian[index], western[index]);
  }
  return normalized.replaceAll('٫', '.').replaceAll('٬', '');
}

class AdminPaymentRejectionDialog extends StatefulWidget {
  const AdminPaymentRejectionDialog({super.key});

  @override
  State<AdminPaymentRejectionDialog> createState() =>
      _AdminPaymentRejectionDialogState();
}

class _AdminPaymentRejectionDialogState
    extends State<AdminPaymentRejectionDialog> {
  final _reason = TextEditingController();
  final _focusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _reason.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    Navigator.of(context).pop<String>(_reason.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return AlertDialog(
      title: Text(strings.adminReject),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _reason,
          focusNode: _focusNode,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: strings.receiptRejectionReason,
          ),
          validator: (value) =>
              value?.trim().isNotEmpty == true ? null : strings.requiredField,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(strings.adminReject)),
      ],
    );
  }
}

Future<RejectManualFinancialReviewRequest?> _promptManualReviewRejection(
  BuildContext context,
) async {
  final strings = S.of(context);
  final reason = TextEditingController();
  final formKey = GlobalKey<FormState>();
  try {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.adminReject),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: reason,
            autofocus: true,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: strings.receiptRejectionReason,
            ),
            validator: (value) =>
                value?.trim().isNotEmpty == true ? null : strings.requiredField,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() == true) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: Text(strings.adminReject),
          ),
        ],
      ),
    );
    if (confirmed != true) return null;
    return RejectManualFinancialReviewRequest(reason: reason.text.trim());
  } finally {
    reason.dispose();
  }
}

class _DocumentMissingText extends StatelessWidget {
  const _DocumentMissingText({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 24.h),
    child: Center(child: Text(message, textAlign: TextAlign.center)),
  );
}

class _QueueContent extends StatelessWidget {
  const _QueueContent({
    required this.kind,
    required this.page,
    required this.loading,
    required this.error,
    required this.emptyMessage,
    required this.onRetry,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onOpenDetails,
  });

  final _AdminQueueKind kind;
  final dynamic page;
  final bool loading;
  final Object? error;
  final String emptyMessage;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final ValueChanged<String> onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final items = page?.items as List<Map<String, dynamic>>? ?? const [];
    if (loading && page == null) {
      return const EgyptoLoadingScreen();
    }
    if (error != null && page == null) {
      return _AdminErrorView(
        message: adminErrorMessage(context, error, strings.adminLoadError),
        onRetry: onRetry,
      );
    }
    return EgyptoRefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 120.h),
        children: [
          if (error != null)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Text(
                adminErrorMessage(context, error, strings.adminLoadError),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (items.isEmpty)
            SizedBox(
              height: 340.h,
              child: Center(
                child: Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...items.map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _PendingRecordTile(
                  kind: kind,
                  record: item,
                  onTap: _recordId(item, kind) == null
                      ? null
                      : () => onOpenDetails(_recordId(item, kind)!),
                ),
              ),
            ),
          if (page?.hasNextPage == true)
            Center(
              child: OutlinedButton.icon(
                onPressed: loading ? null : onLoadMore,
                icon: loading
                    ? EgyptoLoadingIndicator(
                        size: 7,
                        spacing: 3,
                        color: Theme.of(context).colorScheme.onPrimary,
                      )
                    : const Icon(Icons.expand_more_rounded),
                label: Text(strings.loadMore),
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingRecordTile extends StatelessWidget {
  const _PendingRecordTile({
    required this.kind,
    required this.record,
    required this.onTap,
  });

  final _AdminQueueKind kind;
  final Map<String, dynamic> record;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    final isIdentity = kind == _AdminQueueKind.identity;
    final title = _firstString(
      record,
      isIdentity
          ? const ['fullName', 'name', 'email']
          : const ['title', 'name'],
    );
    final fallback = isIdentity
        ? strings.adminIdentityTab
        : strings.adminPendingPropertiesTab;
    final image = _imageEntries(record).firstOrNull;
    final subtitle = _firstString(
      record,
      isIdentity
          ? const ['email', 'identityVerificationStatus', 'status']
          : const ['city', 'status'],
    );
    final price = record['nightlyPrice'];
    final createdAt = record['createdAt'];

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Row(
            children: [
              _RecordImage(path: image?.$2, size: 76.w),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? fallback,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 15.sp,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                    if (price != null || createdAt != null) ...[
                      SizedBox(height: 5.h),
                      Text(
                        [
                          if (price != null) '$price ${strings.egp}',
                          if (createdAt != null) _formatDate(createdAt),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminReviewDetailsScreen extends StatefulWidget {
  const _AdminReviewDetailsScreen({required this.kind, required this.id});

  final _AdminQueueKind kind;
  final String id;

  @override
  State<_AdminReviewDetailsScreen> createState() =>
      _AdminReviewDetailsScreenState();
}

class _AdminReviewDetailsScreenState extends State<_AdminReviewDetailsScreen> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<AdminCubit>();
    if (widget.kind == _AdminQueueKind.identity) {
      cubit.loadIdentityDetails(widget.id);
    } else {
      cubit.loadPropertyDetails(widget.id);
    }
  }

  Future<void> _review(bool approve) async {
    final strings = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(approve ? strings.adminApprove : strings.adminReject),
        content: Text(
          approve
              ? strings.adminApproveConfirmation
              : strings.adminRejectConfirmation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(approve ? strings.adminApprove : strings.adminReject),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final cubit = context.read<AdminCubit>();
    final identity = widget.kind == _AdminQueueKind.identity;
    final succeeded = identity
        ? approve
              ? await cubit.approveIdentity(widget.id)
              : await cubit.rejectIdentity(widget.id)
        : approve
        ? await cubit.approveProperty(widget.id)
        : await cubit.rejectProperty(widget.id);
    if (!mounted) return;
    if (!succeeded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            adminErrorMessage(
              context,
              cubit.state.actionError,
              S.of(context).adminActionError,
            ),
          ),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          approve
              ? S.of(context).adminApproveSuccess
              : S.of(context).adminRejectSuccess,
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final title = widget.kind == _AdminQueueKind.identity
        ? strings.identityFlowTitle
        : strings.adminPendingPropertiesTab;
    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final detail = state.detail;
        final identityDetails = state.identityDetails;
        final hasDetails = widget.kind == _AdminQueueKind.identity
            ? identityDetails != null
            : detail != null;
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: state.detailLoading
              ? const EgyptoLoadingScreen()
              : !hasDetails
              ? _AdminErrorView(
                  message:
                      state.detailError?.errorType ==
                              AppErrorType.unauthorized ||
                          state.detailError?.errorType == AppErrorType.forbidden
                      ? strings.adminUnauthorized
                      : strings.adminDetailsError,
                  onRetry: () {
                    if (widget.kind == _AdminQueueKind.identity) {
                      context.read<AdminCubit>().loadIdentityDetails(widget.id);
                    } else {
                      context.read<AdminCubit>().loadPropertyDetails(widget.id);
                    }
                  },
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
                        children: [
                          Text(
                            strings.adminReviewDetails,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SizedBox(height: 12.h),
                          if (widget.kind == _AdminQueueKind.identity &&
                              identityDetails != null) ...[
                            if (identityDetails.fullName.isNotEmpty)
                              _DetailValue(
                                label: strings.fullName,
                                value: identityDetails.fullName,
                              ),
                            if (identityDetails.email != null)
                              _DetailValue(
                                label: strings.email,
                                value: identityDetails.email!,
                              ),
                            if (identityDetails.status != null)
                              _DetailValue(
                                label: strings.identityVerification,
                                value: identityDetails.status!,
                              ),
                            if (identityDetails.submittedAt != null)
                              _DetailValue(
                                label: strings.adminSubmittedAt,
                                value: _formatDate(
                                  identityDetails.submittedAt!
                                      .toIso8601String(),
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.only(top: 10.h, bottom: 12.h),
                              child: AdminIdentityDocumentsSection(
                                documents: identityDetails.documents,
                                loadImage: context
                                    .read<AdminCubit>()
                                    .loadIdentityDocumentImage,
                              ),
                            ),
                          ] else if (detail != null) ...[
                            ..._imageEntries(detail).map(
                              (entry) => Padding(
                                padding: EdgeInsets.only(bottom: 12.h),
                                child: _DetailImage(
                                  label: _fieldLabel(context, entry.$1),
                                  path: entry.$2,
                                ),
                              ),
                            ),
                            ..._flatten(detail)
                                .where((entry) {
                                  final key = entry.$1.toLowerCase();
                                  return !_isImageField(key) &&
                                      entry.$2.isNotEmpty;
                                })
                                .map(
                                  (entry) => Card(
                                    child: ListTile(
                                      title: Text(
                                        _fieldLabel(context, entry.$1),
                                      ),
                                      subtitle: SelectableText(entry.$2),
                                    ),
                                  ),
                                ),
                          ],
                        ],
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: state.processing
                                    ? null
                                    : () => _review(false),
                                icon: const Icon(Icons.close_rounded),
                                label: Text(strings.adminReject),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: state.processing
                                    ? null
                                    : () => _review(true),
                                icon: state.processing
                                    ? SizedBox.square(
                                        dimension: 16.sp,
                                        child: EgyptoLoadingIndicator(
                                          size: 4,
                                          spacing: 1,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimary,
                                        ),
                                      )
                                    : const Icon(Icons.check_rounded),
                                label: Text(strings.adminApprove),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.darkGlow,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _DetailImage extends StatelessWidget {
  const _DetailImage({required this.label, required this.path});

  final String label;
  final String path;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsetsDirectional.only(start: 4.w, bottom: 6.h),
        child: Text(label, style: Theme.of(context).textTheme.titleSmall),
      ),
      GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => Dialog.fullscreen(
            child: Stack(
              children: [
                Center(
                  child: InteractiveViewer(
                    child: Image.network(
                      _imageUrl(path),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined, size: 64),
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 16,
                  end: 16,
                  child: IconButton.filledTonal(
                    onPressed: () => Navigator.pop(context),
                    tooltip: S.of(context).back,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ],
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: Image.network(
            _imageUrl(path),
            width: double.infinity,
            height: 230.h,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              height: 150.h,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
      ),
    ],
  );
}

class _DetailValue extends StatelessWidget {
  const _DetailValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(title: Text(label), subtitle: SelectableText(value)),
  );
}

class _RecordImage extends StatelessWidget {
  const _RecordImage({required this.path, required this.size});

  final String? path;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(6.r),
      child: SizedBox.square(
        dimension: size,
        child: path == null
            ? ColoredBox(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.apartment_rounded,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            : Image.network(
                _imageUrl(path!),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
      ),
    );
  }
}

class _AdminErrorView extends StatelessWidget {
  const _AdminErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_outlined,
            size: 42.sp,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          SizedBox(height: 12.h),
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

String adminErrorMessage(BuildContext context, Object? error, String fallback) {
  final strings = S.of(context);
  if (error is AppException) {
    if (error.errorType == AppErrorType.rateLimited) {
      return error.localizedMessage(context);
    }
    error = error.errorType;
  }
  if (error is! AppErrorType) return fallback;
  return switch (error) {
    AppErrorType.unauthorized => strings.adminSessionExpired,
    AppErrorType.forbidden => strings.adminUnauthorized,
    AppErrorType.network || AppErrorType.timeout => strings.adminNetworkError,
    AppErrorType.notFound => strings.adminNotFoundError,
    AppErrorType.conflict => strings.adminConflictError,
    AppErrorType.validation ||
    AppErrorType.invalidUpload => strings.adminValidationError,
    AppErrorType.rateLimited => localizedRateLimitMessage(context),
    AppErrorType.server => strings.adminServerError,
    AppErrorType.profileUnavailable || AppErrorType.unknown => fallback,
  };
}

String? _recordId(Map<String, dynamic> record, _AdminQueueKind kind) {
  final value = kind == _AdminQueueKind.identity
      ? record['userId']
      : record['id'];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

String? _paymentBookingId(Map<String, dynamic> payment) {
  for (final key in ['bookingId', 'id']) {
    final value = payment[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  final booking = _firstMap(payment, const ['booking']);
  final id = booking?['id'];
  return id is String && id.trim().isNotEmpty ? id.trim() : null;
}

String? _firstString(Map<String, dynamic> record, List<String> keys) {
  for (final key in keys) {
    final value = record[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is num) return value.toString();
    if (value is Map) {
      final nested = _firstString(Map<String, dynamic>.from(value), const [
        'fullName',
        'displayName',
        'name',
        'email',
        'title',
        'url',
        'viewUrl',
        'fileUrl',
        'path',
        'id',
      ]);
      if (nested != null) return nested;
    }
  }
  for (final value in record.values) {
    if (value is Map) {
      final nested = _firstString(Map<String, dynamic>.from(value), keys);
      if (nested != null) return nested;
    }
  }
  return null;
}

String? _scalarString(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}

Object? _firstValue(Map<String, dynamic> record, List<String> keys) {
  for (final key in keys) {
    final value = record[key];
    if (value is String || value is num) return value;
    if (value is Map) {
      final nested = _firstValue(Map<String, dynamic>.from(value), keys);
      if (nested != null) return nested;
    }
  }
  for (final value in record.values) {
    if (value is Map) {
      final nested = _firstValue(Map<String, dynamic>.from(value), keys);
      if (nested != null) return nested;
    }
  }
  return null;
}

Map<String, dynamic>? _firstMap(
  Map<String, dynamic> record,
  List<String> keys,
) {
  for (final key in keys) {
    final value = record[key];
    if (value is Map) return Map<String, dynamic>.from(value);
  }
  for (final value in record.values) {
    if (value is Map) {
      final nested = _firstMap(Map<String, dynamic>.from(value), keys);
      if (nested != null) return nested;
    }
  }
  return null;
}

String _formatAmount(Object amount) {
  if (amount is num) return amount.toStringAsFixed(2);
  final parsed = num.tryParse(amount.toString());
  return parsed?.toStringAsFixed(2) ?? amount.toString();
}

List<(String, String)> _imageEntries(Map<String, dynamic> record) =>
    _flatten(record)
        .where(
          (entry) =>
              _isImageField(entry.$1.toLowerCase()) &&
              entry.$2.trim().isNotEmpty,
        )
        .toList(growable: false);

List<(String, String)> _flatten(Map<String, dynamic> record) {
  final entries = <(String, String)>[];
  void visit(String prefix, Object? value) {
    if (value is Map) {
      for (final entry in value.entries) {
        visit(
          prefix.isEmpty ? entry.key.toString() : '$prefix.${entry.key}',
          entry.value,
        );
      }
    } else if (value is List) {
      for (var index = 0; index < value.length; index++) {
        visit('$prefix ${index + 1}', value[index]);
      }
    } else if (value != null) {
      entries.add((prefix, value.toString()));
    }
  }

  for (final entry in record.entries) {
    visit(entry.key, entry.value);
  }
  return entries;
}

bool _isImageField(String key) =>
    key.contains('image') ||
    key.contains('photo') ||
    key.contains('selfie') ||
    key.contains('front') ||
    key.contains('back') ||
    key.contains('document');

String _imageUrl(String path) {
  return ApiConstants.resolveMediaUrl(path) ??
      resolveAdminDocumentUrl(path) ??
      '';
}

String _formatDate(Object value) {
  final date = DateTime.tryParse(value.toString());
  return date == null
      ? value.toString()
      : intl.DateFormat.yMMMd().format(date.toLocal());
}

String _formatPaymentSubmittedAt(String value, Locale locale) {
  final date = DateTime.tryParse(value);
  return date == null
      ? value
      : intl.DateFormat.yMMMd(locale.toString())
            .add_jm()
            .format(date.toLocal());
}

String _fieldLabel(BuildContext context, String key) {
  final normalized = key.split('.').last.replaceAll(RegExp(r'\s\d+$'), '');
  final lowerKey = key.toLowerCase();
  if (normalized.toLowerCase() == 'status') {
    if (lowerKey.startsWith('booking.')) {
      return S.of(context).adminBookingStatusLabel;
    }
    if (lowerKey.contains('payment') || lowerKey.contains('receipt')) {
      return S.of(context).adminPaymentStatusLabel;
    }
    return S.of(context).adminStatusLabel;
  }
  switch (normalized.toLowerCase()) {
    case 'title':
    case 'propertytitle':
    case 'propertyname':
      return S.of(context).adminPropertyLabel;
    case 'bookingid':
    case 'bookingreference':
      return S.of(context).bookingReferenceLabel;
    case 'guestname':
    case 'guestfullname':
    case 'guestdisplayname':
      return S.of(context).guestNameLabel;
    case 'guestemail':
      return S.of(context).adminGuestEmailLabel;
    case 'paymentstatus':
    case 'paymentreviewstatus':
    case 'receiptstatus':
    case 'reviewstatus':
      return S.of(context).adminPaymentStatusLabel;
    case 'bookingstatus':
      return S.of(context).adminBookingStatusLabel;
    case 'grossamount':
    case 'totalamount':
    case 'paymentamount':
    case 'amount':
      return S.of(context).grossAmountLabel;
    case 'receiptsubmittedat':
    case 'receiptuploadedat':
    case 'paymentsubmittedat':
    case 'submittedat':
      return S.of(context).adminSubmittedAt;
    case 'description':
      return S.of(context).propertyDescriptionLabel;
    case 'city':
      return S.of(context).cityLabel;
    case 'nightlyprice':
      return S.of(context).nightlyPriceLabel;
    case 'beds':
      return S.of(context).bedsLabel;
    case 'rooms':
      return S.of(context).roomsLabel;
    case 'guests':
      return S.of(context).guestsLabel;
    case 'bathrooms':
      return S.of(context).bathroomsLabel;
    case 'email':
      return S.of(context).email;
    case 'firstname':
    case 'lastname':
      return S.of(context).fullName;
    case 'identityverificationstatus':
      return S.of(context).identityVerification;
    case 'createdat':
      return S.of(context).adminReference;
    default:
      return normalized
          .replaceAllMapped(
            RegExp(r'([a-z])([A-Z])'),
            (match) => '${match[1]} ${match[2]}',
          )
          .replaceAll('_', ' ');
  }
}
