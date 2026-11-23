enum PayoutStatus {
  paid,
  processing,
  pending,
}

class ProviderPayoutRecord {
  final String id;
  final String projectTitle;
  final String payoutReference;
  final String date;
  final double amount;
  final double grossAmount;
  final double platformFee;
  final int platformFeePercent;
  final PayoutStatus status;
  final String bankAccountName;
  final String maskedAccountNumber;
  final String transactionStatus;

  const ProviderPayoutRecord({
    required this.id,
    required this.projectTitle,
    required this.payoutReference,
    required this.date,
    required this.amount,
    required this.grossAmount,
    required this.platformFee,
    this.platformFeePercent = 15,
    required this.status,
    required this.bankAccountName,
    required this.maskedAccountNumber,
    required this.transactionStatus,
  });

  String get formattedAmount => '£${amount.toStringAsFixed(2)}';
  String get formattedGrossAmount => '£${grossAmount.toStringAsFixed(2)}';
  String get formattedPlatformFee => '-£${platformFee.toStringAsFixed(2)}';

  String get statusLabel {
    switch (status) {
      case PayoutStatus.paid:
        return 'Paid';
      case PayoutStatus.processing:
        return 'Processing';
      case PayoutStatus.pending:
        return 'Pending';
    }
  }

  /// Reference demonstration records matching UI reference screenshots 3 and 4
  static const List<ProviderPayoutRecord> referenceRecords = [
    ProviderPayoutRecord(
      id: 'PR-9021',
      projectTitle: 'Office HVAC Maintenance',
      payoutReference: 'PR-9021',
      date: 'Oct 12, 2023',
      amount: 1250.00,
      grossAmount: 1500.00,
      platformFee: 250.00,
      platformFeePercent: 15,
      status: PayoutStatus.paid,
      bankAccountName: 'Barclays',
      maskedAccountNumber: '•••• 4882',
      transactionStatus: 'Successfully processed and deposited.',
    ),
    ProviderPayoutRecord(
      id: 'PR-8842',
      projectTitle: 'Hotel Electrical Repair',
      payoutReference: 'PR-8842',
      date: 'Oct 10, 2023',
      amount: 850.00,
      grossAmount: 1000.00,
      platformFee: 150.00,
      platformFeePercent: 15,
      status: PayoutStatus.processing,
      bankAccountName: 'Barclays',
      maskedAccountNumber: '•••• 4882',
      transactionStatus: 'Processing batch transfer with clearing bank.',
    ),
    ProviderPayoutRecord(
      id: 'PR-8710',
      projectTitle: 'Commercial Plumbing Service',
      payoutReference: 'PR-8710',
      date: 'Oct 08, 2023',
      amount: 500.00,
      grossAmount: 588.24,
      platformFee: 88.24,
      platformFeePercent: 15,
      status: PayoutStatus.pending,
      bankAccountName: 'Barclays',
      maskedAccountNumber: '•••• 4882',
      transactionStatus: 'Pending client project sign-off and release.',
    ),
    ProviderPayoutRecord(
      id: 'PR-8555',
      projectTitle: 'Building Maintenance Contract',
      payoutReference: 'PR-8555',
      date: 'Oct 05, 2023',
      amount: 2200.00,
      grossAmount: 2588.24,
      platformFee: 388.24,
      platformFeePercent: 15,
      status: PayoutStatus.paid,
      bankAccountName: 'Barclays',
      maskedAccountNumber: '•••• 4882',
      transactionStatus: 'Successfully processed and deposited.',
    ),
  ];
}

