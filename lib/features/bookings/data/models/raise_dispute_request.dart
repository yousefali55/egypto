class RaiseDisputeRequest {
  const RaiseDisputeRequest({required this.bookingId, required this.reason});

  final String bookingId;
  final String reason;

  Map<String, dynamic> toJson() => {'bookingId': bookingId, 'reason': reason};
}
