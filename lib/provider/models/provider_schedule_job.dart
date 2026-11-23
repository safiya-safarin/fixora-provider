import 'package:intl/intl.dart';
import '../../shared/utils/schedule_time_helper.dart';

/// Status of a provider scheduled job
enum ProviderJobStatus {
  confirmed,
  pending,
  cancelled,
  inProgress;

  String get displayName {
    switch (this) {
      case ProviderJobStatus.confirmed:
        return 'CONFIRMED';
      case ProviderJobStatus.pending:
        return 'PENDING';
      case ProviderJobStatus.cancelled:
        return 'CANCELLED';
      case ProviderJobStatus.inProgress:
        return 'IN PROGRESS';
    }
  }

  static ProviderJobStatus fromString(String? value) {
    if (value == null) return ProviderJobStatus.confirmed;
    final lower = value.trim().toLowerCase();
    if (lower.contains('progress')) return ProviderJobStatus.inProgress;
    if (lower.contains('pend')) return ProviderJobStatus.pending;
    if (lower.contains('cancel')) return ProviderJobStatus.cancelled;
    return ProviderJobStatus.confirmed;
  }
}

/// Model representing a scheduled job item for Service Providers
class ProviderScheduleJob {
  final String id;
  final String title;
  final String clientOrCompany;
  final String location;
  final DateTime scheduledDateTime;
  final ProviderJobStatus status;
  final String? avatarUrl;
  final String? notes;
  final String? serviceType;

  const ProviderScheduleJob({
    required this.id,
    required this.title,
    required this.clientOrCompany,
    required this.location,
    required this.scheduledDateTime,
    this.status = ProviderJobStatus.confirmed,
    this.avatarUrl,
    this.notes,
    this.serviceType,
  });

  ProviderScheduleJob copyWith({
    String? id,
    String? title,
    String? clientOrCompany,
    String? location,
    DateTime? scheduledDateTime,
    ProviderJobStatus? status,
    String? avatarUrl,
    String? notes,
    String? serviceType,
  }) {
    return ProviderScheduleJob(
      id: id ?? this.id,
      title: title ?? this.title,
      clientOrCompany: clientOrCompany ?? this.clientOrCompany,
      location: location ?? this.location,
      scheduledDateTime: scheduledDateTime ?? this.scheduledDateTime,
      status: status ?? this.status,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      notes: notes ?? this.notes,
      serviceType: serviceType ?? this.serviceType,
    );
  }

  /// Formatted 12-hour time string with period (e.g. "09:00 AM", "02:00 PM")
  String get formattedTime12h => ScheduleTimeHelper.formatTime12h(scheduledDateTime);

  /// 12-hour time digits without period (e.g. "09:00", "11:30", "02:00")
  String get timeDigits12h {
    final hour12 = scheduledDateTime.hour % 12 == 0 ? 12 : scheduledDateTime.hour % 12;
    final hourStr = hour12.toString().padLeft(2, '0');
    final minStr = scheduledDateTime.minute.toString().padLeft(2, '0');
    return '$hourStr:$minStr';
  }

  /// AM or PM period string
  String get timePeriod => scheduledDateTime.hour >= 12 ? 'PM' : 'AM';

  /// Full formatted date (e.g. "October 24, 2023")
  String get formattedDate => DateFormat('MMMM d, yyyy').format(scheduledDateTime);

  /// Short formatted date (e.g. "Oct 24, 2023")
  String get formattedDateShort => DateFormat('MMM d, yyyy').format(scheduledDateTime);

  /// Month abbreviation in uppercase (e.g. "OCT")
  String get monthShort => DateFormat('MMM').format(scheduledDateTime).toUpperCase();

  /// Day number as string (e.g. "24")
  String get dayNumber => DateFormat('d').format(scheduledDateTime);

  /// Checks if this job falls on the same calendar day as [date]
  bool isSameDay(DateTime date) {
    return scheduledDateTime.year == date.year &&
        scheduledDateTime.month == date.month &&
        scheduledDateTime.day == date.day;
  }

  /// Checks if this job falls within the same week as [date]
  bool isSameWeek(DateTime date) {
    // Determine Monday of the week
    final weekday = date.weekday; // 1 = Mon, 7 = Sun
    final monday = DateTime(date.year, date.month, date.day).subtract(Duration(days: weekday - 1));
    final sunday = monday.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    return !scheduledDateTime.isBefore(monday) && !scheduledDateTime.isAfter(sunday);
  }

