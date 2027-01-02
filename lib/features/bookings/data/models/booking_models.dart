class CreateBookingRequest {
  const CreateBookingRequest({
    required this.propertyId,
    required this.checkInDate,
    required this.checkOutDate,
  });

  final String propertyId;
  final String checkInDate;
  final String checkOutDate;

  Map<String, dynamic> toJson() => {
    'propertyId': propertyId,
    'checkInDate': checkInDate,
    'checkOutDate': checkOutDate,
  };
}

class CreateBookingResponse {
  const CreateBookingResponse({
    required this.bookingId,
    required this.propertyId,
    this.checkInDate,
    this.checkOutDate,
    this.status,
    this.hostDecisionDeadline,
    this.grossAmount,
    this.paymentMethod,
    this.instapayUsername,
    this.qrCodeUrl,
    this.paymentWindowExpiresAt,
  });

  final String bookingId;
  final String propertyId;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final String? status;
  final DateTime? hostDecisionDeadline;
  final double? grossAmount;
  final String? paymentMethod;
  final String? instapayUsername;
  final String? qrCodeUrl;
  final DateTime? paymentWindowExpiresAt;

  factory CreateBookingResponse.fromJson(Map<String, dynamic> json) =>
      CreateBookingResponse(
        bookingId: _asString(json['bookingId']),
        propertyId: _asString(json['propertyId']),
        checkInDate: _asDate(json['checkInDate']),
        checkOutDate: _asDate(json['checkOutDate']),
        status: _nullableString(json['status']),
        hostDecisionDeadline: _asDateTime(json['hostDecisionDeadline']),
        grossAmount: _asDouble(json['grossAmount']),
        paymentMethod: _nullableString(json['paymentMethod']),
        instapayUsername: _nullableString(json['instapayUsername']),
        qrCodeUrl: _nullableString(json['qrCodeUrl']),
        paymentWindowExpiresAt: _asDateTime(
          json['paymentWindowExpiresAt'] ?? json['expiresAt'],
        ),
      );
}

class PropertyAvailability {
  const PropertyAvailability({
    required this.propertyId,
    required this.month,
    required this.year,
    required this.unavailableDates,
    this.confirmedDates = const {},
  });

  final String propertyId;
  final int month;
  final int year;
  final Set<DateTime> unavailableDates;
  final Set<DateTime> confirmedDates;

  factory PropertyAvailability.fromJson(Map<String, dynamic> json) {
    if (!json.containsKey('propertyId') ||
        json['propertyId'] is! String ||
        (json['propertyId'] as String).trim().isEmpty) {
      throw const FormatException(
        'Property availability response is missing propertyId.',
      );
    }

    final month = json['month'];
    final year = json['year'];
    if (month is! int || month < 1 || month > 12) {
      throw const FormatException(
        'Property availability response has an invalid month.',
      );
    }
    if (year is! int || year < 1) {
      throw const FormatException(
        'Property availability response has an invalid year.',
      );
    }

    if (!json.containsKey('unavailableDates')) {
      throw const FormatException(
        'Property availability response is missing unavailableDates.',
      );
    }
    final rawDates = json['unavailableDates'];
    if (rawDates is! List) {
      throw const FormatException(
        'Property availability unavailableDates must be a list.',
      );
    }

    final dates = <DateTime>{};
    for (final value in rawDates) {
      if (value is! String) {
        throw const FormatException(
          'Property availability unavailableDates contains an invalid date.',
        );
      }
      final date = DateTime.tryParse(value);
      if (date == null) {
        throw const FormatException(
          'Property availability unavailableDates contains an invalid date.',
        );
      }
      dates.add(DateTime(date.year, date.month, date.day));
    }

    final confirmedDates = <DateTime>{};
    if (json.containsKey('confirmedDates')) {
      final rawConfirmed = json['confirmedDates'];
      if (rawConfirmed is! List) {
        throw const FormatException(
          'Property availability confirmedDates must be a list.',
        );
      }
      for (final value in rawConfirmed) {
        if (value is! String) {
          throw const FormatException(
            'Property availability confirmedDates contains an invalid date.',
          );
        }
        final date = DateTime.tryParse(value);
        if (date == null) {
          throw const FormatException(
            'Property availability confirmedDates contains an invalid date.',
          );
        }
        confirmedDates.add(DateTime(date.year, date.month, date.day));
      }
    }
    return PropertyAvailability(
      propertyId: (json['propertyId'] as String).trim(),
      month: month,
      year: year,
      unavailableDates: dates,
      confirmedDates: confirmedDates,
    );
  }
}

