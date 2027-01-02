import 'package:bloc/bloc.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/models/payment_receipt_file.dart';
import 'package:egypto/features/bookings/data/models/property_details.dart';
import 'package:flutter/foundation.dart';
import 'package:egypto/features/bookings/data/repository/booking_repository.dart';

sealed class BookingFlowState {}

final class BookingFlowLoading extends BookingFlowState {}

final class BookingFlowFailure extends BookingFlowState {
  BookingFlowFailure(
    this.error, {
    this.property,
    this.availability,
    this.availabilityLoading = false,
    this.availabilityError,
    this.availabilityMonth,
    this.availabilityYear,
  });

  final Object error;
  final PropertyDetails? property;
  final PropertyAvailability? availability;
  final bool availabilityLoading;
  final Object? availabilityError;
  final int? availabilityMonth;
  final int? availabilityYear;
}

final class BookingPropertyLoaded extends BookingFlowState {
  BookingPropertyLoaded(
    this.property, {
    this.availability,
    this.availabilityLoading = false,
    this.availabilityError,
    this.availabilityMonth,
    this.availabilityYear,
  });

  final PropertyDetails property;
  final PropertyAvailability? availability;
  final bool availabilityLoading;
  final Object? availabilityError;
  final int? availabilityMonth;
  final int? availabilityYear;
}

final class BookingCreating extends BookingFlowState {
  BookingCreating(this.property);

  final PropertyDetails property;
}

final class BookingCreated extends BookingFlowState {
  BookingCreated(this.booking);

  final BookingDetails booking;
}

class GuestBookingCubit extends Cubit<BookingFlowState> {
  GuestBookingCubit(this._repository) : super(BookingFlowLoading());

  final BookingRepository _repository;
  PropertyDetails? _property;
  PropertyAvailability? _availability;
  bool _availabilityLoading = false;
  bool _creating = false;
  bool _bookingCreated = false;

  Future<void> loadProperty(String propertyId) async {
    emit(BookingFlowLoading());
    try {
      _property = await _repository.getProperty(propertyId);
      if (!isClosed) emit(BookingPropertyLoaded(_property!));
      final today = DateTime.now();
      await loadAvailability(month: today.month, year: today.year);
    } catch (error) {
      if (!isClosed) emit(BookingFlowFailure(error, property: _property));
    }
  }

  Future<void> retryProperty() async {
    final propertyId = _property?.id;
    if (propertyId != null && propertyId.isNotEmpty) {
      await loadProperty(propertyId);
    }
  }

  Future<PropertyAvailability?> loadAvailability({
    required int month,
    required int year,
    Object? failure,
  }) async {
    final property = _property;
    if (property == null || _availabilityLoading) return _availability;
    _availabilityLoading = true;
    if (!isClosed) {
      emit(
        failure == null
            ? BookingPropertyLoaded(
                property,
                availability: _availability,
                availabilityLoading: true,
                availabilityMonth: month,
                availabilityYear: year,
              )
            : BookingFlowFailure(
                failure,
                property: property,
                availability: _availability,
                availabilityLoading: true,
                availabilityMonth: month,
                availabilityYear: year,
              ),
      );
    }
    try {
      final availability = await _repository.getPropertyAvailability(
        propertyId: property.id,
        month: month,
        year: year,
      );
      _availability = availability;
      if (!isClosed) {
        emit(
          failure == null
              ? BookingPropertyLoaded(
                  property,
                  availability: availability,
                  availabilityMonth: month,
                  availabilityYear: year,
                )
              : BookingFlowFailure(
                  failure,
                  property: property,
                  availability: availability,
                  availabilityMonth: month,
                  availabilityYear: year,
                ),
        );
      }
      return availability;
    } catch (error) {
      if (!isClosed) {
        emit(
          failure == null
              ? BookingPropertyLoaded(
                  property,
                  availability: _availability,
                  availabilityError: error,
                  availabilityMonth: month,
                  availabilityYear: year,
                )
              : BookingFlowFailure(
                  failure,
                  property: property,
                  availability: _availability,
                  availabilityError: error,
                  availabilityMonth: month,
                  availabilityYear: year,
                ),
        );
      }
      return null;
    } finally {
      _availabilityLoading = false;
    }
  }

