import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/auth/login/persentation/cubit/login_cubit.dart';
import 'package:egypto/features/auth/login/persentation/login_screen.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/presentation/booking_status_label.dart';
import 'package:egypto/features/bookings/presentation/booking_error_localizer.dart';
import 'package:egypto/features/bookings/presentation/cubit/host_bookings_cubit.dart';
import 'package:egypto/features/bookings/presentation/payment_status_label.dart';
import 'package:egypto/features/bookings/presentation/widgets/booking_cover_image.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/my_account/presentation/cubit/my_account_cubit.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' as intl;

class HostBookingsScreen extends StatelessWidget {
  const HostBookingsScreen({super.key, this.profile, this.onProfileChanged});

  final UserProfileModel? profile;
  final ValueChanged<UserProfileModel?>? onProfileChanged;

  @override
  Widget build(BuildContext context) {
    final currentProfile = profile;
    if (currentProfile == null) {
      return Scaffold(
        appBar: AppBar(title: Text(S.of(context).hostBookingsTitle)),
        body: _HostBookingsLoginRequired(onLogin: () => _openLogin(context)),
      );
    }
    if (currentProfile.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(S.of(context).hostBookingsTitle)),
        body: Center(child: Text(S.of(context).hostBookingsUnauthorized)),
      );
    }
    if (!currentProfile.isHost) {
      return Scaffold(
        appBar: AppBar(title: Text(S.of(context).hostBookingsTitle)),
        body: Center(child: Text(S.of(context).hostBookingsUnauthorized)),
      );
    }
    return BlocProvider(
      create: (_) => getIt<HostBookingsCubit>()..loadFirstPage(),
      child: const _HostBookingsView(),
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

class _HostBookingsLoginRequired extends StatelessWidget {
  const _HostBookingsLoginRequired({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final theme = Theme.of(context);
    return SafeArea(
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
    );
  }
}

class _HostBookingsView extends StatefulWidget {
  const _HostBookingsView();

  @override
  State<_HostBookingsView> createState() => _HostBookingsViewState();
}

class _HostBookingsViewState extends State<_HostBookingsView> {
  final _statusController = TextEditingController();
  BookingDecisionResponse? _shownDecision;
  Object? _shownError;

  @override
  void dispose() {
    _statusController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<HostBookingsCubit, HostBookingsState>(
    listenWhen: (_, state) =>
        state is HostBookingsLoaded &&
        ((state.lastDecision != null &&
                !identical(state.lastDecision, _shownDecision)) ||
            (state.operationError != null &&
                !identical(state.operationError, _shownError))),
    listener: (context, state) {
      if (state is! HostBookingsLoaded) return;
      if (state.operationError != null &&
          !identical(state.operationError, _shownError)) {
        _shownError = state.operationError;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(_errorMessage(context, state.operationError!)),
            ),
          );
        return;
      }
      if (state.lastDecision == null) return;
      _shownDecision = state.lastDecision;
      final decision = state.lastDecision!;
      final status = _bookingStatus(context, decision.status);
      final payment = paymentStatusLabel(S.of(context), decision.paymentStatus);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(S.of(context).hostDecisionSuccess(status, payment)),
          ),
        );
    },
    child: Scaffold(
      appBar: AppBar(title: Text(S.of(context).hostBookingsTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 2.h),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _statusController,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        labelText: S.of(context).hostBookingStatusLabel,
                        hintText: S.of(context).hostBookingStatusHint,
                        prefixIcon: const Icon(Icons.filter_list_rounded),
                      ),
                      onSubmitted: (value) => context
                          .read<HostBookingsCubit>()
                          .loadFirstPage(status: value),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  IconButton.filledTonal(
                    tooltip: S.of(context).applyStatusFilter,
                    onPressed: () => context
                        .read<HostBookingsCubit>()
                        .loadFirstPage(status: _statusController.text),
                    icon: const Icon(Icons.search_rounded),
                  ),
                  IconButton(
                    tooltip: S.of(context).clearStatusFilter,
                    onPressed: () {
                      _statusController.clear();
                      context.read<HostBookingsCubit>().loadFirstPage(
                        status: '',
                      );
                    },
                    icon: const Icon(Icons.clear_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<HostBookingsCubit, HostBookingsState>(
                builder: (context, state) => switch (state) {
                  HostBookingsLoading() => const Center(
                    child: EgyptoLoadingScreen(),
                  ),
                  HostBookingsFailure(:final error) => _HostBookingsError(
                    message: _errorMessage(context, error),
                    onRetry: () =>
                        context.read<HostBookingsCubit>().loadFirstPage(),
                  ),
                  HostBookingsLoaded(
                    :final page,
                    :final isLoadingMore,
                    :final loadMoreError,
                    :final actingBookingId,
                  ) =>
                    page.items.isEmpty
                        ? EgyptoRefreshIndicator(
                            onRefresh: () => context
                                .read<HostBookingsCubit>()
                                .loadFirstPage(),
                            child: ListView(
                              padding: EdgeInsets.all(24.r),
                              children: [
                                SizedBox(height: 130.h),
                                Center(
                                  child: loadMoreError == null
                                      ? Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.event_note_outlined,
                                              size: 82.sp,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                            SizedBox(height: 22.h),
                                            Text(
                                              S.of(context).bookingsEmptyTitle,
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            SizedBox(height: 10.h),
                                            Text(
                                              S
                                                  .of(context)
                                                  .bookingsEmptyDescription,
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyLarge
                                                  ?.copyWith(
                                                    height: 1.5,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        )
                                      : Column(
                                          children: [
                                            Text(
                                              _errorMessage(
                                                context,
                                                loadMoreError,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                ),
                                if (isLoadingMore)
                                  const Center(
                                    child: EgyptoLoadingIndicator(
                                      size: 10,
                                      spacing: 5,
                                    ),
                                  )
                                else if (loadMoreError != null)
                                  TextButton.icon(
                                    onPressed: () {
                                      final cubit = context
                                          .read<HostBookingsCubit>();
                                      if (page.hasNextPage) {
                                        cubit.loadNextPage();
                                      } else {
                                        cubit.loadFirstPage();
                                      }
                                    },
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: Text(S.of(context).retry),
                                  )
                                else if (page.hasNextPage)
                                  TextButton.icon(
                                    onPressed: () => context
                                        .read<HostBookingsCubit>()
                                        .loadNextPage(),
                                    icon: const Icon(Icons.expand_more_rounded),
                                    label: Text(S.of(context).loadMore),
                                  ),
                              ],
                            ),
                          )
                        : EgyptoRefreshIndicator(
                            onRefresh: () => context
                                .read<HostBookingsCubit>()
                                .loadFirstPage(),
                            child: ListView.separated(
                              padding: EdgeInsets.fromLTRB(
                                16.w,
                                14.h,
                                16.w,
                                28.h,
                              ),
                              itemCount:
                                  page.items.length +
                                  (page.hasNextPage ||
                                          isLoadingMore ||
                                          loadMoreError != null
                                      ? 1
                                      : 0),
                              separatorBuilder: (_, _) =>
                                  SizedBox(height: 12.h),
                              itemBuilder: (context, index) {
                                if (index < page.items.length) {
                                  final request = page.items[index];
                                  final isActing =
                                      actingBookingId == request.id;
                                  final canDecide =
                                      request.status?.trim().toLowerCase() ==
                                      'pending';
                                  return _HostRequestCard(
                                    request: request,
                                    isActing: isActing,
                                    actionsDisabled: actingBookingId != null,
                                    canDecide: canDecide,
                                    onAccept: () => _confirmDecision(
                                      context,
                                      request,
                                      accept: true,
                                    ),
                                    onReject: () => _confirmDecision(
                                      context,
                                      request,
                                      accept: false,
                                    ),
                                  );
                                }
                                if (loadMoreError != null) {
                                  return TextButton.icon(
                                    onPressed: () {
                                      final cubit = context
                                          .read<HostBookingsCubit>();
                                      if (page.hasNextPage) {
                                        cubit.loadNextPage();
                                      } else {
                                        cubit.loadFirstPage();
                                      }
                                    },
                                    icon: const Icon(Icons.refresh_rounded),
                                    label: Text(S.of(context).retry),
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
                                        .read<HostBookingsCubit>()
                                        .loadNextPage(),
                                    icon: const Icon(Icons.expand_more_rounded),
                                    label: Text(S.of(context).loadMore),
                                  ),
                                );
                              },
                            ),
                          ),
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _confirmDecision(
    BuildContext context,
    HostBookingRequest request, {
    required bool accept,
  }) async {
    final strings = S.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          accept ? strings.acceptBookingTitle : strings.rejectBookingTitle,
        ),
        content: Text(
          accept
              ? strings.acceptBookingConfirmation
              : strings.rejectBookingConfirmation,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: accept
                ? null
                : FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
            child: Text(accept ? strings.acceptBooking : strings.rejectBooking),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    final cubit = context.read<HostBookingsCubit>();
    if (accept) {
      await cubit.accept(request.id);
    } else {
      await cubit.reject(request.id);
    }
  }
}

class _HostRequestCard extends StatelessWidget {
  const _HostRequestCard({
    required this.request,
    required this.isActing,
    required this.actionsDisabled,
    required this.canDecide,
    required this.onAccept,
    required this.onReject,
  });

  final HostBookingRequest request;
  final bool isActing;
  final bool actionsDisabled;
  final bool canDecide;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(15.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (request.coverImageUrl != null) ...[
              BookingCoverImage(
                path: request.coverImageUrl,
                width: 88.w,
                height: 72.h,
              ),
              SizedBox(height: 8.h),
            ],
            Text(
              request.propertyTitle,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4.h),
            Text(
              '${strings.bookingStatusLabel}: ${bookingStatusLabel(strings, request.status)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('${strings.guestNameLabel}: ${request.guestName}'),
            SizedBox(height: 8.h),
            Text(
              '${strings.checkInDate}: ${_date(context, request.checkInDate)}',
            ),
            SizedBox(height: 4.h),
            Text(
              '${strings.checkOutDate}: ${_date(context, request.checkOutDate)}',
            ),
            if (request.numberOfNights != null) ...[
              SizedBox(height: 4.h),
              Text('${strings.bookingNightsLabel}: ${request.numberOfNights}'),
            ],
            if (request.grossAmount != null) ...[
              SizedBox(height: 8.h),
              Text(
                '${strings.grossAmountLabel}: ${_money(context, request.grossAmount!)} ${strings.egp}',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
            if (request.createdAt != null) ...[
              SizedBox(height: 4.h),
              Text(
                '${strings.bookingCreatedAt}: ${_dateTime(context, request.createdAt!)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12.sp,
                ),
              ),
            ],
            if (canDecide) ...[
              SizedBox(height: 14.h),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: actionsDisabled ? null : onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: Text(strings.rejectBooking),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: FilledButton(
                      onPressed: actionsDisabled ? null : onAccept,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.darkGlow,
                      ),
                      child: isActing
                          ? SizedBox(
                              child: EgyptoLoadingIndicator(
                                size: 7,
                                spacing: 3,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            )
                          : Text(strings.acceptBooking),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HostBookingsError extends StatelessWidget {
  const _HostBookingsError({required this.message, required this.onRetry});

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
