enum IdentityVerificationStatus {
  notSubmitted,
  pending,
  verified,
  rejected;

  static IdentityVerificationStatus? parse(Object? value) => switch (value) {
    'NotSubmitted' => notSubmitted,
    'Pending' => pending,
    'Verified' => verified,
    'Rejected' => rejected,
    _ => null,
  };
}

class IdentityVerificationStatusResponse {
  const IdentityVerificationStatusResponse({
    required this.status,
    required this.isEmpty,
    required this.hasUnsupportedStatus,
  });

  final IdentityVerificationStatus? status;
  final bool isEmpty;
  final bool hasUnsupportedStatus;

  factory IdentityVerificationStatusResponse.fromJson(Object? json) {
    final value = json is Map ? json['status'] : null;
    if (value is! String || value.trim().isEmpty) {
      return const IdentityVerificationStatusResponse(
        status: null,
        isEmpty: true,
        hasUnsupportedStatus: false,
      );
    }

    final status = IdentityVerificationStatus.parse(value);
    if (status == null) {
      return const IdentityVerificationStatusResponse(
        status: null,
        isEmpty: false,
        hasUnsupportedStatus: true,
      );
    }

    return IdentityVerificationStatusResponse(
      status: status,
      isEmpty: false,
      hasUnsupportedStatus: false,
    );
  }
}