class BookingFinancialSnapshot {
  const BookingFinancialSnapshot({
    this.nightlyPrice,
    this.numberOfNights,
    this.grossAmount,
    this.serviceFee,
    this.hostAmount,
  });

  final double? nightlyPrice;
  final int? numberOfNights;
  final double? grossAmount;
  final double? serviceFee;
  final double? hostAmount;

  factory BookingFinancialSnapshot.fromJson(Object? value) {
    final json = _asMap(value);
    return BookingFinancialSnapshot(
      nightlyPrice: _asDouble(json['nightlyPrice']),
      numberOfNights: _asInt(json['numberOfNights']),
      grossAmount: _asDouble(json['grossAmount']),
      serviceFee: _asDouble(json['serviceFee']),
      hostAmount: _asDouble(json['hostAmount']),
    );
  }
}

class BookingDetails {
  const BookingDetails({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    this.propertyAddress,
    this.checkInDate,
    this.checkOutDate,
    this.status,
    this.financialSnapshot = const BookingFinancialSnapshot(),
    this.coverImageUrl,
    this.paymentStatus,
    this.createdAt,
    this.expiresAt,
    this.decidedAt,
    this.paymentReceiptSubmitted,
    this.paymentReceiptStatus,
    this.rejectionReason,
    this.paymentRejectionReason,
    this.receiptAttempts,
    this.paymentReceiptUrl,
    this.resubmissionAllowed,
    this.instapayLink,
    this.paymentMethod,
    this.instapayUsername,
    this.qrCodeUrl,
  });

  final String id;
  final String propertyId;
  final String propertyTitle;
  final String? propertyAddress;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final String? status;
  final String? coverImageUrl;
  final BookingFinancialSnapshot financialSnapshot;
  final String? paymentStatus;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final DateTime? decidedAt;
  final bool? paymentReceiptSubmitted;
  final String? paymentReceiptStatus;
  final String? rejectionReason;
  final String? paymentRejectionReason;
  final int? receiptAttempts;
  final String? paymentReceiptUrl;
  final bool? resubmissionAllowed;
  final String? instapayLink;
  final String? paymentMethod;
  final String? instapayUsername;
  final String? qrCodeUrl;

  factory BookingDetails.fromJson(Map<String, dynamic> json) {
    final property = _asMap(json['property']);
    return BookingDetails(
      id: _asString(json['id']),
      propertyId: _asString(json['propertyId']).isNotEmpty
          ? _asString(json['propertyId'])
          : _asString(property['id']),
      propertyTitle: _asString(json['propertyTitle']).isNotEmpty
          ? _asString(json['propertyTitle'])
          : _asString(property['title']),
      coverImageUrl:
          _nullableString(json['coverImageUrl']) ??
          _nullableString(property['coverImageUrl']),
      propertyAddress:
          _nullableString(property['address']) ??
          _nullableString(json['propertyAddress']),
      checkInDate: _asDate(json['checkInDate']),
      checkOutDate: _asDate(json['checkOutDate']),
      status: _nullableString(json['status']),
      financialSnapshot: BookingFinancialSnapshot.fromJson(
        json['financialSnapshot'] ??
            (json.containsKey('grossAmount')
                ? {'grossAmount': json['grossAmount']}
                : null),
      ),
      paymentStatus: _nullableString(json['paymentStatus']),
      createdAt: _asDateTime(json['createdAt']),
      expiresAt:
          _asDateTime(json['expiresAt']) ??
          _asDateTime(json['paymentWindowExpiresAt']),
      decidedAt: _asDateTime(json['decidedAt']),
      paymentReceiptSubmitted:
          _asBool(json['paymentReceiptSubmitted']) ??
          _asBool(json['receiptSubmitted']),
      paymentReceiptStatus: _nullableString(
        json['collectionStatus'] ??
            json['paymentReceiptStatus'] ??
            json['receiptStatus'] ??
            json['paymentStatus'],
      ),
      rejectionReason: _nullableString(json['rejectionReason']),
      paymentRejectionReason: _nullableString(
        json['paymentRejectionReason'] ?? json['receiptRejectionReason'],
      ),
      receiptAttempts: _asInt(json['receiptAttempts']),
      paymentReceiptUrl: _nullableString(
        json['paymentReceiptUrl'] ?? json['receiptUrl'],
      ),
      resubmissionAllowed:
          _asBool(json['paymentResubmissionAllowed']) ??
          _asBool(json['resubmissionAllowed']),
      instapayLink: _nullableString(json['instapayLink']),
      paymentMethod: _nullableString(json['paymentMethod']),
      instapayUsername: _nullableString(json['instapayUsername']),
      qrCodeUrl: _nullableString(json['qrCodeUrl']),
    );
  }

