// Models for Provider RFQ-to-Project Assignment Workflow

/// Priority levels for Provider RFQ
enum ProviderRfqPriority {
  high,
  newRfq,
  regular,
  normal;

  String get label {
    switch (this) {
      case ProviderRfqPriority.high:
        return 'HIGH PRIORITY';
      case ProviderRfqPriority.newRfq:
        return 'NEW!';
      case ProviderRfqPriority.regular:
        return 'REGULAR';
      case ProviderRfqPriority.normal:
        return 'NORMAL';
    }
  }

  static ProviderRfqPriority fromString(String? val) {
    if (val == null) return ProviderRfqPriority.normal;
    final lower = val.trim().toLowerCase();
    if (lower.contains('high')) return ProviderRfqPriority.high;
    if (lower.contains('new')) return ProviderRfqPriority.newRfq;
    if (lower.contains('reg')) return ProviderRfqPriority.regular;
    return ProviderRfqPriority.normal;
  }
}

/// Status of Provider RFQ
enum ProviderRfqStatus {
  newRfq,
  pending,
  accepted,
  assigned,
  declined;

  String get displayName {
    switch (this) {
      case ProviderRfqStatus.newRfq:
        return 'New';
      case ProviderRfqStatus.pending:
        return 'Pending';
      case ProviderRfqStatus.accepted:
        return 'Accepted';
      case ProviderRfqStatus.assigned:
        return 'Assigned';
      case ProviderRfqStatus.declined:
        return 'Declined';
    }
  }

  static ProviderRfqStatus fromString(String? val) {
    if (val == null) return ProviderRfqStatus.newRfq;
    final lower = val.trim().toLowerCase();
    if (lower == 'pending' || lower == 'waiting' || lower == 'under_review') {
      return ProviderRfqStatus.pending;
    }
    if (lower == 'accepted' || lower == 'awarded') {
      return ProviderRfqStatus.accepted;
    }
    if (lower == 'assigned' || lower == 'confirmed' || lower == 'in_progress') {
      return ProviderRfqStatus.assigned;
    }
    if (lower == 'declined' || lower == 'rejected') {
      return ProviderRfqStatus.declined;
    }
    return ProviderRfqStatus.newRfq;
  }
}

/// Attachment model for Provider RFQ documents
class ProviderRfqAttachment {
  final String name;
  final String fileSize;
  final String fileType;
  final String? url;

  const ProviderRfqAttachment({
    required this.name,
    this.fileSize = '1.0 MB',
    this.fileType = 'pdf',
    this.url,
  });

  factory ProviderRfqAttachment.fromJson(Map<String, dynamic> json) {
    return ProviderRfqAttachment(
      name: json['fileName']?.toString() ??
          json['name']?.toString() ??
          'Document.pdf',
      fileSize: json['fileSize']?.toString() ??
          json['size']?.toString() ??
          '1.0 MB',
      fileType: json['fileType']?.toString() ??
          json['type']?.toString() ??
          'pdf',
      url: json['url']?.toString() ?? json['path']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'fileName': name,
        'fileSize': fileSize,
        'fileType': fileType,
        if (url != null) 'url': url,
      };
}

/// Core model representing an RFQ available to or managed by a Provider
class ProviderRfqModel {
  final String id;
  final String title;
  final String service;
  final String location;
  final String clientCompany;
  final double estimatedValue;
  final String currency;
  final String duration;
  final ProviderRfqPriority priority;
  final String timeRemaining;
  final ProviderRfqStatus status;
  final String description;
  final List<String> sitePhotos;
  final List<String> requirements;
  final List<ProviderRfqAttachment> attachments;
  final DateTime? sentAt;

  const ProviderRfqModel({
    required this.id,
    required this.title,
    this.service = 'General',
    this.location = 'London, UK',
    this.clientCompany = 'MasonBees Client',
    this.estimatedValue = 0.0,
    this.currency = 'GBP',
    this.duration = '1 Day',
    this.priority = ProviderRfqPriority.normal,
    this.timeRemaining = '3d left',
    this.status = ProviderRfqStatus.newRfq,
    this.description = '',
    this.sitePhotos = const [],
    this.requirements = const [],
    this.attachments = const [],
    this.sentAt,
  });

  ProviderRfqModel copyWith({
    String? id,
    String? title,
    String? service,
    String? location,
    String? clientCompany,
    double? estimatedValue,
    String? currency,
    String? duration,
    ProviderRfqPriority? priority,
    String? timeRemaining,
    ProviderRfqStatus? status,
    String? description,
    List<String>? sitePhotos,
    List<String>? requirements,
    List<ProviderRfqAttachment>? attachments,
    DateTime? sentAt,
  }) {
    return ProviderRfqModel(
      id: id ?? this.id,
      title: title ?? this.title,
      service: service ?? this.service,
      location: location ?? this.location,
      clientCompany: clientCompany ?? this.clientCompany,
      estimatedValue: estimatedValue ?? this.estimatedValue,
      currency: currency ?? this.currency,
      duration: duration ?? this.duration,
      priority: priority ?? this.priority,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      status: status ?? this.status,
      description: description ?? this.description,
      sitePhotos: sitePhotos ?? this.sitePhotos,
      requirements: requirements ?? this.requirements,
      attachments: attachments ?? this.attachments,
      sentAt: sentAt ?? this.sentAt,
    );
  }

