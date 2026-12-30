/// Service categories for jobs filtering
enum JobCategory {
  all('All'),
  plumbing('Plumbing'),
  cleaning('Cleaning'),
  electrician('Electrician'),
  painting('Painting'),
  acRepair('AC Repair'),
  carpentry('Carpentry');

  final String label;
  const JobCategory(this.label);
}

/// Model representing a site inspection photo capture
class JobSitePhoto {
  final String label;
  final String imageUrl;

  const JobSitePhoto({
    required this.label,
    required this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'imageUrl': imageUrl,
      };

  factory JobSitePhoto.fromJson(Map<String, dynamic> json) => JobSitePhoto(
        label: json['label'] as String? ?? 'Capture',
        imageUrl: json['imageUrl'] as String? ?? '',
      );
}

/// Model representing a prerequisite requirement
class JobPrerequisite {
  final String title;
  final String subtitle;
  final bool isMet;

  const JobPrerequisite({
    required this.title,
    required this.subtitle,
    this.isMet = true,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'subtitle': subtitle,
        'isMet': isMet,
      };

  factory JobPrerequisite.fromJson(Map<String, dynamic> json) =>
      JobPrerequisite(
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        isMet: json['isMet'] as bool? ?? true,
      );
}

/// Model representing an attached document
class JobDocument {
  final String title;
  final String sizeAndType;
  final String? url;

  const JobDocument({
    required this.title,
    required this.sizeAndType,
    this.url,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'sizeAndType': sizeAndType,
        'url': url,
      };

  factory JobDocument.fromJson(Map<String, dynamic> json) => JobDocument(
        title: json['title'] as String? ?? '',
        sizeAndType: json['sizeAndType'] as String? ?? '',
        url: json['url'] as String?,
      );
}

/// Main Model for Provider Job Flow (matching 4-step screens)
class ProviderJobItemModel {
  final String id;
  final String title;
  final String categoryTag; // e.g. "Plumber", "Electrician", "Cleaner", "Painter"
  final String serviceCategory; // e.g. "Plumbing", "Cleaning", "Electrician", "Painting"
  final String rateText; // e.g. "$45 /visit", "$40 /day"
  final double rating; // e.g. 4.5, 4.9
  final int reviewsCount; // e.g. 120, 210
  final double estimatedValue; // e.g. 1200.0, 540.0
  final String currencySymbol; // e.g. "£", "$"
  final String heroImageUrl; // e.g. office/site hero
  final String clientName; // e.g. "ABC Hotel Group & Suites"
  final String clientInitials; // e.g. "AH"
  final bool clientVerified;
  final double clientRating;
  final int clientContractsCount;
  final String durationText; // e.g. "5 Days"
  final String durationSubtitle; // e.g. "Night shift"
  final String locationCity; // e.g. "London"
  final String locationDistrict; // e.g. "E14 District"
  final String scheduleDateTimeText; // e.g. "12 Aug 2026 • 20:00 BST"
  final String scheduleSubtitle; // e.g. "5-Night Shift Window (Access Pass Ready)"
  final String scopeUpdatedText; // e.g. "Updated 1h ago"
  final String scopeDescription;
  final String floorAreaText; // e.g. "18,500 sq ft"
  final String recurrenceText; // e.g. "Bi-weekly"
  final List<JobSitePhoto> siteInspectionPhotos;
  final List<JobPrerequisite> prerequisites;
  final List<JobDocument> documents;

  const ProviderJobItemModel({
    required this.id,
    required this.title,
    required this.categoryTag,
    required this.serviceCategory,
    required this.rateText,
    this.rating = 4.8,
    this.reviewsCount = 120,
    required this.estimatedValue,
    this.currencySymbol = '£',
    this.heroImageUrl = '',
    required this.clientName,
    this.clientInitials = 'AH',
    this.clientVerified = true,
    this.clientRating = 4.9,
    this.clientContractsCount = 12,
    this.durationText = '5 Days',
    this.durationSubtitle = 'Night shift',
    this.locationCity = 'London',
    this.locationDistrict = 'E14 District',
    this.scheduleDateTimeText = '12 Aug 2026 • 20:00 BST',
    this.scheduleSubtitle = '5-Night Shift Window (Access Pass Ready)',
    this.scopeUpdatedText = 'Updated 1h ago',
    required this.scopeDescription,
    this.floorAreaText = '18,500 sq ft',
    this.recurrenceText = 'Bi-weekly',
    this.siteInspectionPhotos = const [],
    this.prerequisites = const [],
    this.documents = const [],
  });