  BookingDetails withFallbackPaymentDetails(
    BookingDetails fallback,
  ) => BookingDetails(
    id: id,
    propertyId: propertyId.isNotEmpty ? propertyId : fallback.propertyId,
    propertyTitle: propertyTitle.isNotEmpty
        ? propertyTitle
        : fallback.propertyTitle,
    coverImageUrl: coverImageUrl ?? fallback.coverImageUrl,
    propertyAddress: propertyAddress ?? fallback.propertyAddress,
    checkInDate: checkInDate ?? fallback.checkInDate,
    checkOutDate: checkOutDate ?? fallback.checkOutDate,
    status: status ?? fallback.status,
    financialSnapshot: financialSnapshot.grossAmount == null
        ? fallback.financialSnapshot
        : financialSnapshot,
    paymentStatus: paymentStatus ?? fallback.paymentStatus,
    createdAt: createdAt ?? fallback.createdAt,
    expiresAt: expiresAt ?? fallback.expiresAt,
    decidedAt: decidedAt ?? fallback.decidedAt,
    paymentReceiptSubmitted:
        paymentReceiptSubmitted ?? fallback.paymentReceiptSubmitted,
    paymentReceiptStatus: paymentReceiptStatus ?? fallback.paymentReceiptStatus,
    rejectionReason: rejectionReason ?? fallback.rejectionReason,
    paymentRejectionReason:
        paymentRejectionReason ?? fallback.paymentRejectionReason,
    receiptAttempts: receiptAttempts ?? fallback.receiptAttempts,
    paymentReceiptUrl: paymentReceiptUrl ?? fallback.paymentReceiptUrl,
    resubmissionAllowed: resubmissionAllowed ?? fallback.resubmissionAllowed,
    instapayLink: instapayLink ?? fallback.instapayLink,
    paymentMethod: paymentMethod ?? fallback.paymentMethod,
    instapayUsername: instapayUsername ?? fallback.instapayUsername,
    qrCodeUrl: qrCodeUrl ?? fallback.qrCodeUrl,
  );

  BookingDetails withFallbackPropertyTitle(String fallbackTitle) =>
      BookingDetails(
        id: id,
        propertyId: propertyId,
        propertyTitle: propertyTitle.isNotEmpty ? propertyTitle : fallbackTitle,
        coverImageUrl: coverImageUrl,
        propertyAddress: propertyAddress,
        checkInDate: checkInDate,
        checkOutDate: checkOutDate,
        status: status,
        financialSnapshot: financialSnapshot,
        paymentStatus: paymentStatus,
        createdAt: createdAt,
        expiresAt: expiresAt,
        decidedAt: decidedAt,
        paymentReceiptSubmitted: paymentReceiptSubmitted,
        paymentReceiptStatus: paymentReceiptStatus,
        rejectionReason: rejectionReason,
        paymentRejectionReason: paymentRejectionReason,
        receiptAttempts: receiptAttempts,
        paymentReceiptUrl: paymentReceiptUrl,
        resubmissionAllowed: resubmissionAllowed,
        instapayLink: instapayLink,
        paymentMethod: paymentMethod,
        instapayUsername: instapayUsername,
        qrCodeUrl: qrCodeUrl,
      );

