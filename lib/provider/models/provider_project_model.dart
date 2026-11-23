import 'package:intl/intl.dart';

/// Filter tabs for Provider My Projects screen
enum ProviderProjectTab {
  all,
  active,
  upcoming,
  completed,
}

/// Project status values representing actual backend assignment states
enum ProviderProjectStatus {
  inProgress,
  onHold,
  upcoming,
  completed,
  cancelled;

  String get displayName {
    switch (this) {
      case ProviderProjectStatus.inProgress:
        return 'IN PROGRESS';
      case ProviderProjectStatus.onHold:
        return 'ON HOLD';
      case ProviderProjectStatus.upcoming:
        return 'UPCOMING';
      case ProviderProjectStatus.completed:
        return 'COMPLETED';
      case ProviderProjectStatus.cancelled:
        return 'CANCELLED';
    }
  }

  static ProviderProjectStatus fromString(String? value) {
    if (value == null) return ProviderProjectStatus.upcoming;
    final lower = value.trim().toLowerCase();
    if (lower.contains('progress') || lower.contains('active')) {
      return ProviderProjectStatus.inProgress;
    }
    if (lower.contains('hold')) {
      return ProviderProjectStatus.onHold;
    }
    if (lower.contains('complete') || lower.contains('finish') || lower.contains('done')) {
      return ProviderProjectStatus.completed;
    }
    if (lower.contains('cancel')) {
      return ProviderProjectStatus.cancelled;
    }
    return ProviderProjectStatus.upcoming;
  }
}

/// Payment status values driven by actual payment data
enum ProviderPaymentStatus {
  none,
  paid,
  unpaid;

  String get displayName {
    switch (this) {
      case ProviderPaymentStatus.paid:
        return 'PAID';
      case ProviderPaymentStatus.unpaid:
        return 'UNPAID';
      case ProviderPaymentStatus.none:
        return '';
    }
  }

  static ProviderPaymentStatus fromString(String? value) {
    if (value == null) return ProviderPaymentStatus.none;
    final lower = value.trim().toLowerCase();
    if (lower == 'paid') return ProviderPaymentStatus.paid;
    if (lower == 'unpaid' || lower == 'pending') return ProviderPaymentStatus.unpaid;
    return ProviderPaymentStatus.none;
  }
}

/// Data model representing a Provider Assigned Project item
class ProviderProjectModel {
  final String id;
  final String title;
  final String clientName;
  final String siteLocation;
  final ProviderProjectStatus status;
  final DateTime? startDate;
  final DateTime? scheduledDateTime;
  final DateTime? completionDate;
  final String serviceCategory;
  final int? progressPercentage;
  final String? nextStage;
  final double? agreedValue;
  final String currency;
  final ProviderPaymentStatus paymentStatus;
  final String? assignedTeamName;
  final String? assignedTeamAvatar;
  final String? description;

  const ProviderProjectModel({
    required this.id,
    required this.title,
    required this.clientName,
    required this.siteLocation,
    required this.status,
    this.startDate,
    this.scheduledDateTime,
    this.completionDate,
    required this.serviceCategory,
    this.progressPercentage,
    this.nextStage,
    this.agreedValue,
    this.currency = 'GBP',
    this.paymentStatus = ProviderPaymentStatus.none,
    this.assignedTeamName,
    this.assignedTeamAvatar,
    this.description,
  });

  /// Short formatted date (e.g. "Oct 24, 2023")
  String get formattedStartDate {
    if (startDate == null) return '';
    return DateFormat('MMM d, yyyy').format(startDate!);
  }

  /// Scheduled date and time string (e.g. "Oct 26, 2023 - 09:30 AM")
  String get formattedScheduledDateTime {
    if (scheduledDateTime == null) return '';
    final date = DateFormat('MMM d, yyyy').format(scheduledDateTime!);
    final time = DateFormat('hh:mm a').format(scheduledDateTime!);
    return '$date - $time';
  }

  /// Formatted scheduled date and time matching reference (e.g. "12 August 2026 • 2:00 PM")
  String get formattedScheduledDateTimeLong {
    if (scheduledDateTime != null) {
      final date = DateFormat('d MMMM yyyy').format(scheduledDateTime!);
      final time = DateFormat('h:mm a').format(scheduledDateTime!);
      return '$date • $time';
    }
    if (startDate != null) {
      return DateFormat('d MMMM yyyy').format(startDate!);
    }
    return 'Schedule pending';
  }

  /// Short completion date string (e.g. "Oct 20, 2023")
  String get formattedCompletionDate {
    if (completionDate == null) return '';
    return DateFormat('MMM d, yyyy').format(completionDate!);
  }

