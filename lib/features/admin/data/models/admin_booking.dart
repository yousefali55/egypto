import 'package:egypto/features/bookings/data/models/booking_models.dart';

class AdminBooking {
  const AdminBooking({
    required this.id,
    required this.propertyId,
    required this.propertyTitle,
    required this.checkInDate,
    required this.checkOutDate,
    required this.status,
    required this.financialSnapshot,
    required this.createdAt,
    required this.guestId,
    required this.guestName,
    this.coverImageUrl,
  });

  final String id;
  final String propertyId;
  final String propertyTitle;
  final String? coverImageUrl;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final String status;
  final BookingFinancialSnapshot financialSnapshot;
  final DateTime? createdAt;
  final String guestId;
  final String guestName;

  factory AdminBooking.fromJson(Map<String, dynamic> json) => AdminBooking(
    id: _asString(json['id']),
    propertyId: _asString(json['propertyId']),
    propertyTitle: _asString(json['propertyTitle']),
    coverImageUrl: _nullableString(json['coverImageUrl']),
    checkInDate: _asDate(json['checkInDate']),
    checkOutDate: _asDate(json['checkOutDate']),
    status: _asString(json['status']),
    financialSnapshot: BookingFinancialSnapshot.fromJson(
      json['financialSnapshot'],
    ),
    createdAt: _asDateTime(json['createdAt']),
    guestId: _asString(json['guestId']),
    guestName: _asString(json['guestName']),
  );
}

class AdminBookingDetails extends AdminBooking {
  const AdminBookingDetails({
    required super.id,
    required super.propertyId,
    required super.propertyTitle,
    required super.checkInDate,
    required super.checkOutDate,
    required super.status,
    required super.financialSnapshot,
    required super.createdAt,
    required super.guestId,
    required super.guestName,
    required this.guestEmail,
    required this.propertyCity,
    required this.propertyAddress,
    required this.paymentWindowExpiresAt,
    required this.receiptAttempts,
    required this.collectionStatus,
    super.coverImageUrl,
    this.instapayLink,
    this.paymentRejectionReason,
  });

  final String guestEmail;
  final String propertyCity;
  final String propertyAddress;
  final DateTime? paymentWindowExpiresAt;
  final String? instapayLink;
  final String? paymentRejectionReason;
  final int receiptAttempts;
  final String collectionStatus;

  factory AdminBookingDetails.fromJson(Map<String, dynamic> json) =>
      AdminBookingDetails(
        id: _asString(json['id']),
        propertyId: _asString(json['propertyId']),
        propertyTitle: _asString(json['propertyTitle']),
        coverImageUrl: _nullableString(json['coverImageUrl']),
        checkInDate: _asDate(json['checkInDate']),
        checkOutDate: _asDate(json['checkOutDate']),
        status: _asString(json['status']),
        financialSnapshot: BookingFinancialSnapshot.fromJson(
          json['financialSnapshot'],
        ),
        createdAt: _asDateTime(json['createdAt']),
        guestId: _asString(json['guestId']),
        guestName: _asString(json['guestName']),
        guestEmail: _asString(json['guestEmail']),
        propertyCity: _asString(json['propertyCity']),
        propertyAddress: _asString(json['propertyAddress']),
        paymentWindowExpiresAt: _asDateTime(json['paymentWindowExpiresAt']),
        instapayLink: _nullableString(json['instapayLink']),
        paymentRejectionReason: _nullableString(json['paymentRejectionReason']),
        receiptAttempts: _asInt(json['receiptAttempts']) ?? 0,
        collectionStatus: _asString(json['collectionStatus']),
      );
}

class AdminBookingPage {
  const AdminBookingPage({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.totalCount,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  final List<AdminBooking> items;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final int totalCount;
  final bool hasPreviousPage;
  final bool hasNextPage;

  factory AdminBookingPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    if (rawItems is! List || rawItems.any((item) => item is! Map)) {
      throw const FormatException(
        'Admin booking items must be a list of objects.',
      );
    }
    return AdminBookingPage(
      items: rawItems
          .map(
            (item) =>
                AdminBooking.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(growable: false),
      pageNumber: _asInt(json['pageNumber']) ?? 1,
      pageSize: _asInt(json['pageSize']) ?? 20,
      totalPages: _asInt(json['totalPages']) ?? 0,
      totalCount: _asInt(json['totalCount']) ?? 0,
      hasPreviousPage: json['hasPreviousPage'] == true,
      hasNextPage: json['hasNextPage'] == true,
    );
  }
}

String _asString(Object? value) => value?.toString() ?? '';

String? _nullableString(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int? _asInt(Object? value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

DateTime? _asDate(Object? value) {
  final text = value?.toString();
  if (text == null || text.length < 10) return null;
  return DateTime.tryParse(text.substring(0, 10));
}

DateTime? _asDateTime(Object? value) =>
    DateTime.tryParse(value?.toString() ?? '');
