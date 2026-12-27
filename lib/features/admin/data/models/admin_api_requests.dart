class ConfirmReceiptRequest {
  const ConfirmReceiptRequest({
    required this.actualAmount,
    required this.currency,
    required this.transactionTimestamp,
    required this.externalReference,
  });

  final double actualAmount;
  final String currency;
  final String transactionTimestamp;
  final String externalReference;

  Map<String, dynamic> toJson() => {
    'actualAmount': actualAmount,
    'currency': currency,
    'transactionTimestamp': transactionTimestamp,
    'externalReference': externalReference,
  };
}

class RejectReceiptRequest {
  const RejectReceiptRequest({required this.reason});

  final String reason;

  Map<String, dynamic> toJson() => {'reason': reason};
}

class AcceptManualReviewRequest {
  const AcceptManualReviewRequest({
    required this.acceptedAmount,
    required this.currency,
    required this.transactionTimestamp,
    required this.externalReference,
  });

  final double acceptedAmount;
  final String currency;
  final String transactionTimestamp;
  final String externalReference;

  Map<String, dynamic> toJson() => {
    'acceptedAmount': acceptedAmount,
    'currency': currency,
    'transactionTimestamp': transactionTimestamp,
    'externalReference': externalReference,
  };
}

class RejectManualFinancialReviewRequest {
  const RejectManualFinancialReviewRequest({required this.reason});

  final String reason;

  Map<String, dynamic> toJson() => {'reason': reason};
}

class ResolveDisputeRequest {
  const ResolveDisputeRequest({required this.resolution, required this.notes});

  final String resolution;
  final String notes;

  Map<String, dynamic> toJson() => {'resolution': resolution, 'notes': notes};
}

class FinancialExecutionRequest {
  const FinancialExecutionRequest({
    this.amount,
    required this.currency,
    required this.transactionTimestamp,
    required this.externalReference,
    required this.recipientIdentifier,
  });

  final double? amount;
  final String currency;
  final String transactionTimestamp;
  final String externalReference;
  final String recipientIdentifier;

  void validate() {
    final value = amount;
    if (value != null &&
        (!value.isFinite || value < 0.01 || value > 7.922816251426434e28)) {
      throw ArgumentError.value(
        value,
        'amount',
        'Must be between 0.01 and the documented decimal maximum.',
      );
    }
  }
}
