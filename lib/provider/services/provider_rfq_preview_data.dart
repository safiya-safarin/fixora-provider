import 'provider_demo_mode.dart';
import '../models/provider_rfq_models.dart';

/// Temporary development preview data source for Provider RFQs.
///
/// This provides local preview records matching the UI design specifications
/// when the backend API integration is unavailable or returns an empty list.
///
/// To disable preview mode when backend integration is ready:
/// Set [ProviderDemoMode.isEnabled] to false.
class ProviderRfqPreviewData {
  /// Global development toggle tied to [ProviderDemoMode.isEnabled].
  static bool get isPreviewEnabled => ProviderDemoMode.isEnabled;
  static set isPreviewEnabled(bool val) => ProviderDemoMode.isEnabled = val;

  /// Development preview RFQs matching the UI reference screenshots
  static final List<ProviderRfqModel> previewRfqs = [
    // ── 1. High Priority Office Cleaning ──
    const ProviderRfqModel(
      id: 'rfq-preview-001',
      title: 'Office Cleaning',
      service: 'Office Cleaning',
      location: 'London',
      clientCompany: 'ABC Hotel Group',
      estimatedValue: 540.0,
      currency: 'GBP',
      duration: '5 Days',
      priority: ProviderRfqPriority.high,
      timeRemaining: '2h left',
      status: ProviderRfqStatus.newRfq,
      description:
          'Deep cleaning of a 5-floor commercial office including lobby, meeting rooms, washrooms and common areas. High-standard finishing required for executive suites.',
      sitePhotos: [
        'assets/images/office_cleaning_1.png',
        'assets/images/office_cleaning_2.png',
      ],
      requirements: [
        'Commercial Equipment',
        'Safety Certified Staff',
        'Insurance Required',
      ],
      attachments: [
        ProviderRfqAttachment(
          name: 'FloorPlan.pdf',
          fileSize: '0.8 MB',
          fileType: 'pdf',
        ),
        ProviderRfqAttachment(
          name: 'Scope.pdf',
          fileSize: '1.2 MB',
          fileType: 'pdf',
        ),
        ProviderRfqAttachment(
          name: 'Contract.pdf',
          fileSize: '2.5 MB',
          fileType: 'pdf',
        ),
      ],
    ),

    // ── 2. New HVAC System Maintenance ──
    const ProviderRfqModel(
      id: 'rfq-preview-002',
      title: 'HVAC System Maintenance',
      service: 'HVAC Services',
      location: 'Manchester',
      clientCompany: 'Global Property Management',
      estimatedValue: 3500.0,
      currency: 'GBP',
      duration: '3 Days',
      priority: ProviderRfqPriority.newRfq,
      timeRemaining: '1d left',
      status: ProviderRfqStatus.newRfq,
      description:
          'Scheduled bi-annual maintenance, filter cleaning and compressor efficiency inspection across 12 rooftop industrial HVAC units.',
      requirements: [
        'Commercial Equipment',
        'Safety Certified Staff',
      ],
      attachments: [
        ProviderRfqAttachment(
          name: 'HVAC_Specs.pdf',
          fileSize: '1.5 MB',
          fileType: 'pdf',
        ),
      ],
    ),

    // ── 3. New Electrical Safety Audit ──
    const ProviderRfqModel(
      id: 'rfq-preview-003',
      title: 'Electrical Safety Audit',
      service: 'Electrical',
      location: 'Birmingham',
      clientCompany: 'Midland Commerce Centre',
      estimatedValue: 800.0,
      currency: 'GBP',
      duration: '1 Day',
      priority: ProviderRfqPriority.newRfq,
      timeRemaining: '3d left',
      status: ProviderRfqStatus.newRfq,
      description:
          'Full EICR periodic testing and compliance inspection with certification for commercial distribution facility.',
      requirements: [
        'Safety Certified Staff',
        'Insurance Required',
      ],
      attachments: [
        ProviderRfqAttachment(
          name: 'Audit_Checklist.pdf',
          fileSize: '0.9 MB',
          fileType: 'pdf',
        ),
      ],
    ),

    // ── 4. Regular Window Cleaning ──
    const ProviderRfqModel(
      id: 'rfq-preview-004',
      title: 'Window Cleaning (Quarterly)',
      service: 'Cleaning',
      location: 'Liverpool',
      clientCompany: 'Mersey Tower Suites',
      estimatedValue: 650.0,
      currency: 'GBP',
      duration: '2 Days',
      priority: ProviderRfqPriority.regular,
      timeRemaining: '5d left',
      status: ProviderRfqStatus.newRfq,
      description:
          'Quarterly exterior reach-and-wash window cleaning for 4-storey commercial office building.',
      requirements: [
        'Commercial Equipment',
        'Insurance Required',
      ],
    ),

    // ── 5. Pending Commercial Kitchen Plumbing ──
    const ProviderRfqModel(
      id: 'rfq-preview-005',
      title: 'Commercial Kitchen Plumbing',
      service: 'Plumbing',
      location: 'London',
      clientCompany: 'The Ritz London',
      estimatedValue: 1850.0,
      currency: 'GBP',
      duration: '2 Days',
      priority: ProviderRfqPriority.normal,
      timeRemaining: 'Under Review',
      status: ProviderRfqStatus.pending,
      description:
          'Emergency grease trap replacement and pipe descaling for main commercial kitchen.',
      requirements: [
        'Commercial Equipment',
        'Safety Certified Staff',
      ],
    ),

    // ── 6. Pending / Accepted Retail Store Lighting ──
    const ProviderRfqModel(
      id: 'rfq-preview-006',
      title: 'Retail Store Lighting Installation',
      service: 'Electrical',
      location: 'London',
      clientCompany: 'Westfield Properties',
      estimatedValue: 2400.0,
      currency: 'GBP',
      duration: '4 Days',
      priority: ProviderRfqPriority.normal,
      timeRemaining: 'Awaiting Confirmation',
      status: ProviderRfqStatus.accepted,
      description:
          'Installation of 45 LED emergency exit signs and central battery backup system.',
      requirements: [
        'Safety Certified Staff',
        'Insurance Required',
      ],
    ),
  ];

  /// Get preview RFQs filtered by tab ('new' vs 'pending')
  static List<ProviderRfqModel> getPreviewRfqs({String tab = 'new'}) {
    if (tab == 'new') {
      return previewRfqs
          .where((r) =>
              r.status == ProviderRfqStatus.newRfq &&
              r.status != ProviderRfqStatus.declined)
          .toList();
    } else {
      return previewRfqs
          .where((r) =>
              r.status == ProviderRfqStatus.pending ||
              r.status == ProviderRfqStatus.accepted)
          .toList();
    }
  }

  /// Locate a preview RFQ by its ID
  static ProviderRfqModel? findPreviewRfq(String id) {
    try {
      return previewRfqs.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Check whether an ID belongs to local preview data
  static bool isPreviewId(String id) {
    return id.startsWith('rfq-preview-') ||
        previewRfqs.any((r) => r.id == id);
  }
}

