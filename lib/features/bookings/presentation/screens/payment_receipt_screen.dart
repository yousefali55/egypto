import 'dart:async';

import 'package:egypto/core/navigation/screens/main_navigation_screen.dart';
import 'package:egypto/core/theming/app_colors.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_error.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_file.dart';
import 'package:egypto/features/bookings/presentation/booking_error_localizer.dart';
import 'package:egypto/features/bookings/presentation/booking_status_label.dart';
import 'package:egypto/features/bookings/presentation/cubit/guest_booking_cubit.dart';
import 'package:egypto/features/bookings/presentation/payment_status_label.dart';
import 'package:egypto/features/bookings/presentation/screens/payment_receipt_success_screen.dart';
import 'package:egypto/features/bookings/presentation/widgets/booking_cover_image.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:intl/intl.dart' as intl;

class PaymentReceiptScreen extends StatefulWidget {
  const PaymentReceiptScreen({super.key, required this.booking, this.profile});

  final BookingDetails booking;
  final UserProfileModel? profile;

  @override
  State<PaymentReceiptScreen> createState() => _PaymentReceiptScreenState();
}

class _PaymentReceiptScreenState extends State<PaymentReceiptScreen> {
  final ImagePicker _picker = ImagePicker();
  PaymentReceiptFile? _selected;
  bool _pickingImage = false;
  Timer? _expirationTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _startExpirationTimer();
  }

  void _startExpirationTimer() {
    _expirationTimer?.cancel();
    final expiry = widget.booking.expiresAt;
    if (expiry == null || !DateTime.now().isBefore(expiry)) return;
    _expirationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
      if (!DateTime.now().isBefore(expiry)) _expirationTimer?.cancel();
    });
  }

  @override
  void dispose() {
    _expirationTimer?.cancel();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_pickingImage || _isUploading(context)) return;
    setState(() => _pickingImage = true);
    String fileName = '';
    String extension = '';
    try {
      final platform = ImagePickerPlatform.instance;
      if (platform is ImagePickerAndroid) {
        platform.useAndroidPhotoPicker = true;
      }

      XFile? image;
      try {
        image = await _picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 90,
          maxWidth: 2400,
        );
      } on PlatformException catch (error) {
        final failure =
            error.code.toLowerCase().contains('denied') ||
                error.code.toLowerCase().contains('permission')
            ? PaymentReceiptFailure.galleryPermissionDenied
            : PaymentReceiptFailure.galleryAccess;
        _logGalleryFailure(failure, error, fileName: '', extension: '');
        if (mounted) _showReceiptError(failure);
        return;
      } on Object catch (error) {
        _logGalleryFailure(
          PaymentReceiptFailure.galleryAccess,
          error,
          fileName: '',
          extension: '',
        );
        if (mounted) {
          _showReceiptError(PaymentReceiptFailure.galleryAccess);
        }
        return;
      }
      if (image == null) return;

      fileName = _safeFileName(image.name);
      extension = _fileExtension(fileName);
      _logGallerySelection(fileName, extension);
      final receipt = await PaymentReceiptFile.fromXFile(image);
      _logReceiptFile(receipt);
      if (!mounted) return;
      setState(() => _selected = receipt);
    } on PaymentReceiptException catch (error) {
      _logReceiptFailure(error);
      if (mounted) _showReceiptError(error.failure);
    } on Object catch (error) {
      _logGalleryFailure(
        PaymentReceiptFailure.fileRead,
        error,
        fileName: fileName,
        extension: extension,
      );
      if (mounted) {
        _showReceiptError(PaymentReceiptFailure.fileRead);
      }
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _submit() async {
    if (_isUploading(context)) return;
    final receipt = _selected;
    if (receipt == null) {
      _showMessage(S.of(context).paymentReceiptSelectFirst);
      return;
    }
    final cubit = context.read<BookingDetailsCubit>();
    final currentState = cubit.state;
    if (currentState is BookingDetailsLoaded &&
        !isPaymentReceiptUploadEligible(currentState.booking, now: _now)) {
      final booking = currentState.booking;
      final message = isPaymentReceiptAwaitingReview(booking)
          ? S.of(context).paymentReceiptSubmitted
          : S.of(context).paymentReceiptNotEligibleError;
      _showMessage(message);
      return;
    }
    final success = await cubit.submitReceipt(
      bookingId: widget.booking.id,
      receipt: receipt,
    );
    if (!mounted) return;
    if (success) {
      final state = cubit.state;
      final navigator = Navigator.of(context);
      navigator.pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => PaymentReceiptSuccessScreen(
            booking: widget.booking,
            onOpenBookings: () => navigator.pushAndRemoveUntil<void>(
              MaterialPageRoute<void>(
                builder: (_) => const MainNavigationScreen(initialIndex: 2),
              ),
              (route) => false,
            ),
            statusRefreshError: state is BookingDetailsLoaded
                ? state.statusRefreshError
                : null,
          ),
        ),
      );
    } else {
      final state = cubit.state;
      final failure = state is BookingDetailsLoaded ? state.uploadError : null;
      if (failure is PaymentReceiptException) {
        _showReceiptError(failure.failure);
      } else {
        _showReceiptError(PaymentReceiptFailure.unknown);
      }
    }
  }

  bool _isUploading(BuildContext context) {
    final state = context.read<BookingDetailsCubit>().state;
    return state is BookingDetailsLoaded &&
        (state.uploading || state.receiptSubmitted);
  }

  void _logGallerySelection(String name, String extension) {
    if (kDebugMode) {
      debugPrint(
        '[PaymentReceipt] gallery selected file=${_safeFileName(name)} '
        'extension=$extension',
      );
    }
  }

  void _logReceiptFile(PaymentReceiptFile receipt) {
    if (kDebugMode) {
      debugPrint(
        '[PaymentReceipt] image ready file=${_safeFileName(receipt.fileName)} '
        'extension=${receipt.fileExtension} size=${receipt.sizeInBytes} '
        'mime=${receipt.mimeType}',
      );
    }
  }

  void _logReceiptFailure(PaymentReceiptException error) {
    if (!kDebugMode) return;
    debugPrint(
      '[PaymentReceipt] image rejected failure=${error.failure.name} '
      'file=${_safeFileName(error.fileName ?? '')} '
      'extension=${error.fileExtension ?? 'unknown'} '
      'size=${error.fileSize ?? 'unknown'} '
      'mime=${error.mimeType ?? 'unknown'}',
    );
  }

  void _logGalleryFailure(
    PaymentReceiptFailure failure,
    Object error, {
    required String fileName,
    required String extension,
  }) {
    if (!kDebugMode) return;
    final code = error is PlatformException ? error.code : error.runtimeType;
    debugPrint(
      '[PaymentReceipt] gallery failure=${failure.name} '
      'file=${_safeFileName(fileName)} extension=$extension code=$code',
    );
  }

  String _safeFileName(String fileName) =>
      fileName.replaceAll(RegExp(r'[\r\n]'), '_');

  String _fileExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot < 0 ? '' : fileName.substring(dot + 1).toLowerCase();
  }

  String _dateTime(BuildContext context, DateTime value) =>
      intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
          .add_jm()
          .format(value.toLocal());

  String _formatDate(BuildContext context, DateTime? date) => date == null
      ? S.of(context).notAvailable
      : intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
            .format(date.toLocal());

  String _formatAmount(BuildContext context, double amount) =>
      intl.NumberFormat(
        '#,##0.00',
        Localizations.localeOf(context).toLanguageTag(),
      ).format(amount);

  void _showReceiptError(PaymentReceiptFailure failure) {
    final strings = S.of(context);
    final message = switch (failure) {
      PaymentReceiptFailure.galleryPermissionDenied =>
        strings.paymentGalleryPermissionDenied,
      PaymentReceiptFailure.galleryAccess => strings.paymentGalleryAccessError,
      PaymentReceiptFailure.unsupportedFormat =>
        strings.paymentReceiptFormatError,
      PaymentReceiptFailure.fileTooLarge => strings.paymentReceiptSizeError,
      PaymentReceiptFailure.fileRead => strings.paymentReceiptFileReadError,
      PaymentReceiptFailure.multipartConstruction =>
        strings.paymentReceiptMultipartError,
      PaymentReceiptFailure.network => strings.paymentReceiptNetworkError,
      PaymentReceiptFailure.validation => strings.paymentReceiptValidationError,
      PaymentReceiptFailure.unauthorized =>
        strings.paymentReceiptUnauthorizedError,
      PaymentReceiptFailure.notFound => strings.paymentReceiptNotFoundError,
      PaymentReceiptFailure.conflict => strings.paymentReceiptConflictError,
      PaymentReceiptFailure.payloadTooLarge =>
        strings.paymentReceiptPayloadTooLargeError,
      PaymentReceiptFailure.unsupportedMediaType =>
        strings.paymentReceiptUnsupportedMediaError,
      PaymentReceiptFailure.server => strings.paymentReceiptServerError,
      PaymentReceiptFailure.unknown => strings.paymentReceiptUploadError,
    };
    _showMessage(message);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.paymentInstructionsTitle)),
      body: SafeArea(
        child: BlocBuilder<BookingDetailsCubit, BookingDetailsState>(
          builder: (context, state) {
            if (state is BookingDetailsLoading) {
              return const Center(child: EgyptoLoadingScreen());
            }
            if (state is BookingDetailsFailure) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.r),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(bookingErrorMessage(context, state.error)),
                      SizedBox(height: 12.h),
                      FilledButton.icon(
                        onPressed: () => context
                            .read<BookingDetailsCubit>()
                            .load(widget.booking.id),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(strings.retry),
                      ),
                    ],
                  ),
                ),
              );
            }
            final loaded = state as BookingDetailsLoaded;
            final booking = loaded.booking;
            final property = loaded.propertyDetails;
            if (kDebugMode) {
              debugPrint(
                '[PaymentReceipt] UI bookingId=${booking.id} propertyId=${booking.propertyId} propertyTitle=${property?.title ?? booking.propertyTitle} amount=${booking.financialSnapshot.grossAmount} checkIn=${booking.checkInDate} checkOut=${booking.checkOutDate}',
              );
            }
            final guestName =
                [widget.profile?.firstName, widget.profile?.lastName]
                    .whereType<String>()
                    .map((value) => value.trim())
                    .where((value) => value.isNotEmpty)
                    .join(' ')
                    .trim();
            final hostName = [property?.hostFirstName, property?.hostLastName]
                .whereType<String>()
                .map((value) => value.trim())
                .where((value) => value.isNotEmpty)
                .join(' ')
                .trim();
            final amount = booking.financialSnapshot.grossAmount;
            final paymentDestination = booking.instapayLink;
            final uploading = loaded.uploading;
            final isPendingReview = isPaymentReceiptAwaitingReview(booking);
            final receiptSubmitted = loaded.receiptSubmitted || isPendingReview;
            final canUpload = isPaymentReceiptUploadEligible(
              booking,
              now: _now,
            );
            final progress = loaded.uploadProgress;
            return ListView(
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 30.h),
              children: [
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (property?.coverImageUrl?.trim().isNotEmpty ==
                                true ||
                            booking.coverImageUrl?.trim().isNotEmpty == true)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14.r),
                            child: BookingCoverImage(
                              path:
                                  property?.coverImageUrl ??
                                  booking.coverImageUrl,
                              width: double.infinity,
                              height: 170.h,
                            ),
                          ),
                        if (property?.coverImageUrl?.trim().isNotEmpty ==
                                true ||
                            booking.coverImageUrl?.trim().isNotEmpty == true)
                          SizedBox(height: 14.h),
                        Text(
                          property?.title.isNotEmpty == true
                              ? property!.title
                              : booking.propertyTitle.isNotEmpty
                              ? booking.propertyTitle
                              : strings.notAvailable,
                          style: TextStyle(
                            fontSize: 21.sp,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        if (guestName.isNotEmpty)
                          _BookingSummaryRow(
                            label: strings.guestNameLabel,
                            value: guestName,
                          ),
                        if (guestName.isEmpty)
                          _BookingSummaryRow(
                            label: strings.guestNameLabel,
                            value: strings.notAvailable,
                          ),
                        if (hostName.isNotEmpty)
                          _BookingSummaryRow(
                            label: strings.hostNameLabel,
                            value: hostName,
                          ),
                        if (hostName.isEmpty)
                          _BookingSummaryRow(
                            label: strings.hostNameLabel,
                            value: strings.notAvailable,
                          ),
                        _BookingSummaryRow(
                          label: strings.checkInDate,
                          value: _formatDate(context, booking.checkInDate),
                        ),
                        _BookingSummaryRow(
                          label: strings.checkOutDate,
                          value: _formatDate(context, booking.checkOutDate),
                        ),
                        _BookingSummaryRow(
                          label: strings.grossAmountLabel,
                          value: amount == null
                              ? strings.notAvailable
                              : '${_formatAmount(context, amount)} ${strings.egp}',
                        ),
                        if (loaded.propertyLoading) ...[
                          SizedBox(height: 8.h),
                          const LinearProgressIndicator(),
                        ],
                        Text(
                          strings.paymentInstructionsTitle,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(strings.instapayInstructions),
                        SizedBox(height: 10.h),
                        Row(
                          children: [
                            Text('${strings.bookingStatusLabel}: '),
                            Expanded(
                              child: Text(
                                bookingStatusLabel(strings, booking.status),
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (booking.paymentReceiptStatus != null) ...[
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Text('${strings.paymentStatusLabel}: '),
                              Expanded(
                                child: Text(
                                  paymentStatusLabel(
                                    strings,
                                    booking.paymentReceiptStatus,
                                  ),
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (booking.paymentRejectionReason?.trim().isNotEmpty ==
                            true) ...[
                          SizedBox(height: 10.h),
                          Text(
                            '${strings.bookingPaymentRejectionReason}: ${booking.paymentRejectionReason!.trim()}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ],
                        if (booking.expiresAt != null) ...[
                          SizedBox(height: 8.h),
                          Text(
                            '${strings.bookingExpiresAt}: ${_dateTime(context, booking.expiresAt!)}',
                          ),
                        ],
                        SizedBox(height: 10.h),
                        if (amount != null)
                          Text(
                            '${strings.grossAmountLabel}: ${amount.toStringAsFixed(2)} ${strings.egp}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkGlow,
                            ),
                          ),
                        SizedBox(height: 8.h),
                        Text(
                          strings.instapayRecipientAddress,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Container(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            12.w,
                            8.h,
                            8.w,
                            8.h,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: paymentDestination == null
                                      ? Text(
                                          strings.paymentDestinationUnavailable,
                                        )
                                      : SelectableText(
                                          paymentDestination,
                                          style: TextStyle(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                ),
                              ),
                              IconButton(
                                tooltip: strings.copyInstapayAddress,
                                onPressed: paymentDestination == null
                                    ? null
                                    : () async {
                                        await Clipboard.setData(
                                          ClipboardData(
                                            text: paymentDestination,
                                          ),
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                            ..hideCurrentSnackBar()
                                            ..showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  strings.instapayAddressCopied,
                                                ),
                                              ),
                                            );
                                        }
                                      },
                                icon: const Icon(Icons.copy_rounded),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${strings.bookingReferenceLabel}: ${booking.id}',
                          style: TextStyle(fontSize: 12.sp),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    height: 260.h,
                    width: double.infinity,
                    child: ColoredBox(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: _selected == null
                                ? Center(
                                    child: Text(
                                      strings.paymentReceiptSelectImage,
                                      textAlign: TextAlign.center,
                                    ),
                                  )
                                : Image.memory(
                                    _selected!.bytes,
                                    fit: BoxFit.contain,
                                  ),
                          ),
                          if (_selected != null)
                            PositionedDirectional(
                              top: 6,
                              end: 6,
                              child: IconButton.filledTonal(
                                tooltip: strings.paymentReceiptRemove,
                                onPressed: uploading || _pickingImage
                                    ? null
                                    : () => setState(() => _selected = null),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                if (receiptSubmitted)
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(14.r),
                      child: Text(strings.paymentReceiptSubmitted),
                    ),
                  ),
                if (loaded.statusRefreshError != null)
                  Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Padding(
                      padding: EdgeInsets.all(14.r),
                      child: Text(strings.paymentReceiptStatusRefreshError),
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed:
                      uploading ||
                          _pickingImage ||
                          receiptSubmitted ||
                          !canUpload
                      ? null
                      : _pickImage,
                  icon: _pickingImage
                      ? SizedBox.square(
                          dimension: 24.sp,
                          child: EgyptoLoadingIndicator(
                            size: 6,
                            spacing: 2,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.photo_library_outlined),
                  label: Text(
                    _selected == null
                        ? strings.paymentReceiptChoose
                        : strings.paymentReceiptReplace,
                  ),
                ),
                if (progress != null && uploading) ...[
                  SizedBox(height: 12.h),
                  Center(child: EgyptoLoadingIndicator(size: 10, spacing: 5)),
                ],
                SizedBox(height: 12.h),
                FilledButton.icon(
                  onPressed:
                      uploading ||
                          _pickingImage ||
                          receiptSubmitted ||
                          !canUpload
                      ? null
                      : _submit,
                  icon: uploading
                      ? EgyptoLoadingIndicator(
                          size: 7,
                          spacing: 3,
                          color: Theme.of(context).colorScheme.onPrimary,
                        )
                      : const Icon(Icons.upload_rounded),
                  label: Text(strings.paymentReceiptSubmit),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BookingSummaryRow extends StatelessWidget {
  const _BookingSummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 8.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Flexible(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}