  /// Checks if this job falls within the same month as [date]
  bool isSameMonth(DateTime date) {
    return scheduledDateTime.year == date.year && scheduledDateTime.month == date.month;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'clientOrCompany': clientOrCompany,
      'location': location,
      'scheduledDateTime': scheduledDateTime.toIso8601String(),
      'status': status.displayName,
      'avatarUrl': avatarUrl,
      'notes': notes,
      'serviceType': serviceType,
    };
  }

  factory ProviderScheduleJob.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['scheduledDateTime'] ?? json['date'] ?? '');
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return ProviderScheduleJob(
      id: json['id']?.toString() ?? 'JOB-001',
      title: json['title']?.toString() ?? 'Service Job',
      clientOrCompany: json['clientOrCompany']?.toString() ?? json['customer']?.toString() ?? 'Commercial Client',
      location: json['location']?.toString() ?? 'London, UK',
      scheduledDateTime: parsedDate,
      status: ProviderJobStatus.fromString(json['status']?.toString()),
      avatarUrl: json['avatarUrl']?.toString(),
      notes: json['notes']?.toString(),
      serviceType: json['serviceType']?.toString(),
    );
  }

  /// Reference sample jobs matching the UI mockups for testing & design verification
  static List<ProviderScheduleJob> referenceSampleJobs([DateTime? baseDate]) {
    final base = baseDate ?? DateTime.now();
    final year = base.year;
    final month = base.month;
    final day = base.day;

    return [
      ProviderScheduleJob(
        id: 'PROP-JOB-001',
        title: 'Office Cleaning',
        clientOrCompany: 'London Business Centre',
        location: 'London',
        scheduledDateTime: DateTime(year, month, day, 9, 0),
        status: ProviderJobStatus.confirmed,
        serviceType: 'Commercial Cleaning',
      ),
      ProviderScheduleJob(
        id: 'PROP-JOB-002',
        title: 'HVAC Maintenance',
        clientOrCompany: 'Grand Hotel',
        location: 'Manchester',
        scheduledDateTime: DateTime(year, month, day, 11, 30),
        status: ProviderJobStatus.pending,
        serviceType: 'HVAC & Air Conditioning',
      ),
      ProviderScheduleJob(
        id: 'PROP-JOB-003',
        title: 'Electrical Inspection',
        clientOrCompany: 'Westfield Properties',
        location: 'London',
        scheduledDateTime: DateTime(year, month, day, 14, 0),
        status: ProviderJobStatus.confirmed,
        serviceType: 'Electrical Inspection',
      ),
      ProviderScheduleJob(
        id: 'PROP-JOB-004',
        title: 'Plumbing Repair',
        clientOrCompany: 'Hilton Central',
        location: 'Hilton Central',
        scheduledDateTime: DateTime(year, month, day).add(const Duration(days: 1, hours: 9, minutes: 30)),
        status: ProviderJobStatus.confirmed,
        serviceType: 'Plumbing Repair',
      ),
      // Additional indicator dates for calendar view matching screenshot (e.g. days 4, 9, 11, 17, 20)
      ProviderScheduleJob(
        id: 'PROP-JOB-005',
        title: 'Deep Sanitization',
        clientOrCompany: 'Metropolitan Hospital',
        location: 'London',
        scheduledDateTime: DateTime(year, month, 4, 10, 0),
        status: ProviderJobStatus.confirmed,
      ),
      ProviderScheduleJob(
        id: 'PROP-JOB-006',
        title: 'Boiler Assessment',
        clientOrCompany: 'TechHub London',
        location: 'London',
        scheduledDateTime: DateTime(year, month, 9, 13, 0),
        status: ProviderJobStatus.confirmed,
      ),
      ProviderScheduleJob(
        id: 'PROP-JOB-007',
        title: 'Fire Safety Audit',
        clientOrCompany: 'Canary Wharf Tower',
        location: 'London',
        scheduledDateTime: DateTime(year, month, 11, 15, 30),
        status: ProviderJobStatus.pending,
      ),
      ProviderScheduleJob(
        id: 'PROP-JOB-008',
        title: 'Emergency Lighting Test',
        clientOrCompany: 'City Bank Office',
        location: 'London',
        scheduledDateTime: DateTime(year, month, 17, 11, 0),
        status: ProviderJobStatus.confirmed,
      ),
      ProviderScheduleJob(
        id: 'PROP-JOB-009',
        title: 'Air Duct Cleaning',
        clientOrCompany: 'Royal Plaza Suites',
        location: 'London',
        scheduledDateTime: DateTime(year, month, 20, 14, 0),
        status: ProviderJobStatus.confirmed,
      ),
    ];
  }
}

