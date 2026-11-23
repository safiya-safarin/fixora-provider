import 'provider_demo_mode.dart';
import '../models/provider_project_model.dart';

/// Temporary development preview data source for Provider My Projects module.
///
/// This provides local preview project records matching the UI design specifications
/// when the backend API integration is unavailable or returns an empty list.
///
/// To disable preview mode when backend integration is ready:
/// Set [ProviderDemoMode.isEnabled] to false.
class ProviderProjectPreviewData {
  /// Global development toggle tied to [ProviderDemoMode.isEnabled].
  static bool get isPreviewEnabled => ProviderDemoMode.isEnabled;
  static set isPreviewEnabled(bool val) => ProviderDemoMode.isEnabled = val;

  /// Development preview projects matching the UI reference screenshots across all tabs
  static final List<ProviderProjectModel> previewProjects = [
    // ── 1. In Progress: Office HVAC Maintenance ──
    ProviderProjectModel(
      id: 'proj-preview-001',
      title: 'Office HVAC Maintenance',
      clientName: 'London Business Centre',
      siteLocation: 'London',
      status: ProviderProjectStatus.inProgress,
      startDate: DateTime(2023, 10, 24),
      serviceCategory: 'HVAC Services',
      progressPercentage: 65,
      agreedValue: 1800.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Tech Team Alpha',
      description:
          'Commercial HVAC system maintenance, compressor inspection, and duct filter sanitation across 5 floors.',
    ),

    // ── 2. On Hold: Commercial Kitchen Plumbing ──
    ProviderProjectModel(
      id: 'proj-preview-002',
      title: 'Commercial Kitchen Plumbing',
      clientName: 'The Ritz London',
      siteLocation: 'London',
      status: ProviderProjectStatus.onHold,
      startDate: DateTime(2023, 10, 25),
      serviceCategory: 'Plumbing Services',
      progressPercentage: 20,
      agreedValue: 2200.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Plumbing Squad',
      description:
          'Grease trap overhaul and high-pressure jetting of kitchen drainage system.',
    ),

    // ── 3. Upcoming: Commercial Plumbing Repair ──
    ProviderProjectModel(
      id: 'proj-preview-003',
      title: 'Commercial Plumbing Repair',
      clientName: 'Grand Hotel',
      siteLocation: 'Manchester',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2023, 10, 26, 9, 30),
      serviceCategory: 'Plumbing',
      agreedValue: 1450.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Manchester Field Team',
      description:
          'Complete repair of secondary boiler circuit and thermostatic valve replacements in guest wings.',
    ),

    // ── 4. Upcoming: Retail Lighting Install ──
    ProviderProjectModel(
      id: 'proj-preview-004',
      title: 'Retail Lighting Install',
      clientName: 'Westfield Mall',
      siteLocation: 'London',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2023, 10, 27, 10, 0),
      serviceCategory: 'Electrical',
      agreedValue: 3100.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Lighting Team',
      description:
          'Track lighting installation and digital dimmer panel setup for anchor retail unit.',
    ),

    // ── 5. Completed & Paid: Office Electrical Inspection ──
    ProviderProjectModel(
      id: 'proj-preview-005',
      title: 'Office Electrical Inspection',
      clientName: 'Westfield Properties',
      siteLocation: 'London',
      status: ProviderProjectStatus.completed,
      completionDate: DateTime(2023, 10, 20),
      serviceCategory: 'Electrical',
      agreedValue: 950.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.paid,
      assignedTeamName: 'Certified Electrical',
      description:
          'Comprehensive periodic electrical testing, distribution board load test, and full certification.',
    ),

    // ── 6. Completed & Unpaid: Emergency Pipe Repair ──
    ProviderProjectModel(
      id: 'proj-preview-006',
      title: 'Emergency Pipe Repair',
      clientName: 'Hilton London',
      siteLocation: 'London',
      status: ProviderProjectStatus.completed,
      completionDate: DateTime(2023, 10, 18),
      serviceCategory: 'Plumbing',
      agreedValue: 1250.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.unpaid,
      assignedTeamName: 'Emergency Plumbers',
      description:
          'Burst riser pipe isolation and copper section replacement on 3rd floor service duct.',
    ),

    // ── 7. Upcoming: Office Cleaning (Coordinated with Provider Home, Schedule & Start Job) ──
    ProviderProjectModel(
      id: 'PROP-JOB-001',
      title: 'Office Cleaning',
      clientName: 'ABC Hotel Group',
      siteLocation: 'London, United Kingdom',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2026, 8, 12, 14, 0),
      serviceCategory: 'Commercial Cleaning',
      agreedValue: 540.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Cleaning Crew Alpha',
      description:
          'Complete commercial office cleaning and sanitization across executive and meeting rooms.',
    ),

    // ── 8. Upcoming: HVAC Maintenance (Coordinated with Provider Home & Schedule) ──
    ProviderProjectModel(
      id: 'PROP-JOB-002',
      title: 'HVAC Maintenance',
      clientName: 'Global Property Management',
      siteLocation: 'Manchester Centre, M1 4BT',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2026, 8, 12, 16, 30),
      serviceCategory: 'HVAC Services',
      agreedValue: 850.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Manchester HVAC Techs',
      description:
          'Routine HVAC air-handling unit filter replacements and thermostat calibration.',
    ),
  ];

  /// Get preview projects filtered by tab
  static List<ProviderProjectModel> getPreviewProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) {
    switch (tab) {
      case ProviderProjectTab.all:
        return List.from(previewProjects);
      case ProviderProjectTab.active:
        return previewProjects
            .where((p) =>
                p.status == ProviderProjectStatus.inProgress ||
                p.status == ProviderProjectStatus.onHold)
            .toList();
      case ProviderProjectTab.upcoming:
        return previewProjects
            .where((p) => p.status == ProviderProjectStatus.upcoming)
            .toList();
      case ProviderProjectTab.completed:
        return previewProjects
            .where((p) => p.status == ProviderProjectStatus.completed)
            .toList();
    }
  }

  /// Locate a preview project by ID
  static ProviderProjectModel? findPreviewProject(String id) {
    try {
      return previewProjects.firstWhere((p) => p.id == id);
    } catch (_) {
      if (id.isNotEmpty) {
        return ProviderProjectModel(
          id: id,
          title: 'Office Cleaning',
          clientName: 'ABC Hotel Group',
          siteLocation: 'London, United Kingdom',
          status: ProviderProjectStatus.upcoming,
          scheduledDateTime: DateTime(2026, 8, 12, 14, 0),
          serviceCategory: 'Commercial Cleaning',
          agreedValue: 540.0,
          currency: 'GBP',
        );
      }
      return null;
    }
  }

  /// Check whether an ID belongs to local preview data
  static bool isPreviewId(String id) {
    return id.startsWith('proj-preview-') ||
        id.startsWith('PROP-') ||
        id.startsWith('PRJ-') ||
        previewProjects.any((p) => p.id == id);
  }

  /// Calculate summary counts across preview items
  static Map<String, int> getPreviewSummaryCounts() {
    final inProgress = previewProjects
        .where((p) =>
            p.status == ProviderProjectStatus.inProgress ||
            p.status == ProviderProjectStatus.onHold)
        .length;
    final upcoming = previewProjects
        .where((p) => p.status == ProviderProjectStatus.upcoming)
        .length;
    final finished = previewProjects
        .where((p) => p.status == ProviderProjectStatus.completed)
        .length;

    return {
      'inProgress': inProgress,
      'upcoming': upcoming,
      'finished': finished,
      'total': previewProjects.length,
    };
  }
}