  Future<AvailabilityRangeResult> validateRangeAvailability(
    DateTime checkIn,
    DateTime checkOut,
  ) async {
    final property = _property;
    if (property == null || !checkOut.isAfter(checkIn)) {
      return AvailabilityRangeResult.unknown;
    }
    var month = DateTime(checkIn.year, checkIn.month);
    final lastMonth = DateTime(checkOut.year, checkOut.month);
    while (!month.isAfter(lastMonth)) {
      late final PropertyAvailability availability;
      try {
        availability = await _repository.getPropertyAvailability(
          propertyId: property.id,
          month: month.month,
          year: month.year,
        );
      } catch (_) {
        return AvailabilityRangeResult.unknown;
      }
      if (availability.propertyId != property.id ||
          availability.month != month.month ||
          availability.year != month.year) {
        return AvailabilityRangeResult.unknown;
      }
      final checkInDate = DateTime(checkIn.year, checkIn.month, checkIn.day);
      final checkOutDate = DateTime(
        checkOut.year,
        checkOut.month,
        checkOut.day,
      );
      for (
        var date = checkInDate;
        date.isBefore(checkOutDate);
        date = date.add(const Duration(days: 1))
      ) {
        if (availability.unavailableDates.contains(date) ||
            availability.confirmedDates.contains(date)) {
          return AvailabilityRangeResult.unavailable;
        }
      }
      month = DateTime(month.year, month.month + 1);
    }
    return AvailabilityRangeResult.available;
  }

  Future<void> createBooking({
    required String propertyId,
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) async {
    if (_creating || _bookingCreated) return;
    final property = _property;
    if (property == null || property.id != propertyId) return;
    _creating = true;
    emit(BookingCreating(property));
    try {
      final createdBooking = await _repository.createBooking(
        propertyId: propertyId,
        checkInDate: checkInDate,
        checkOutDate: checkOutDate,
      );
      final booking = createdBooking.withFallbackPropertyTitle(property.title);
      if (!isClosed) {
        _bookingCreated = true;
        emit(BookingCreated(booking));
      }
    } catch (error) {
      if (!isClosed) emit(BookingFlowFailure(error, property: property));
      final today = DateTime.now();
      await loadAvailability(
        month: today.month,
        year: today.year,
        failure: error,
      );
    } finally {
      _creating = false;
    }
  }

  void showProperty() {
    if (_bookingCreated) return;
    final property = _property;
    if (property != null && !isClosed) emit(BookingPropertyLoaded(property));
  }
}

sealed class GuestBookingsState {}

final class GuestBookingsLoading extends GuestBookingsState {}

final class GuestBookingsFailure extends GuestBookingsState {
  GuestBookingsFailure(this.error);