  /// Currency symbol resolution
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
        return '£';
      default:
        return currency.isNotEmpty ? currency : '£';
    }
  }

  /// Formatted value string
  String get formattedValue {
    if (agreedValue == null) return 'Pending Value';
    final parts = agreedValue!.toStringAsFixed(2).split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '$currencySymbol$integerPart.${parts[1]}';
  }

  ProviderProjectModel copyWith({
    String? id,
    String? title,
    String? clientName,
    String? siteLocation,
    ProviderProjectStatus? status,
    DateTime? startDate,
    DateTime? scheduledDateTime,
    DateTime? completionDate,
    String? serviceCategory,
    int? progressPercentage,
    String? nextStage,
    double? agreedValue,
    String? currency,
    ProviderPaymentStatus? paymentStatus,
    String? assignedTeamName,
    String? assignedTeamAvatar,
    String? description,
  }) {
    return ProviderProjectModel(
      id: id ?? this.id,
      title: title ?? this.title,
      clientName: clientName ?? this.clientName,
      siteLocation: siteLocation ?? this.siteLocation,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      scheduledDateTime: scheduledDateTime ?? this.scheduledDateTime,
      completionDate: completionDate ?? this.completionDate,
      serviceCategory: serviceCategory ?? this.serviceCategory,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      nextStage: nextStage ?? this.nextStage,
      agreedValue: agreedValue ?? this.agreedValue,
      currency: currency ?? this.currency,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      assignedTeamName: assignedTeamName ?? this.assignedTeamName,
      assignedTeamAvatar: assignedTeamAvatar ?? this.assignedTeamAvatar,
      description: description ?? this.description,
    );
  }

  factory ProviderProjectModel.fromJson(Map<String, dynamic> json) {
    DateTime? sDate;
    if (json['startDate'] != null) {
      sDate = DateTime.tryParse(json['startDate'].toString());
    }

    DateTime? schDate;
    if (json['scheduledDateTime'] != null || json['scheduledDate'] != null) {
      schDate = DateTime.tryParse(
          (json['scheduledDateTime'] ?? json['scheduledDate']).toString());
    }

    DateTime? cDate;
    if (json['completionDate'] != null) {
      cDate = DateTime.tryParse(json['completionDate'].toString());
    }

    double? val;
    final rawVal = json['agreedValue'] ?? json['estimatedValue'] ?? json['value'];
    if (rawVal != null) {
      if (rawVal is num) {
        val = rawVal.toDouble();
      } else {
        val = double.tryParse(
            rawVal.toString().replaceAll(RegExp(r'[^\d.]'), ''));
      }
    }

    int? prog;
    final rawProg = json['progressPercentage'] ?? json['progress'];
    if (rawProg != null) {
      if (rawProg is num) {
        prog = rawProg.toInt();
      } else {
        prog = int.tryParse(rawProg.toString().replaceAll(RegExp(r'[^\d]'), ''));
      }
    }

    return ProviderProjectModel(
      id: json['id']?.toString() ??
          json['_id']?.toString() ??
          json['projectId']?.toString() ??
          '',
      title: json['title']?.toString() ??
          json['projectName']?.toString() ??
          'Project',
      clientName: json['clientName']?.toString() ??
          json['clientCompany']?.toString() ??
          json['client']?.toString() ??
          'Client',
      siteLocation: json['siteLocation']?.toString() ??
          json['location']?.toString() ??
          'Location',
      status: ProviderProjectStatus.fromString(json['status']?.toString()),
      startDate: sDate,
      scheduledDateTime: schDate,
      completionDate: cDate,
      serviceCategory: json['serviceCategory']?.toString() ??
          json['service']?.toString() ??
          json['categoryName']?.toString() ??
          'General Maintenance',
      progressPercentage: prog,
      nextStage: json['nextStage']?.toString(),
      agreedValue: val,
      currency: json['currency']?.toString() ?? 'GBP',
      paymentStatus:
          ProviderPaymentStatus.fromString(json['paymentStatus']?.toString()),
      assignedTeamName: json['assignedTeamName']?.toString() ??
          json['assignedTeam']?.toString(),
      assignedTeamAvatar: json['assignedTeamAvatar']?.toString() ??
          json['avatarUrl']?.toString(),
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'clientName': clientName,
        'siteLocation': siteLocation,
        'status': status.displayName,
        'startDate': startDate?.toIso8601String(),
        'scheduledDateTime': scheduledDateTime?.toIso8601String(),
        'completionDate': completionDate?.toIso8601String(),
        'serviceCategory': serviceCategory,
        'progressPercentage': progressPercentage,
        'nextStage': nextStage,
        'agreedValue': agreedValue,
        'currency': currency,
        'paymentStatus': paymentStatus.displayName,
        'assignedTeamName': assignedTeamName,
        'assignedTeamAvatar': assignedTeamAvatar,
        'description': description,
      };
}