  String get formattedEstValue {
    final valueInt = estimatedValue.toInt();
    if (estimatedValue == valueInt) {
      final str = valueInt.toString();
      // add comma formatting for 1000s
      if (str.length > 3) {
        final formatted =
            '${str.substring(0, str.length - 3)},${str.substring(str.length - 3)}';
        return '$currencySymbol$formatted';
      }
      return '$currencySymbol$str';
    }
    return '$currencySymbol${estimatedValue.toStringAsFixed(2)}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'categoryTag': categoryTag,
        'serviceCategory': serviceCategory,
        'rateText': rateText,
        'rating': rating,
        'reviewsCount': reviewsCount,
        'estimatedValue': estimatedValue,
        'currencySymbol': currencySymbol,
        'heroImageUrl': heroImageUrl,
        'clientName': clientName,
        'clientInitials': clientInitials,
        'clientVerified': clientVerified,
        'clientRating': clientRating,
        'clientContractsCount': clientContractsCount,
        'durationText': durationText,
        'durationSubtitle': durationSubtitle,
        'locationCity': locationCity,
        'locationDistrict': locationDistrict,
        'scheduleDateTimeText': scheduleDateTimeText,
        'scheduleSubtitle': scheduleSubtitle,
        'scopeUpdatedText': scopeUpdatedText,
        'scopeDescription': scopeDescription,
        'floorAreaText': floorAreaText,
        'recurrenceText': recurrenceText,
        'siteInspectionPhotos':
            siteInspectionPhotos.map((p) => p.toJson()).toList(),
        'prerequisites': prerequisites.map((p) => p.toJson()).toList(),
        'documents': documents.map((d) => d.toJson()).toList(),
      };

  factory ProviderJobItemModel.fromJson(Map<String, dynamic> json) {
    return ProviderJobItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Job Details',
      categoryTag: json['categoryTag'] as String? ?? 'General',
      serviceCategory: json['serviceCategory'] as String? ?? 'All',
      rateText: json['rateText'] as String? ?? '\$45 /visit',
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewsCount: (json['reviewsCount'] as num?)?.toInt() ?? 100,
      estimatedValue: (json['estimatedValue'] as num?)?.toDouble() ?? 1200.0,
      currencySymbol: json['currencySymbol'] as String? ?? '£',
      heroImageUrl: json['heroImageUrl'] as String? ?? '',
      clientName: json['clientName'] as String? ?? 'Client',
      clientInitials: json['clientInitials'] as String? ?? 'CL',
      clientVerified: json['clientVerified'] as bool? ?? true,
      clientRating: (json['clientRating'] as num?)?.toDouble() ?? 4.9,
      clientContractsCount: (json['clientContractsCount'] as num?)?.toInt() ?? 10,
      durationText: json['durationText'] as String? ?? '5 Days',
      durationSubtitle: json['durationSubtitle'] as String? ?? 'Night shift',
      locationCity: json['locationCity'] as String? ?? 'London',
      locationDistrict: json['locationDistrict'] as String? ?? 'E14 District',
      scheduleDateTimeText:
          json['scheduleDateTimeText'] as String? ?? '12 Aug 2026 • 20:00 BST',
      scheduleSubtitle: json['scheduleSubtitle'] as String? ??
          '5-Night Shift Window (Access Pass Ready)',
      scopeUpdatedText: json['scopeUpdatedText'] as String? ?? 'Updated 1h ago',
      scopeDescription: json['scopeDescription'] as String? ?? '',
      floorAreaText: json['floorAreaText'] as String? ?? '18,500 sq ft',
      recurrenceText: json['recurrenceText'] as String? ?? 'Bi-weekly',
      siteInspectionPhotos: (json['siteInspectionPhotos'] as List<dynamic>?)
              ?.map((e) => JobSitePhoto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      prerequisites: (json['prerequisites'] as List<dynamic>?)
              ?.map((e) => JobPrerequisite.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      documents: (json['documents'] as List<dynamic>?)
              ?.map((e) => JobDocument.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