  final Object error;
}

final class GuestBookingsLoaded extends GuestBookingsState {
  GuestBookingsLoaded({
    required this.page,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final BookingPage page;
  final bool isLoadingMore;
  final Object? loadMoreError;
}

class GuestBookingsCubit extends Cubit<GuestBookingsState> {
  GuestBookingsCubit(this._repository) : super(GuestBookingsLoading());

  static const pageSize = 20;
  final BookingRepository _repository;
  bool _loading = false;

  Future<void> loadFirstPage() async {
    if (_loading) return;
    _loading = true;
    emit(GuestBookingsLoading());
    try {
      final page = await _repository.getGuestBookings(
        pageNumber: 1,
        pageSize: pageSize,
      );
      if (!isClosed) emit(GuestBookingsLoaded(page: page));
    } catch (error) {
      if (!isClosed) emit(GuestBookingsFailure(error));
    } finally {
      _loading = false;
    }
  }

  Future<void> loadNextPage() async {
    final currentState = state;
    if (_loading ||
        currentState is! GuestBookingsLoaded ||
        !currentState.page.hasNextPage) {
      return;
    }
    _loading = true;
    emit(GuestBookingsLoaded(page: currentState.page, isLoadingMore: true));
    try {
      final nextPage = await _repository.getGuestBookings(
        pageNumber: currentState.page.pageNumber + 1,
        pageSize: pageSize,
      );
      if (!isClosed) {
        emit(
          GuestBookingsLoaded(
            page: BookingPage(
              items: [...currentState.page.items, ...nextPage.items],
              totalCount: nextPage.totalCount,
              pageNumber: nextPage.pageNumber,
              pageSize: nextPage.pageSize,
              totalPages: nextPage.totalPages,
              hasNextPage: nextPage.hasNextPage,
              hasPreviousPage: nextPage.hasPreviousPage,
            ),
          ),
        );
      }
    } catch (error) {
      if (!isClosed) {
        emit(
          GuestBookingsLoaded(page: currentState.page, loadMoreError: error),
        );
      }
    } finally {
      _loading = false;
    }
  }
}

sealed class BookingDetailsState {}

final class BookingDetailsLoading extends BookingDetailsState {}

final class BookingDetailsFailure extends BookingDetailsState {
  BookingDetailsFailure(this.error);

  final Object error;
}

final class BookingDetailsLoaded extends BookingDetailsState {
  BookingDetailsLoaded(
    this.booking, {
    this.uploadProgress,
    this.uploading = false,
    this.uploadError,
    this.receiptSubmitted = false,
    this.disputeSubmitting = false,
    this.disputeSubmitted = false,
    this.disputeError,
    this.statusRefreshError,
    this.propertyDetails,
    this.propertyLoading = false,
    this.propertyError,
  });

  final BookingDetails booking;
  final double? uploadProgress;
  final bool uploading;
  final Object? uploadError;
  final bool receiptSubmitted;
  final bool disputeSubmitting;
  final bool disputeSubmitted;
  final Object? disputeError;
  final Object? statusRefreshError;
  final PropertyDetails? propertyDetails;
  final bool propertyLoading;
  final Object? propertyError;
}

class BookingDetailsCubit extends Cubit<BookingDetailsState> {
  BookingDetailsCubit(this._repository) : super(BookingDetailsLoading());

  final BookingRepository _repository;
  bool _uploading = false;
  bool _raisingDispute = false;

  Future<void> load(String bookingId, {BookingDetails? fallbackBooking}) async {
    if (_uploading) return;
    emit(BookingDetailsLoading());
    if (kDebugMode) {
      debugPrint(
        '[PaymentReceipt] load bookingId=$bookingId fallbackPropertyId=${fallbackBooking?.propertyId} fallbackAmount=${fallbackBooking?.financialSnapshot.grossAmount} fallbackCheckIn=${fallbackBooking?.checkInDate} fallbackCheckOut=${fallbackBooking?.checkOutDate}',
      );
    }
    if (fallbackBooking != null) {
      emit(
        BookingDetailsLoaded(
          fallbackBooking,
          propertyLoading: fallbackBooking.propertyId.isNotEmpty,
        ),
      );
    }
    try {
      var booking = await _repository.getBookingDetails(bookingId);
      if (kDebugMode) {
        debugPrint(
          '[PaymentReceipt] detail bookingId=${booking.id} propertyId=${booking.propertyId} amount=${booking.financialSnapshot.grossAmount} checkIn=${booking.checkInDate} checkOut=${booking.checkOutDate}',
        );
      }
      if (fallbackBooking != null) {
        booking = booking.withFallbackPaymentDetails(fallbackBooking);
      }
      if (isClosed) return;
      await _loadPropertyForBooking(booking, booking.propertyId);
    } catch (error) {
      if (isClosed) return;
      if (fallbackBooking != null) {
        await _loadPropertyForBooking(
          fallbackBooking,
          fallbackBooking.propertyId,
        );
      } else {
        emit(BookingDetailsFailure(error));
      }
    }
  }

  Future<void> _loadPropertyForBooking(
    BookingDetails booking,
    String propertyId,
  ) async {
    if (propertyId.isEmpty) {
      emit(BookingDetailsLoaded(booking));
      return;
    }
    emit(BookingDetailsLoaded(booking, propertyLoading: true));
    try {
      final property = await _repository.getProperty(propertyId);
      if (!isClosed) {
        if (kDebugMode) {
          debugPrint(
            '[PaymentReceipt] propertyId=$propertyId title=${property.title} hasImage=${property.coverImageUrl?.isNotEmpty == true}',
          );
        }
        emit(BookingDetailsLoaded(booking, propertyDetails: property));
      }
    } catch (error) {
      if (!isClosed) {
        emit(BookingDetailsLoaded(booking, propertyError: error));
      }
    }
  }

  Future<bool> submitReceipt({
    required String bookingId,
    required PaymentReceiptFile receipt,
  }) async {
    if (_uploading) return false;
    final current = state;
    if (current is! BookingDetailsLoaded ||
        current.booking.id != bookingId ||
        !isPaymentReceiptUploadEligible(current.booking) ||
        current.receiptSubmitted) {
      return false;
    }

    _uploading = true;
    emit(
      BookingDetailsLoaded(
        current.booking,
        uploading: true,
        uploadProgress: 0,
        disputeSubmitting: current.disputeSubmitting,
        disputeSubmitted: current.disputeSubmitted,
        disputeError: current.disputeError,
      ),
    );
    try {
      await _repository.submitPaymentReceipt(
        bookingId: bookingId,
        receipt: receipt,
        onSendProgress: (sent, total) {
          if (!isClosed && total > 0) {
            final loaded = state;
            if (loaded is BookingDetailsLoaded) {
              emit(
                BookingDetailsLoaded(
                  loaded.booking,
                  uploading: true,
                  uploadProgress: sent / total,
                  receiptSubmitted: loaded.receiptSubmitted,
                  disputeSubmitting: loaded.disputeSubmitting,
                  disputeSubmitted: loaded.disputeSubmitted,
                  disputeError: loaded.disputeError,
                  statusRefreshError: loaded.statusRefreshError,
                ),
              );
            }
          }
        },
      );
      try {
        final refreshed = (await _repository.getBookingDetails(bookingId))
            .withFallbackPaymentDetails(current.booking);
        if (!isClosed) {
          emit(
            BookingDetailsLoaded(
              refreshed,
              uploadProgress: 1,
              receiptSubmitted: true,
            ),
          );
        }
      } catch (refreshError) {
        if (!isClosed) {
          emit(
            BookingDetailsLoaded(
              current.booking,
              uploadProgress: 1,
              receiptSubmitted: true,
              statusRefreshError: refreshError,
            ),
          );
        }
      }
      return true;
    } catch (error) {
      final loaded = state;
      if (!isClosed && loaded is BookingDetailsLoaded) {
        emit(
          BookingDetailsLoaded(
            loaded.booking,
            uploadError: error,
            disputeSubmitting: loaded.disputeSubmitting,
            disputeSubmitted: loaded.disputeSubmitted,
            disputeError: loaded.disputeError,
            statusRefreshError: loaded.statusRefreshError,
          ),
        );
      }
      return false;
    } finally {
      _uploading = false;
    }
  }

  Future<bool> raiseDispute({
    required String bookingId,
    required String reason,
  }) async {
    if (_raisingDispute || state is! BookingDetailsLoaded) return false;
    final current = state as BookingDetailsLoaded;
    _raisingDispute = true;
    emit(
      BookingDetailsLoaded(
        current.booking,
        uploading: current.uploading,
        uploadProgress: current.uploadProgress,
        uploadError: current.uploadError,
        receiptSubmitted: current.receiptSubmitted,
        disputeSubmitting: true,
        disputeSubmitted: current.disputeSubmitted,
        statusRefreshError: current.statusRefreshError,
      ),
    );
    try {
      await _repository.raiseDispute(bookingId: bookingId, reason: reason);
      if (!isClosed) {
        emit(
          BookingDetailsLoaded(
            current.booking,
            receiptSubmitted: current.receiptSubmitted,
            disputeSubmitted: true,
            statusRefreshError: current.statusRefreshError,
          ),
        );
      }
      return true;
    } catch (error) {
      if (!isClosed) {
        emit(
          BookingDetailsLoaded(
            current.booking,
            uploading: current.uploading,
            uploadProgress: current.uploadProgress,
            uploadError: current.uploadError,
            receiptSubmitted: current.receiptSubmitted,
            disputeError: error,
            statusRefreshError: current.statusRefreshError,
          ),
        );
      }
      return false;
    } finally {
      _raisingDispute = false;
    }
  }
}