  BookingDetails withFallbackPaymentWindowExpiry(DateTime? expiry) {
    if (expiresAt != null || expiry == null) return this;
    return BookingDetails(
      id: id,
      propertyId: propertyId,
      propertyTitle: propertyTitle,
      coverImageUrl: coverImageUrl,
      propertyAddress: propertyAddress,
      checkInDate: checkInDate,
      checkOutDate: checkOutDate,
      status: status,
      financialSnapshot: financialSnapshot,
      paymentStatus: paymentStatus,
      createdAt: createdAt,
      expiresAt: expiry,
      decidedAt: decidedAt,
      paymentReceiptSubmitted: paymentReceiptSubmitted,
      paymentReceiptStatus: paymentReceiptStatus,
      rejectionReason: rejectionReason,
      paymentRejectionReason: paymentRejectionReason,
      receiptAttempts: receiptAttempts,
      paymentReceiptUrl: paymentReceiptUrl,
      resubmissionAllowed: resubmissionAllowed,
      instapayLink: instapayLink,
      paymentMethod: paymentMethod,
      instapayUsername: instapayUsername,
      qrCodeUrl: qrCodeUrl,
    );
  }
}

extension CreateBookingResponseBooking on CreateBookingResponse {
  BookingDetails toBookingDetails({String propertyTitle = ''}) =>
      BookingDetails(
        id: bookingId,
        propertyId: propertyId,
        propertyTitle: propertyTitle,
        checkInDate: checkInDate,
        checkOutDate: checkOutDate,
        status: status,
        financialSnapshot: BookingFinancialSnapshot(grossAmount: grossAmount),
        expiresAt: paymentWindowExpiresAt,
        instapayLink: instapayUsername,
        paymentMethod: paymentMethod,
        instapayUsername: instapayUsername,
        qrCodeUrl: qrCodeUrl,
      );
}

class BookingPage {
  const BookingPage({
    required this.items,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  final List<BookingDetails> items;
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  factory BookingPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List || rawItems.any((item) => item is! Map)) {
      throw const FormatException(
        'Booking page items must be a list of objects.',
      );
    }
    return BookingPage(
      items: rawItems
          .map(
            (item) =>
                BookingDetails.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
      totalCount: _asInt(json['totalCount']) ?? 0,
      pageNumber: _asInt(json['pageNumber']) ?? 1,
      pageSize: _asInt(json['pageSize']) ?? 20,
      totalPages: _asInt(json['totalPages']) ?? 0,
      hasNextPage: json['hasNextPage'] == true,
      hasPreviousPage: json['hasPreviousPage'] == true,
    );
  }
}

class HostBookingRequest {
  const HostBookingRequest({
    required this.id,
    required this.guestName,
    required this.propertyTitle,
    this.checkInDate,
    this.checkOutDate,
    this.grossAmount,
    this.createdAt,
    this.numberOfNights,
    this.status,
    this.paymentStatus,
    this.coverImageUrl,
  });

  final String id;
  final String guestName;
  final String propertyTitle;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final double? grossAmount;
  final DateTime? createdAt;
  final int? numberOfNights;
  final String? status;
  final String? paymentStatus;
  final String? coverImageUrl;

