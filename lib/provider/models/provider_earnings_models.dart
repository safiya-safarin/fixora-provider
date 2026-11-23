/// Financial summary data model for the Provider Earnings module
class ProviderEarningsSummary {
  final double totalEarnings;
  final String periodLabel;
  final double changePercentage;
  final double availableForPayout;
  final double pendingPayout;
  final double totalEarned;
  final double thisMonthEarned;
  final double totalPaidOut;
  final String currencySymbol;

  const ProviderEarningsSummary({
    required this.totalEarnings,
    this.periodLabel = 'Oct',
    this.changePercentage = 12.0,
    required this.availableForPayout,
    required this.pendingPayout,
    required this.totalEarned,
    required this.thisMonthEarned,
    required this.totalPaidOut,
    this.currencySymbol = '\$',
  });

  factory ProviderEarningsSummary.fromJson(Map<String, dynamic> json) {
    return ProviderEarningsSummary(
      totalEarnings: (json['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      periodLabel: json['periodLabel'] as String? ?? 'Oct',
      changePercentage: (json['changePercentage'] as num?)?.toDouble() ?? 0.0,
      availableForPayout:
          (json['availableForPayout'] as num?)?.toDouble() ?? 0.0,
      pendingPayout: (json['pendingPayout'] as num?)?.toDouble() ?? 0.0,
      totalEarned: (json['totalEarned'] as num?)?.toDouble() ?? 0.0,
      thisMonthEarned: (json['thisMonthEarned'] as num?)?.toDouble() ?? 0.0,
      totalPaidOut: (json['totalPaidOut'] as num?)?.toDouble() ?? 0.0,
      currencySymbol: json['currencySymbol'] as String? ?? '\$',
    );
  }

  Map<String, dynamic> toJson() => {
        'totalEarnings': totalEarnings,
        'periodLabel': periodLabel,
        'changePercentage': changePercentage,
        'availableForPayout': availableForPayout,
        'pendingPayout': pendingPayout,
        'totalEarned': totalEarned,
        'thisMonthEarned': thisMonthEarned,
        'totalPaidOut': totalPaidOut,
        'currencySymbol': currencySymbol,
      };

  /// Reference defaults matching Screenshot 1
  static const ProviderEarningsSummary reference = ProviderEarningsSummary(
    totalEarnings: 4250.00,
    periodLabel: 'Oct',
    changePercentage: 12.0,
    availableForPayout: 1120.00,
    pendingPayout: 850.00,
    totalEarned: 24500.00,
    thisMonthEarned: 4250.00,
    totalPaidOut: 22530.00,
    currencySymbol: '\$',
  );
}

/// Data point model for the historical earnings chart
class ProviderEarningsChartPoint {
  final String month;
  final double amount;

  const ProviderEarningsChartPoint({
    required this.month,
    required this.amount,
  });

  factory ProviderEarningsChartPoint.fromJson(Map<String, dynamic> json) {
    return ProviderEarningsChartPoint(
      month: json['month'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'month': month,
        'amount': amount,
      };

  /// Reference historical data matching Screenshot 1 (Jun - Oct)
  static const List<ProviderEarningsChartPoint> referenceSeries = [
    ProviderEarningsChartPoint(month: 'Jun', amount: 2600.0),
    ProviderEarningsChartPoint(month: 'Jul', amount: 3300.0),
    ProviderEarningsChartPoint(month: 'Aug', amount: 2900.0),
    ProviderEarningsChartPoint(month: 'Sep', amount: 3700.0),
    ProviderEarningsChartPoint(month: 'Oct', amount: 4250.0),
  ];
}

/// Transaction record model for Recent Earnings and Payment History
class ProviderEarningTransaction {
  final String id;
  final String projectId;
  final String projectName;
  final String? clientName;
  final DateTime date;
  final double amount;
  final String status; // 'paid', 'processing', 'pending'
  final String category; // 'hvac', 'plumbing', 'electrical', 'cleaning'
  final String? invoiceNumber;
  final String? paymentReference;
  final String currencySymbol;

  const ProviderEarningTransaction({
    required this.id,
    required this.projectId,
    required this.projectName,
    this.clientName,
    required this.date,
    required this.amount,
    required this.status,
    required this.category,
    this.invoiceNumber,
    this.paymentReference,
    this.currencySymbol = '\$',
  });

  factory ProviderEarningTransaction.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    if (json['date'] is String) {
      parsedDate = DateTime.tryParse(json['date'] as String) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    return ProviderEarningTransaction(
      id: json['id'] as String? ?? 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      projectId: json['projectId'] as String? ?? '',
      projectName: json['projectName'] as String? ?? 'Service Project',
      clientName: json['clientName'] as String?,
      date: parsedDate,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: (json['status'] as String? ?? 'pending').toLowerCase(),
      category: (json['category'] as String? ?? 'cleaning').toLowerCase(),
      invoiceNumber: json['invoiceNumber'] as String?,
      paymentReference: json['paymentReference'] as String? ?? json['id'] as String?,
      currencySymbol: json['currencySymbol'] as String? ?? '\$',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'projectName': projectName,
        'clientName': clientName,
        'date': date.toIso8601String(),
        'amount': amount,
        'status': status,
        'category': category,
        'invoiceNumber': invoiceNumber,
        'paymentReference': paymentReference,
        'currencySymbol': currencySymbol,
      };

  /// Reference transactions matching Screenshot 1 & 2
  static final List<ProviderEarningTransaction> referenceTransactions = [
    ProviderEarningTransaction(
      id: 'TXN-8902',
      projectId: 'PRJ-101',
      projectName: 'AC Unit Maintenance - Block B',
      clientName: 'Commercial Property Group',
      date: DateTime(2023, 10, 30, 10, 45),
      amount: 1250.00,
      status: 'paid',
      category: 'hvac',
      invoiceNumber: 'INV-2023-8902',
      paymentReference: '#TXN-8902',
    ),
    ProviderEarningTransaction(
      id: 'TXN-8845',
      projectId: 'PRJ-102',
      projectName: 'Emergency Pipe Repair',
      clientName: 'Metro Facilities Ltd',
      date: DateTime(2023, 10, 28, 11, 30),
      amount: 450.00,
      status: 'processing',
      category: 'plumbing',
      invoiceNumber: 'INV-2023-8845',
      paymentReference: '#TXN-8845',
    ),
    ProviderEarningTransaction(
      id: 'TXN-8810',
      projectId: 'PRJ-103',
      projectName: 'Quarterly HVAC Inspection',
      clientName: 'Global Plaza Management',
      date: DateTime(2023, 10, 25, 9, 15),
      amount: 900.00,
      status: 'pending',
      category: 'hvac',
      invoiceNumber: 'INV-2023-8810',
      paymentReference: '#TXN-8810',
    ),
  ];
}

/// Bank account model for payout settings and bank management
class ProviderBankAccount {
  final String id;
  final String bankName;
  final String accountHolderName;
  final String maskedAccountNumber;
  final String ifscOrRouting;
  final String? sortCode;
  final String country;
  final String accountType; // 'Savings', 'Current', 'Business'
  final bool isVerified;
  final bool isPreferred;
  final String verificationStatus; // 'verified', 'pending', 'action_required', 'failed'
  final String? verificationFailureReason;
  final String? subtitle;

  const ProviderBankAccount({
    required this.id,
    required this.bankName,
    required this.accountHolderName,
    required this.maskedAccountNumber,
    required this.ifscOrRouting,
    this.sortCode,
    this.country = 'India',
    this.accountType = 'Savings',
    this.isVerified = true,
    this.isPreferred = true,
    this.verificationStatus = 'verified',
    this.verificationFailureReason,
    this.subtitle,
  });

  factory ProviderBankAccount.fromJson(Map<String, dynamic> json) {
    return ProviderBankAccount(
      id: json['id'] as String? ?? 'BNK-${DateTime.now().millisecondsSinceEpoch}',
      bankName: json['bankName'] as String? ?? 'Bank Account',
      accountHolderName: json['accountHolderName'] as String? ?? '',
      maskedAccountNumber: json['maskedAccountNumber'] as String? ?? '**** 0000',
      ifscOrRouting: json['ifscOrRouting'] as String? ?? '****0000',
      sortCode: json['sortCode'] as String?,
      country: json['country'] as String? ?? 'India',
      accountType: json['accountType'] as String? ?? 'Savings',
      isVerified: json['isVerified'] as bool? ?? false,
      isPreferred: json['isPreferred'] as bool? ?? false,
      verificationStatus: json['verificationStatus'] as String? ??
          ((json['isVerified'] == true) ? 'verified' : 'pending'),
      verificationFailureReason: json['verificationFailureReason'] as String?,
      subtitle: json['subtitle'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'bankName': bankName,
        'accountHolderName': accountHolderName,
        'maskedAccountNumber': maskedAccountNumber,
        'ifscOrRouting': ifscOrRouting,
        'sortCode': sortCode,
        'country': country,
        'accountType': accountType,
        'isVerified': isVerified,
        'isPreferred': isPreferred,
        'verificationStatus': verificationStatus,
        'verificationFailureReason': verificationFailureReason,
        'subtitle': subtitle,
      };

  ProviderBankAccount copyWith({
    String? id,
    String? bankName,
    String? accountHolderName,
    String? maskedAccountNumber,
    String? ifscOrRouting,
    String? sortCode,
    String? country,
    String? accountType,
    bool? isVerified,
    bool? isPreferred,
    String? verificationStatus,
    String? verificationFailureReason,
    String? subtitle,
  }) {
    return ProviderBankAccount(
      id: id ?? this.id,
      bankName: bankName ?? this.bankName,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      maskedAccountNumber: maskedAccountNumber ?? this.maskedAccountNumber,
      ifscOrRouting: ifscOrRouting ?? this.ifscOrRouting,
      sortCode: sortCode ?? this.sortCode,
      country: country ?? this.country,
      accountType: accountType ?? this.accountType,
      isVerified: isVerified ?? this.isVerified,
      isPreferred: isPreferred ?? this.isPreferred,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationFailureReason:
          verificationFailureReason ?? this.verificationFailureReason,
      subtitle: subtitle ?? this.subtitle,
    );
  }

  /// Reference accounts matching Screenshots 3 & 4
  static const ProviderBankAccount primaryAccount = ProviderBankAccount(
    id: 'BNK-SC-01',
    bankName: 'Standard Chartered Bank',
    accountHolderName: 'Global Services LLC',
    maskedAccountNumber: '**** 5878',
    ifscOrRouting: '****0012',
    sortCode: '30-45-67',
    country: 'India',
    accountType: 'Savings',
    isVerified: true,
    isPreferred: true,
    verificationStatus: 'verified',
    subtitle: null,
  );

  static const ProviderBankAccount actionRequiredAccount = ProviderBankAccount(
    id: 'BNK-HDFC-02',
    bankName: 'HDFC Bank',
    accountHolderName: 'Global Services LLC',
    maskedAccountNumber: '**** 9012',
    ifscOrRouting: '**** HDFC',
    sortCode: null,
    country: 'India',
    accountType: 'Savings',
    isVerified: false,
    isPreferred: false,
    verificationStatus: 'action_required',
    verificationFailureReason: 'Verification failed - please re-upload ID',
    subtitle: 'Primary Salary Account',
  );
}

/// Preferences model for payout notifications and schedule
class ProviderPayoutPreferences {
  final bool payoutNotifications;
  final bool paymentReceiptNotifications;
  final String preferredPayoutMethod;
  final String? nextPayoutDate;
  final String payoutScheduleStatus;

  const ProviderPayoutPreferences({
    this.payoutNotifications = true,
    this.paymentReceiptNotifications = false,
    this.preferredPayoutMethod = 'Bank Transfer',
    this.nextPayoutDate = 'Nov 15, 2023',
    this.payoutScheduleStatus = 'ACTIVE',
  });

  factory ProviderPayoutPreferences.fromJson(Map<String, dynamic> json) {
    return ProviderPayoutPreferences(
      payoutNotifications: json['payoutNotifications'] as bool? ?? true,
      paymentReceiptNotifications:
          json['paymentReceiptNotifications'] as bool? ?? false,
      preferredPayoutMethod:
          json['preferredPayoutMethod'] as String? ?? 'Bank Transfer',
      nextPayoutDate: json['nextPayoutDate'] as String? ?? 'Nov 15, 2023',
      payoutScheduleStatus:
          json['payoutScheduleStatus'] as String? ?? 'ACTIVE',
    );
  }

  Map<String, dynamic> toJson() => {
        'payoutNotifications': payoutNotifications,
        'paymentReceiptNotifications': paymentReceiptNotifications,
        'preferredPayoutMethod': preferredPayoutMethod,
        'nextPayoutDate': nextPayoutDate,
        'payoutScheduleStatus': payoutScheduleStatus,
      };

  ProviderPayoutPreferences copyWith({
    bool? payoutNotifications,
    bool? paymentReceiptNotifications,
    String? preferredPayoutMethod,
    String? nextPayoutDate,
    String? payoutScheduleStatus,
  }) {
    return ProviderPayoutPreferences(
      payoutNotifications: payoutNotifications ?? this.payoutNotifications,
      paymentReceiptNotifications:
          paymentReceiptNotifications ?? this.paymentReceiptNotifications,
      preferredPayoutMethod:
          preferredPayoutMethod ?? this.preferredPayoutMethod,
      nextPayoutDate: nextPayoutDate ?? this.nextPayoutDate,
      payoutScheduleStatus: payoutScheduleStatus ?? this.payoutScheduleStatus,
    );
  }
}
