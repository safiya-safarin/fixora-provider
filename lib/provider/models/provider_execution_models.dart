import 'package:intl/intl.dart';

/// Represents a live work session on an assigned project
class ProviderWorkSessionModel {
  final String projectId;
  final String sessionId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool isPaused;
  final String? sessionLocation;

  const ProviderWorkSessionModel({
    required this.projectId,
    required this.sessionId,
    required this.startedAt,
    this.endedAt,
    this.isPaused = false,
    this.sessionLocation,
  });

  /// Calculate live elapsed duration since session start
  Duration get elapsedDuration {
    final end = endedAt ?? DateTime.now();
    final diff = end.difference(startedAt);
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Format elapsed duration as hh:mm:ss (e.g. "02:45:12")
  String get formattedElapsed {
    final d = elapsedDuration;
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'sessionId': sessionId,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'isPaused': isPaused,
        'sessionLocation': sessionLocation,
      };

  factory ProviderWorkSessionModel.fromJson(Map<String, dynamic> json) {
    return ProviderWorkSessionModel(
      projectId: json['projectId']?.toString() ?? '',
      sessionId: json['sessionId']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      startedAt: json['startedAt'] != null
          ? DateTime.tryParse(json['startedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      endedAt: json['endedAt'] != null
          ? DateTime.tryParse(json['endedAt'].toString())
          : null,
      isPaused: json['isPaused'] == true,
      sessionLocation: json['sessionLocation']?.toString(),
    );
  }

  ProviderWorkSessionModel copyWith({
    String? projectId,
    String? sessionId,
    DateTime? startedAt,
    DateTime? endedAt,
    bool? isPaused,
    String? sessionLocation,
  }) {
    return ProviderWorkSessionModel(
      projectId: projectId ?? this.projectId,
      sessionId: sessionId ?? this.sessionId,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      isPaused: isPaused ?? this.isPaused,
      sessionLocation: sessionLocation ?? this.sessionLocation,
    );
  }
}

/// Represents an activity item in the live work session
class ProviderProjectActivityModel {
  final String id;
  final String projectId;
  final String title;
  final String? description;
  final DateTime timestamp;
  final String? userName;
  final String? userAvatar;
  final String type; // 'start', 'photo', 'note', 'material', 'issue'
  final List<String> attachments;

  const ProviderProjectActivityModel({
    required this.id,
    required this.projectId,
    required this.title,
    this.description,
    required this.timestamp,
    this.userName,
    this.userAvatar,
    required this.type,
    this.attachments = const [],
  });

  String get timeAgo {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ${diff.inMinutes % 60}m ago';
    return DateFormat('MMM d, h:mm a').format(timestamp);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'title': title,
        'description': description,
        'timestamp': timestamp.toIso8601String(),
        'userName': userName,
        'userAvatar': userAvatar,
        'type': type,
        'attachments': attachments,
      };

  factory ProviderProjectActivityModel.fromJson(Map<String, dynamic> json) {
    return ProviderProjectActivityModel(
      id: json['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: json['projectId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
          : DateTime.now(),
      userName: json['userName']?.toString(),
      userAvatar: json['userAvatar']?.toString(),
      type: json['type']?.toString() ?? 'note',
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}

/// Represents a material recorded by the provider during live work
class ProviderProjectMaterialModel {
  final String id;
  final String projectId;
  final String name;
  final double quantity;
  final String unit;
  final String? notes;
  final DateTime recordedAt;

  const ProviderProjectMaterialModel({
    required this.id,
    required this.projectId,
    required this.name,
    required this.quantity,
    this.unit = 'units',
    this.notes,
    required this.recordedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'projectId': projectId,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'notes': notes,
        'recordedAt': recordedAt.toIso8601String(),
      };

  factory ProviderProjectMaterialModel.fromJson(Map<String, dynamic> json) {
    return ProviderProjectMaterialModel(
      id: json['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: json['projectId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: json['unit']?.toString() ?? 'units',
      notes: json['notes']?.toString(),
      recordedAt: json['recordedAt'] != null
          ? DateTime.tryParse(json['recordedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// Represents the completed work report submitted for verification
class ProviderCompletionReportModel {
  final String projectId;
  final String durationText;
  final int teamCount;
  final int tasksPercentage;
  final List<String> photoUrls;
  final String providerNotes;
  final bool isGpsVerified;
  final bool isEncryptedAudit;
  final DateTime submittedAt;
  final String status; // 'pending_verification', 'verified', 'approved'

  const ProviderCompletionReportModel({
    required this.projectId,
    this.durationText = '5h 45m',
    this.teamCount = 3,
    this.tasksPercentage = 100,
    this.photoUrls = const [],
    required this.providerNotes,
    this.isGpsVerified = true,
    this.isEncryptedAudit = true,
    required this.submittedAt,
    this.status = 'pending_verification',
  });

  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'durationText': durationText,
        'teamCount': teamCount,
        'tasksPercentage': tasksPercentage,
        'photoUrls': photoUrls,
        'providerNotes': providerNotes,
        'isGpsVerified': isGpsVerified,
        'isEncryptedAudit': isEncryptedAudit,
        'submittedAt': submittedAt.toIso8601String(),
        'status': status,
      };

  factory ProviderCompletionReportModel.fromJson(Map<String, dynamic> json) {
    return ProviderCompletionReportModel(
      projectId: json['projectId']?.toString() ?? '',
      durationText: json['durationText']?.toString() ?? '5h 45m',
      teamCount: (json['teamCount'] as num?)?.toInt() ?? 3,
      tasksPercentage: (json['tasksPercentage'] as num?)?.toInt() ?? 100,
      photoUrls: (json['photoUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      providerNotes: json['providerNotes']?.toString() ?? '',
      isGpsVerified: json['isGpsVerified'] != false,
      isEncryptedAudit: json['isEncryptedAudit'] != false,
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      status: json['status']?.toString() ?? 'pending_verification',
    );
  }
}

/// Represents a single stage in the payment processing timeline
class ProviderTimelineStageModel {
  final String title;
  final String subtitle;
  final DateTime? date;
  final String stageStatus; // 'completed', 'inProgress', 'pending'

  const ProviderTimelineStageModel({
    required this.title,
    required this.subtitle,
    this.date,
    required this.stageStatus,
  });

  String get formattedDate {
    if (date == null) return '';
    return DateFormat('MMM d, yyyy').format(date!).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'date': date?.toIso8601String(),
        'stageStatus': stageStatus,
      };

  factory ProviderTimelineStageModel.fromJson(Map<String, dynamic> json) {
    return ProviderTimelineStageModel(
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString())
          : null,
      stageStatus: json['stageStatus']?.toString() ?? 'pending',
    );
  }
}

/// Represents the payment request submitted by the provider
class ProviderPaymentRequestModel {
  final String projectId;
  final String invoiceNumber;
  final DateTime invoiceDate;
  final String paymentDescription;
  final String? invoiceFileName;
  final String? invoiceFilePath;
  final double totalProjectAmount;
  final double advanceReceived;
  final double remainingBalance;
  final double amountRequested;
  final String currency;
  final DateTime requestedAt;

  const ProviderPaymentRequestModel({
    required this.projectId,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.paymentDescription,
    this.invoiceFileName,
    this.invoiceFilePath,
    required this.totalProjectAmount,
    required this.advanceReceived,
    required this.remainingBalance,
    required this.amountRequested,
    this.currency = 'GBP',
    required this.requestedAt,
  });

  String get currencySymbol {
    switch (currency.toUpperCase()) {
      case 'USD':
      case '\$':
        return '\$';
      case 'EUR':
      case '€':
        return '€';
      case 'GBP':
      case '£':
      default:
        return '£';
    }
  }

  String get formattedTotalProjectAmount =>
      '$currencySymbol${totalProjectAmount.toStringAsFixed(2)}';
  String get formattedAdvanceReceived =>
      '$currencySymbol${advanceReceived.toStringAsFixed(2)}';
  String get formattedRemainingBalance =>
      '$currencySymbol${remainingBalance.toStringAsFixed(2)}';
  String get formattedAmountRequested =>
      '$currencySymbol${amountRequested.toStringAsFixed(2)}';

  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'invoiceNumber': invoiceNumber,
        'invoiceDate': invoiceDate.toIso8601String(),
        'paymentDescription': paymentDescription,
        'invoiceFileName': invoiceFileName,
        'invoiceFilePath': invoiceFilePath,
        'totalProjectAmount': totalProjectAmount,
        'advanceReceived': advanceReceived,
        'remainingBalance': remainingBalance,
        'amountRequested': amountRequested,
        'currency': currency,
        'requestedAt': requestedAt.toIso8601String(),
      };

  factory ProviderPaymentRequestModel.fromJson(Map<String, dynamic> json) {
    return ProviderPaymentRequestModel(
      projectId: json['projectId']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? 'INV-2026-001',
      invoiceDate: json['invoiceDate'] != null
          ? DateTime.tryParse(json['invoiceDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      paymentDescription: json['paymentDescription']?.toString() ?? '',
      invoiceFileName: json['invoiceFileName']?.toString(),
      invoiceFilePath: json['invoiceFilePath']?.toString(),
      totalProjectAmount:
          (json['totalProjectAmount'] as num?)?.toDouble() ?? 1500.0,
      advanceReceived: (json['advanceReceived'] as num?)?.toDouble() ?? 900.0,
      remainingBalance: (json['remainingBalance'] as num?)?.toDouble() ?? 600.0,
      amountRequested: (json['amountRequested'] as num?)?.toDouble() ?? 600.0,
      currency: json['currency']?.toString() ?? 'GBP',
      requestedAt: json['requestedAt'] != null
          ? DateTime.tryParse(json['requestedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

/// Represents the payment status and tracking timeline
class ProviderPaymentStatusModel {
  final String projectId;
  final String projectName;
  final String invoiceNumber;
  final DateTime requestDate;
  final double amountRequested;
  final double totalProjectAmount;
  final double advanceReceived;
  final double remainingPayment;
  final String status; // 'Pending', 'Processing', 'Approved', 'Paid', 'Rejected'
  final List<ProviderTimelineStageModel> timeline;
  final String currency;
  final String? invoiceDownloadUrl;

  const ProviderPaymentStatusModel({
    required this.projectId,
    required this.projectName,
    required this.invoiceNumber,
    required this.requestDate,
    required this.amountRequested,
    required this.totalProjectAmount,
    required this.advanceReceived,
    required this.remainingPayment,
    required this.status,
    required this.timeline,
    this.currency = 'GBP',
    this.invoiceDownloadUrl,
  });

  String get currencySymbol {
    switch (currency.toUpperCase()) {
      case 'USD':
      case '\$':
        return '\$';
      case 'EUR':
      case '€':
        return '€';
      case 'GBP':
      case '£':
      default:
        return '£';
    }
  }

  String get formattedAmountRequested =>
      '$currencySymbol${amountRequested.toStringAsFixed(2)}';
  String get formattedTotalProjectAmount =>
      '$currencySymbol${totalProjectAmount.toStringAsFixed(2)}';
  String get formattedAdvanceReceived =>
      '$currencySymbol${advanceReceived.toStringAsFixed(2)}';
  String get formattedRemainingPayment =>
      '$currencySymbol${remainingPayment.toStringAsFixed(2)}';

  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'projectName': projectName,
        'invoiceNumber': invoiceNumber,
        'requestDate': requestDate.toIso8601String(),
        'amountRequested': amountRequested,
        'totalProjectAmount': totalProjectAmount,
        'advanceReceived': advanceReceived,
        'remainingPayment': remainingPayment,
        'status': status,
        'timeline': timeline.map((e) => e.toJson()).toList(),
        'currency': currency,
        'invoiceDownloadUrl': invoiceDownloadUrl,
      };

  factory ProviderPaymentStatusModel.fromJson(Map<String, dynamic> json) {
    return ProviderPaymentStatusModel(
      projectId: json['projectId']?.toString() ?? '',
      projectName: json['projectName']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? 'INV-2026-001',
      requestDate: json['requestDate'] != null
          ? DateTime.tryParse(json['requestDate'].toString()) ?? DateTime.now()
          : DateTime.now(),
      amountRequested: (json['amountRequested'] as num?)?.toDouble() ?? 600.0,
      totalProjectAmount:
          (json['totalProjectAmount'] as num?)?.toDouble() ?? 1500.0,
      advanceReceived: (json['advanceReceived'] as num?)?.toDouble() ?? 900.0,
      remainingPayment: (json['remainingPayment'] as num?)?.toDouble() ?? 600.0,
      status: json['status']?.toString() ?? 'Pending',
      timeline: (json['timeline'] as List<dynamic>?)
              ?.map((e) =>
                  ProviderTimelineStageModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      currency: json['currency']?.toString() ?? 'GBP',
      invoiceDownloadUrl: json['invoiceDownloadUrl']?.toString(),
    );
  }
}

