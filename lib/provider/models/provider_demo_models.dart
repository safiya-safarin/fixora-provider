export 'provider_earnings_models.dart';
export 'provider_job_confirmed_model.dart';
export 'provider_payout_record.dart';
export 'provider_verification_draft.dart';
export 'provider_execution_models.dart';
export 'provider_project_model.dart';
export 'provider_rfq_models.dart';
export 'provider_schedule_job.dart';
export '../../shared/models/notification_model.dart';

/// Interactive checklist item model for Provider Work Checklist demo preview
class ProviderDemoChecklistItem {
  final String id;
  final String projectId;
  final String title;
  final String description;
  final bool isCompleted;
  final String category; // e.g. 'Safety', 'Inspection', 'Execution', 'Quality'
  final DateTime? completedAt;

  const ProviderDemoChecklistItem({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.category = 'Execution',
    this.completedAt,
  });

  ProviderDemoChecklistItem copyWith({
    String? id,
    String? projectId,
    String? title,
    String? description,
    bool? isCompleted,
    String? category,
    DateTime? completedAt,
  }) {
    return ProviderDemoChecklistItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      category: category ?? this.category,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

/// Provider Company Demo Profile model
class ProviderDemoProfile {
  final String companyName;
  final String contactPerson;
  final String email;
  final String phone;
  final String location;
  final String address;
  final double rating;
  final int reviewsCount;
  final int activeProjectsCount;
  final int pendingQuotesCount;
  final int completedJobsCount;
  final int verificationPercentage;
  final bool isVerified;

  const ProviderDemoProfile({
    this.companyName = 'MasonBees Pro Services Ltd',
    this.contactPerson = 'Alex Thompson',
    this.email = 'contact@masonbeespro.com',
    this.phone = '+44 20 7123 4567',
    this.location = 'London',
    this.address = '123 Business Way, Greater London, W1B 2BC',
    this.rating = 4.9,
    this.reviewsCount = 128,
    this.activeProjectsCount = 3,
    this.pendingQuotesCount = 2,
    this.completedJobsCount = 46,
    this.verificationPercentage = 85,
    this.isVerified = true,
  });
}