  String get formattedValue {
    final symbol = currency == 'GBP' ? '£' : '$currency ';
    // Format with thousands separator if needed
    if (estimatedValue >= 1000) {
      final whole = estimatedValue.toInt();
      final thousands = whole ~/ 1000;
      final remainder = whole % 1000;
      final remainderStr = remainder.toString().padLeft(3, '0');
      return '$symbol$thousands,$remainderStr';
    }
    return '$symbol${estimatedValue.toStringAsFixed(estimatedValue.truncateToDouble() == estimatedValue ? 0 : 2)}';
  }

  factory ProviderRfqModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ??
        json['_id'] ??
        json['rfqId'] ??
        json['projectRequestId'] ??
        '';

    final rawVal = json['estimatedValue'] ??
        json['amount'] ??
        json['value'] ??
        json['totalAmount'];

    double parsedValue = 0.0;
    if (rawVal is num) {
      parsedValue = rawVal.toDouble();
    } else if (rawVal is String) {
      parsedValue = double.tryParse(rawVal.replaceAll(RegExp(r'[^\d.]'), '')) ?? 0.0;
    }

    final List<String> photos = [];
    if (json['sitePhotos'] is List) {
      for (final p in json['sitePhotos']) {
        if (p is String) photos.add(p);
      }
    } else if (json['photos'] is List) {
      for (final p in json['photos']) {
        if (p is String) photos.add(p);
      }
    }

    final List<String> reqs = [];
    if (json['requirements'] is List) {
      for (final r in json['requirements']) {
        if (r != null) reqs.add(r.toString());
      }
    }

    final List<ProviderRfqAttachment> docs = [];
    if (json['attachments'] is List) {
      for (final a in json['attachments']) {
        if (a is Map<String, dynamic>) {
          docs.add(ProviderRfqAttachment.fromJson(a));
        }
      }
    }

    return ProviderRfqModel(
      id: rawId.toString(),
      title: json['projectTitle']?.toString() ??
          json['title']?.toString() ??
          'Project Request',
      service: json['service']?.toString() ??
          json['categoryName']?.toString() ??
          'Maintenance',
      location: json['location']?.toString() ?? 'London',
      clientCompany: json['clientCompany']?.toString() ??
          json['companyName']?.toString() ??
          'Commercial Client',
      estimatedValue: parsedValue,
      currency: json['currency']?.toString() ?? 'GBP',
      duration: json['estimatedDuration']?.toString() ??
          json['duration']?.toString() ??
          '5 Days',
      priority: ProviderRfqPriority.fromString(json['priority']?.toString()),
      timeRemaining: json['timeRemaining']?.toString() ?? '2d left',
      status: ProviderRfqStatus.fromString(json['status']?.toString()),
      description: json['description']?.toString() ?? '',
      sitePhotos: photos,
      requirements: reqs,
      attachments: docs,
      sentAt: json['sentAt'] != null
          ? DateTime.tryParse(json['sentAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'service': service,
        'location': location,
        'clientCompany': clientCompany,
        'estimatedValue': estimatedValue,
        'currency': currency,
        'duration': duration,
        'priority': priority.label,
        'timeRemaining': timeRemaining,
        'status': status.displayName,
        'description': description,
        'sitePhotos': sitePhotos,
        'requirements': requirements,
        'attachments': attachments.map((a) => a.toJson()).toList(),
        if (sentAt != null) 'sentAt': sentAt!.toIso8601String(),
      };
}

/// Submission model for Confirming Availability
class ProviderAvailabilitySubmission {
  final String rfqId;
  final DateTime startDate;
  final String estimatedCompletion;
  final String additionalNotes;
  final bool isAvailableConfirmed;

  const ProviderAvailabilitySubmission({
    required this.rfqId,
    required this.startDate,
    required this.estimatedCompletion,
    this.additionalNotes = '',
    required this.isAvailableConfirmed,
  });

  Map<String, dynamic> toJson() => {
        'rfqId': rfqId,
        'startDate': startDate.toIso8601String(),
        'estimatedCompletion': estimatedCompletion,
        'additionalNotes': additionalNotes,
        'isAvailableConfirmed': isAvailableConfirmed,
      };
}

/// Success model returned upon project assignment
class ProviderAssignedProjectModel {
  final String projectId;
  final String projectName;
  final String clientName;
  final String status;
  final String startDate;
  final String completionDate;
  final String assignedTeam;

  const ProviderAssignedProjectModel({
    required this.projectId,
    required this.projectName,
    required this.clientName,
    this.status = 'Confirmed',
    required this.startDate,
    required this.completionDate,
    required this.assignedTeam,
  });

  factory ProviderAssignedProjectModel.fromJson(Map<String, dynamic> json) {
    return ProviderAssignedProjectModel(
      projectId: json['projectId']?.toString() ??
          json['id']?.toString() ??
          'PROJ-${DateTime.now().millisecondsSinceEpoch}',
      projectName: json['projectName']?.toString() ??
          json['title']?.toString() ??
          'Project',
      clientName: json['clientName']?.toString() ??
          json['clientCompany']?.toString() ??
          'Client',
      status: json['status']?.toString() ?? 'Confirmed',
      startDate: json['startDate']?.toString() ?? '',
      completionDate: json['completionDate']?.toString() ?? '',
      assignedTeam: json['assignedTeam']?.toString() ?? 'Assigned Team',
    );
  }

  Map<String, dynamic> toJson() => {
        'projectId': projectId,
        'projectName': projectName,
        'clientName': clientName,
        'status': status,
        'startDate': startDate,
        'completionDate': completionDate,
        'assignedTeam': assignedTeam,
      };
}