  factory HostBookingRequest.fromJson(Map<String, dynamic> json) {
    final snapshot = _asMap(json['financialSnapshot']);
    return HostBookingRequest(
      id: _asString(json['id']),
      guestName: _asString(json['guestName']),
      propertyTitle: _asString(json['propertyTitle']),
      coverImageUrl:
          _nullableString(json['coverImageUrl']) ??
          _nullableString(_asMap(json['property'])['coverImageUrl']),
      checkInDate: _asDate(json['checkInDate']),
      checkOutDate: _asDate(json['checkOutDate']),
      grossAmount:
          _asDouble(json['grossAmount']) ?? _asDouble(snapshot['grossAmount']),
      createdAt: _asDateTime(json['createdAt']),
      numberOfNights: _asInt(snapshot['numberOfNights']),
      status: _nullableString(json['status']),
      paymentStatus: _nullableString(json['paymentStatus']),
    );
  }
}

class HostBookingPage {
  const HostBookingPage({
    required this.items,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  final List<HostBookingRequest> items;
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  factory HostBookingPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List || rawItems.any((item) => item is! Map)) {
      throw const FormatException(
        'Host booking items must be a list of objects.',
      );
    }
    return HostBookingPage(
      items: rawItems
          .map(
            (item) => HostBookingRequest.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(growable: false),
      totalCount: _asInt(json['totalCount']) ?? 0,
      pageNumber: _asInt(json['pageNumber']) ?? 1,
      pageSize: _asInt(json['pageSize']) ?? 20,
      totalPages: _asInt(json['totalPages']) ?? 0,
      hasNextPage: json['hasNextPage'] == true,
      hasPreviousPage: json['hasPreviousPage'] == true,
    );
  }
}

class BookingDecisionResponse {
  const BookingDecisionResponse({
    required this.id,
    this.status,
    this.paymentStatus,
    this.decidedAt,
    this.message,
  });

  final String id;
  final String? status;
  final String? paymentStatus;
  final DateTime? decidedAt;
  final String? message;

  factory BookingDecisionResponse.fromJson(Map<String, dynamic> json) {
    final id = _asString(json['id']);
    final status = _nullableString(json['status']);
    final paymentStatus = _nullableString(json['paymentStatus']);
    if (id.isEmpty || status == null || paymentStatus == null) {
      throw const FormatException('Booking decision response is incomplete.');
    }
    return BookingDecisionResponse(
      id: id,
      status: status,
      paymentStatus: paymentStatus,
      decidedAt: _asDateTime(json['decidedAt']),
      message: _nullableString(json['message']),
    );
  }
}

enum AvailabilityRangeResult { available, unavailable, unknown }

class BookingApiException implements Exception {
  const BookingApiException({this.code, this.statusCode, this.cause});

  final String? code;
  final int? statusCode;
  final Object? cause;
}

Map<String, dynamic> _asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String _asString(Object? value) => value?.toString() ?? '';

String? _nullableString(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _asInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

double? _asDouble(Object? value) =>
    value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '');

bool? _asBool(Object? value) =>
    value is bool ? value : bool.tryParse(value?.toString() ?? '');

DateTime? _asDate(Object? value) {
  final text = value?.toString();
  if (text == null || text.length < 10) return null;
  return DateTime.tryParse(text.substring(0, 10));
}

DateTime? _asDateTime(Object? value) =>
    DateTime.tryParse(value?.toString() ?? '');

String dateOnly(DateTime value) {
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

bool isPaymentReceiptUploadEligible(BookingDetails booking, {DateTime? now}) {
  if (isPaymentReceiptAwaitingReview(booking)) {
    return false;
  }
  final status = booking.status?.trim().toLowerCase();
  final receiptStatus = booking.paymentReceiptStatus?.trim().toLowerCase();
  return status == 'awaitingpayment' ||
      receiptStatus == 'rejected' ||
      booking.paymentRejectionReason?.trim().isNotEmpty == true;
}

bool isPaymentReceiptAwaitingReview(BookingDetails booking) {
  if (booking.status?.trim().toLowerCase() == 'pendingpaymentreview') {
    return true;
  }
  final receiptStatus = booking.paymentReceiptStatus?.trim().toLowerCase();
  if (receiptStatus == 'pendingreview' ||
      receiptStatus == 'pendingpaymentreview') {
    return true;
  }
  return booking.paymentReceiptSubmitted == true &&
      receiptStatus != 'rejected' &&
      booking.paymentRejectionReason?.trim().isNotEmpty != true &&
      booking.resubmissionAllowed != true;
}

bool isPaymentWindowExpired(BookingDetails booking, {DateTime? now}) {
  final status = booking.status?.trim().toLowerCase();
  if (status == 'expired') return true;
  final expiresAt = booking.expiresAt;
  return status == 'awaitingpayment' &&
      expiresAt != null &&
      !(now ?? DateTime.now()).isBefore(expiresAt);
}
