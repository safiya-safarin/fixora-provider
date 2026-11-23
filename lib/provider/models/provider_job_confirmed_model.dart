import 'package:intl/intl.dart';

/// Model representing a confirmed job assignment for Service Providers
class ProviderJobConfirmedModel {
  final String projectId;
  final String projectName;
  final String clientName;
  final String siteLocation;
  final double agreedValue;
  final String currency;
  final DateTime? scheduledDate;
  final String status;
  final String? notificationId;
  final String? notes;

  const ProviderJobConfirmedModel({
    required this.projectId,
    required this.projectName,
    required this.clientName,
    required this.siteLocation,
    required this.agreedValue,
    this.currency = 'USD',
    this.scheduledDate,
    this.status = 'SCHEDULED',
    this.notificationId,
    this.notes,
  });

  /// Short formatted date for badge (e.g. "Oct 26, 2024")
  String get formattedScheduledDate {
    if (scheduledDate == null) return 'Date pending';
    return DateFormat('MMM d, yyyy').format(scheduledDate!);
  }

  /// Badge text matching Screenshot 4: "Scheduled for Oct 26, 2024"
  String get scheduledBadgeText {
    if (scheduledDate == null) return 'Schedule date pending';
    return 'Scheduled for $formattedScheduledDate';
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
        return currency.isNotEmpty ? currency : '\$';
    }
  }

  /// Formatted agreed value (e.g. "$1,250.00" or "£540.00")
  String get formattedAgreedValue {
    final parts = agreedValue.toStringAsFixed(2).split('.');
    final integerPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '$currencySymbol$integerPart.${parts[1]}';
  }

  factory ProviderJobConfirmedModel.fromJson(Map<String, dynamic> json) {
    // Project ID
    final pid = json['projectId']?.toString() ??
        json['id']?.toString() ??
        json['_id']?.toString() ??
        json['rfqId']?.toString() ??
        '';

    // Project Name
    final pName = json['projectName']?.toString() ??
        json['title']?.toString() ??
        json['projectTitle']?.toString() ??
        json['serviceName']?.toString() ??
        'Project';

    // Client Name
    final cName = json['clientName']?.toString() ??
        json['client']?.toString() ??
        json['clientCompany']?.toString() ??
        json['companyName']?.toString() ??
        'Client';

    // Site Location
    final loc = json['siteLocation']?.toString() ??
        json['location']?.toString() ??
        json['address']?.toString() ??
        'Location';

    // Agreed Value
    double val = 0.0;
    final rawVal = json['agreedValue'] ??
        json['value'] ??
        json['amount'] ??
        json['estimatedValue'];
    if (rawVal != null) {
      if (rawVal is num) {
        val = rawVal.toDouble();
      } else {
        val = double.tryParse(
                rawVal.toString().replaceAll(RegExp(r'[^\d.]'), '')) ??
            0.0;
      }
    }

    // Currency
    final curr = json['currency']?.toString() ??
        json['currencySymbol']?.toString() ??
        'USD';

    // Scheduled Date
    DateTime? sDate;
    final rawDate =
        json['scheduledDate'] ?? json['startDate'] ?? json['date'];
    if (rawDate != null) {
      if (rawDate is DateTime) {
        sDate = rawDate;
      } else {
        sDate = DateTime.tryParse(rawDate.toString());
      }
    }

    // Status
    final stat = json['status']?.toString() ?? 'SCHEDULED';

    return ProviderJobConfirmedModel(
      projectId: pid,
      projectName: pName,
      clientName: cName,
      siteLocation: loc,
      agreedValue: val,
      currency: curr,
      scheduledDate: sDate,
      status: stat,
      notificationId: json['notificationId']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'projectName': projectName,
        'clientName': clientName,
        'siteLocation': siteLocation,
        'agreedValue': agreedValue,
        'currency': currency,
        'scheduledDate': scheduledDate?.toIso8601String(),
        'status': status,
        if (notificationId != null) 'notificationId': notificationId,
        if (notes != null) 'notes': notes,
      };
}

