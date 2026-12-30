import '../models/provider_demo_models.dart';

/// Centralized Provider UI Demo Data Store.
/// Provides consistent, realistic demo data shared across all Provider screens
/// with coordinated project IDs, client names, invoices, and verification states.
class ProviderDemoData {
  // ── 1. PROVIDER PROFILE & COMPANY ──
  static const ProviderDemoProfile profile = ProviderDemoProfile(
    companyName: 'MasonBees Pro Services Ltd',
    contactPerson: 'Alex Thompson',
    email: 'contact@masonbeespro.com',
    phone: '+44 20 7123 4567',
    location: 'London',
    address: '123 Business Way, Greater London, W1B 2BC',
    rating: 4.9,
    reviewsCount: 128,
    activeProjectsCount: 3,
    pendingQuotesCount: 2,
    completedJobsCount: 46,
    verificationPercentage: 85,
    isVerified: true,
  );

  // ── 2. COORDINATED DEMO PROJECTS ──
  static final List<ProviderProjectModel> projects = [
    // Project 1: Primary in-progress project coordinated with work session & payment flows
    ProviderProjectModel(
      id: 'proj-preview-001',
      title: 'Office HVAC Maintenance',
      clientName: 'ABC Business Centre Ltd',
      siteLocation: '124 Victoria St, London, SW1E 5JL',
      status: ProviderProjectStatus.inProgress,
      startDate: DateTime(2026, 10, 24),
      serviceCategory: 'HVAC & Cleaning',
      progressPercentage: 65,
      agreedValue: 1500.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Tech Team Alpha',
      description:
          'Commercial HVAC system maintenance, compressor inspection, and duct filter sanitation across 5 floors.',
    ),

    // Project 2: On-hold project
    ProviderProjectModel(
      id: 'proj-preview-002',
      title: 'Commercial Kitchen Plumbing',
      clientName: 'The Ritz London',
      siteLocation: '150 Piccadilly, London, W1J 9BR',
      status: ProviderProjectStatus.onHold,
      startDate: DateTime(2026, 10, 25),
      serviceCategory: 'Plumbing Services',
      progressPercentage: 20,
      agreedValue: 2200.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Plumbing Squad',
      description:
          'Grease trap overhaul and high-pressure jetting of kitchen drainage system.',
    ),

    // Project 3: Primary upcoming project coordinated with schedule & start job
    ProviderProjectModel(
      id: 'proj-preview-003',
      title: 'Commercial Plumbing Repair',
      clientName: 'Grand Hotel',
      siteLocation: 'Manchester Centre, M1 4BT',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2026, 10, 26, 9, 30),
      serviceCategory: 'Plumbing',
      agreedValue: 1450.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Manchester Field Team',
      description:
          'Complete repair of secondary boiler circuit and thermostatic valve replacements in guest wings.',
    ),

    // Project 4: Secondary upcoming project
    ProviderProjectModel(
      id: 'proj-preview-004',
      title: 'Retail Lighting Install',
      clientName: 'Westfield Mall',
      siteLocation: 'Ariel Way, London, W12 7GF',
      status: ProviderProjectStatus.upcoming,
      scheduledDateTime: DateTime(2026, 10, 27, 10, 0),
      serviceCategory: 'Electrical',
      agreedValue: 3100.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.none,
      assignedTeamName: 'Lighting Team',
      description:
          'Track lighting installation and digital dimmer panel setup for anchor retail unit.',
    ),

    // Project 5: Completed & Paid project
    ProviderProjectModel(
      id: 'proj-preview-005',
      title: 'Office Electrical Inspection',
      clientName: 'Westfield Properties',
      siteLocation: '10 Upper Bank St, London, E14 5JJ',
      status: ProviderProjectStatus.completed,
      completionDate: DateTime(2026, 10, 20),
      serviceCategory: 'Electrical',
      agreedValue: 950.0,
      currency: 'GBP',
      paymentStatus: ProviderPaymentStatus.paid,
      assignedTeamName: 'Certified Electrical',
      description:
          'Annual fixed-wire periodic inspection and PAT testing across 2,400 sq ft office.',
    ),
  ];

  // ── 3. COORDINATED DEMO RFQS ──
  static final List<ProviderRfqModel> rfqs = [
    // RFQ 1: Primary High-Priority RFQ
    const ProviderRfqModel(
      id: 'rfq-preview-001',
      title: 'Office Cleaning Services',
      service: 'Office Cleaning',
      location: '124 Victoria St, London, SW1E 5JL',
      clientCompany: 'ABC Hotel Group',
      estimatedValue: 1200.0,
      currency: 'GBP',
      duration: '5 Days',
      priority: ProviderRfqPriority.high,
      timeRemaining: '2h left',
      status: ProviderRfqStatus.newRfq,
      description:
          'Deep cleaning of a 5-floor commercial office including lobby, meeting rooms, washrooms and common areas. High-standard finishing required for executive suites.',
      sitePhotos: [
        'assets/images/job_clean_1.jpg',
        'assets/images/job_clean_2.jpg',
      ],
      requirements: [
        'Commercial Cleaning Equipment',
        'COSHH Safety Certified Staff',
        'Public Liability Insurance Required',
      ],
      attachments: [
        ProviderRfqAttachment(
          name: 'FloorPlan_Level1-5.pdf',
          fileSize: '0.8 MB',
          fileType: 'pdf',
        ),
        ProviderRfqAttachment(
          name: 'Scope_Of_Work.pdf',
          fileSize: '1.2 MB',
          fileType: 'pdf',
        ),
      ],
    ),

    // RFQ 2: HVAC System Maintenance RFQ
    const ProviderRfqModel(
      id: 'rfq-preview-002',
      title: 'HVAC System Maintenance',
      service: 'HVAC Services',
      location: 'Building 4, Global Tech Park, East Business District',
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
        'Commercial HVAC Tools',
        'F-Gas Certified Technicians',
      ],
      attachments: [
        ProviderRfqAttachment(
          name: 'HVAC_Unit_Specs.pdf',
          fileSize: '1.5 MB',
          fileType: 'pdf',
        ),
      ],
    ),

    // RFQ 3: Electrical Safety Audit
    const ProviderRfqModel(
      id: 'rfq-preview-003',
      title: 'Electrical Safety Audit',
      service: 'Electrical',
      location: 'Midland Commerce Centre, Birmingham, B1 1BB',
      clientCompany: 'Midland Commerce Centre',
      estimatedValue: 800.0,
      currency: 'GBP',
      duration: '1 Day',
      priority: ProviderRfqPriority.newRfq,
      timeRemaining: '3d left',
      status: ProviderRfqStatus.newRfq,
      description:
          'NICEIC periodic inspection report (EICR) for 3-phase commercial distribution boards.',
      requirements: [
        '18th Edition Certified',
        'Calibrated Test Equipment',
      ],
    ),

    // RFQ 4: Pending Quotation
    const ProviderRfqModel(
      id: 'rfq-preview-004',
      title: 'Emergency Pipe Leak Repair',
      service: 'Plumbing',
      location: '220 Regent St, London, W1B 5TD',
      clientCompany: 'Regent Street Retail',
      estimatedValue: 450.0,
      currency: 'GBP',
      duration: '1 Day',
      priority: ProviderRfqPriority.newRfq,
      timeRemaining: 'Submitted',
      status: ProviderRfqStatus.pending,
      description:
          'Urgent isolation and repair of leaking 32mm copper pipe in commercial basement utility room.',
    ),
  ];

  // ── 4. INTERACTIVE WORK CHECKLIST ──
  static Map<String, List<ProviderDemoChecklistItem>> _projectChecklists =
      _buildInitialChecklists();

  static Map<String, List<ProviderDemoChecklistItem>> _buildInitialChecklists() {
    return {
      'proj-preview-001': [
        const ProviderDemoChecklistItem(
          id: 'chk-001',
          projectId: 'proj-preview-001',
          title: 'Site Safety Protocol & PPE Verification',
          description:
              'Review site risk assessment and inspect high-vis, safety boots, and goggles.',
          isCompleted: true,
          category: 'Safety',
        ),
        const ProviderDemoChecklistItem(
          id: 'chk-002',
          projectId: 'proj-preview-001',
          title: 'Initial Photographic Baseline Survey',
          description:
              'Take 4 geo-tagged baseline photos before commencing cleaning operations.',
          isCompleted: true,
          category: 'Inspection',
        ),
        const ProviderDemoChecklistItem(
          id: 'chk-003',
          projectId: 'proj-preview-001',
          title: 'HVAC Air Filter Replacement & Disinfection',
          description:
              'Replace HEPA grade intake filters and spray antimicrobial coil disinfectant.',
          isCompleted: true,
          category: 'Execution',
        ),
        const ProviderDemoChecklistItem(
          id: 'chk-004',
          projectId: 'proj-preview-001',
          title: 'Lobby & Glass Partition Deep Sanitation',
          description:
              'Machine scrubbing of porcelain tile flooring and streak-free partition cleaning.',
          isCompleted: false,
          category: 'Execution',
        ),
        const ProviderDemoChecklistItem(
          id: 'chk-005',
          projectId: 'proj-preview-001',
          title: 'Chemical Waste & Packaging Disposal',
          description:
              'Safely collect empty chemical containers and transport to certified disposal point.',
          isCompleted: false,
          category: 'Waste',
        ),
        const ProviderDemoChecklistItem(
          id: 'chk-006',
          projectId: 'proj-preview-001',
          title: 'Client Supervisor Sign-Off & Walkthrough',
          description:
              'Conduct final inspection walkthrough with building facilities manager.',
          isCompleted: false,
          category: 'Quality',
        ),
      ],
    };
  }

  // ── 5. LIVE WORK SESSION & ACTIVITIES ──
  static ProviderWorkSessionModel getWorkSession(String projectId) {
    return ProviderWorkSessionModel(
      projectId: projectId,
      sessionId: 'SES-DEMO-${projectId.replaceAll('-', '')}',
      startedAt: DateTime.now().subtract(const Duration(hours: 2, minutes: 45, seconds: 12)),
      sessionLocation: '124 Victoria St, London, SW1E 5JL',
    );
  }

  static List<ProviderProjectActivityModel> getActivities(String projectId) {
    return [
      ProviderProjectActivityModel(
        id: 'act-001',
        projectId: projectId,
        title: 'Work session started by team',
        description: 'Session initiated from 124 Victoria St, SW1E 5JL',
        timestamp: DateTime.now().subtract(const Duration(hours: 2, minutes: 45)),
        type: 'start',
      ),
      ProviderProjectActivityModel(
        id: 'act-002',
        projectId: projectId,
        title: 'John Smith uploaded 3 site photos',
        description: 'Baseline inspection photos logged',
        timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 24)),
        type: 'photo',
        attachments: [
          'assets/images/job_clean_1.jpg',
          'assets/images/job_clean_2.jpg',
          'assets/images/job_clean_3.jpg',
        ],
      ),
      ProviderProjectActivityModel(
        id: 'act-003',
        projectId: projectId,
        title: 'Filter disinfectant applied',
        description: 'All 8 floor cassette units treated with antibacterial mist',
        timestamp: DateTime.now().subtract(const Duration(minutes: 42)),
        type: 'note',
      ),
      ProviderProjectActivityModel(
        id: 'act-004',
        projectId: projectId,
        title: 'Material recorded: HEPA Replacement Filters (Pack of 8)',
        description: 'Quantity: 8.0 units',
        timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
        type: 'material',
      ),
    ];
  }

  // ── 6. COMPLETION REPORT ──
  static ProviderCompletionReportModel getCompletionReport(String projectId) {
    return ProviderCompletionReportModel(
      projectId: projectId,
      durationText: '5h 45m',
      teamCount: 3,
      tasksPercentage: 100,
      photoUrls: [
        'assets/images/job_clean_1.jpg',
        'assets/images/job_clean_2.jpg',
        'assets/images/job_clean_3.jpg',
        'assets/images/job_clean_4.jpg',
      ],
      providerNotes:
          'Full deep clean and HVAC maintenance completed as per requirements. All areas inspected and verified. Special attention was given to the high-traffic lobby area and glass partitions.',
      isGpsVerified: true,
      isEncryptedAudit: true,
      submittedAt: DateTime.now(),
      status: 'pending_verification',
    );
  }

  // ── 7. PAYMENT STATUS ──
  static ProviderPaymentStatusModel getPaymentStatus(String projectId) {
    return ProviderPaymentStatusModel(
      projectId: projectId,
      projectName: 'ABC Business Centre',
      invoiceNumber: 'INV-2026-001',
      requestDate: DateTime(2026, 11, 10),
      totalProjectAmount: 1500.0,
      advanceReceived: 900.0,
      remainingPayment: 600.0,
      amountRequested: 600.0,
      currency: 'GBP',
      status: 'Pending',
      timeline: [
        ProviderTimelineStageModel(
          title: 'Work Completed',
          subtitle: 'Verified by Site Supervisor',
          date: DateTime(2026, 10, 29),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Evaluation Approved',
          subtitle: 'Quality check passed',
          date: DateTime(2026, 11, 2),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Requested',
          subtitle: 'Invoice submitted for processing',
          date: DateTime(2026, 11, 10),
          stageStatus: 'completed',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Processing',
          subtitle: 'Awaiting Treasury department release',
          stageStatus: 'in_progress',
        ),
        ProviderTimelineStageModel(
          title: 'Payment Received',
          subtitle: 'Funds transferred to your account',
          stageStatus: 'pending',
        ),
      ],
    );
  }

  // ── 8. EARNINGS & BANK ACCOUNTS ──
  static const ProviderEarningsSummary earningsSummary = ProviderEarningsSummary(
    totalEarnings: 4250.0,
    periodLabel: 'Oct',
    changePercentage: 12.0,
    availableForPayout: 1120.0,
    pendingPayout: 850.0,
    totalEarned: 24500.0,
    thisMonthEarned: 4250.0,
    totalPaidOut: 22530.0,
    currencySymbol: '£',
  );

  static final List<ProviderBankAccount> bankAccounts = [
    ProviderBankAccount.primaryAccount,
    ProviderBankAccount.actionRequiredAccount,
  ];

  // ── 9. PRE-POPULATED DOCUMENT VERIFICATION DRAFT (STEPS 1-8) ──
  static final ProviderVerificationDraft prefilledVerificationDraft =
      ProviderVerificationDraft(
    // Step 1: Company Information
    companyName: 'MasonBees Pro Services Ltd',
    registrationNumber: '12345678',
    country: 'England',
    addressLine1: '123 Business Way',
    addressLine2: 'Suite 400',
    city: 'London',
    county: 'Greater London',
    postcode: 'W1B 2BC',
    contactFullName: 'Alex Thompson',
    contactJobTitle: 'Managing Director',
    contactPhone: '+44 20 7123 4567',
    contactEmail: 'contact@masonbeespro.com',
    selectedRegions: ['Greater London', 'Manchester', 'Midlands'],
    workType: 'Both',
    selectedServices: ['Plumbing', 'Electrical', 'HVAC'],

    // Step 2: Select Services
    selectedElectricalServices: [
      'Industrial Electrical Installation',
      'Emergency Electrical Repairs',
      'Fire Alarm Systems',
    ],
    selectedOtherServices: [
      'Commercial Air Conditioning',
      'Boiler Maintenance',
    ],
    serviceExperiences: {
      'Industrial Electrical Installation': '8',
      'Emergency Electrical Repairs': '6',
      'Fire Alarm Systems': '5',
      'Commercial Air Conditioning': '7',
      'Boiler Maintenance': '10',
    },

    // Step 3: Technical Competence & Registration
    technicalStandardsName: 'David Miller',
    technicalStandardsPosition: 'Head of Technical Operations',
    coreQualificationsAttachment: const {
      'name': 'NVQ_Level_3_Diploma.pdf',
      'sizeInBytes': 85000,
    },
    bs7671Process: 'Continuous 18th edition qualification and regular audits.',
    testingQualificationsStatus: 'No',
    competentPersonScheme: 'NICEIC',
    schemeRegistrationNumber: 'NIC-98765432',

    // Step 4: Insurance
    hasPublicLiability: 'Yes',
    publicLiabilityInsurer: 'Allianz UK Insurance plc',
    publicLiabilityPolicyNumber: 'AZ-PL-9823412',
    publicLiabilityExpiry: '2027-12-31',
    publicLiabilityLimit: '£5,000,000',
    publicLiabilityAttachment: const {
      'name': 'Public_Liability_Cert_2026.pdf',
    },
    employersLiabilityStatus: 'Yes',
    employersLiabilityInsurer: 'Aviva Insurance Ltd',
    employersLiabilityExpiry: '2027-12-31',
    employersLiabilityLimit: '£10,000,000',
    professionalIndemnityStatus: 'N/A',
    subcontractorCoverageStatus: 'Yes',

    // Step 5: Health & Safety
    advisoryType: 'Internal',
    adviserFullName: 'Sarah Jenkins',
    adviserPosition: 'HSE Compliance Director',
    hasHealthSafetyPolicy: 'Yes',
    healthSafetyPolicyAttachment: const {
      'name': 'HSE_Policy_2026.pdf',
    },
    ramsAttachment: const {
      'name': 'Risk_Assessment_RAMS.pdf',
    },

    // Step 6: Accidents & Safety Record
    hasAccidentsReported: 'No',
    hasRiddorReports: 'No',
    hasEnforcementActions: 'No',
    hasOngoingInvestigations: 'No',
    incidents: [],

    // Step 7: Inspection, Testing & Certification
    inspectionEquipmentDetails:
        'Megger Multifunction Testers (MFT1741), Fluke Thermal Imager (TiS20+)',
    calibrationProcess:
        'All electrical and pressure testing equipment is calibrated annually by UKAS-accredited calibration laboratories.',
    calibrationLogAttachment: const {
      'name': 'Calibration_Certificates.pdf',
    },
    approvalResponsiblePersonName: 'David Miller',
    approvalJobTitle: 'Technical Director',
    dangerousConditionsProcedure:
        'Immediate danger isolation and emergency notification notice.',
    standardTimescale: 'Within 5 business days',
    recordsRetentionExplanation:
        'Secure cloud archive retained for minimum 7 years.',

    // Step 8: Subcontractors & Service Delivery
    usesSubcontractors: 'Yes',
    subcontractedServicesDescription:
        'Specialist high-reach window cleaning and certified asbestos testing.',
    isSubcontractorCompetenceNA: true,
    supervisionResponsiblePerson: 'Alex Thompson - Managing Director',
    normalWorkingHours: 'Mon-Fri 08:00 - 18:00',
    quotationsVariationsProcess:
        'Signed client variation orders required before extra work.',
    hasWorkmanshipGuarantee: 'Yes',
    guaranteeTermsDuration: '12 months guarantee on all works.',
    firstReference: const ProviderWorkReference(
      contactName: 'Robert Vance',
      contactDetails: 'facilities@abchotels.co.uk | +44 20 7946 0912',
      typeOfWork: 'HVAC & Plumbing Maintenance',
      workType: 'Commercial',
      briefDescription:
          'Complete facilities maintenance across 5 hotel properties in Greater London.',
    ),
    secondReference: const ProviderWorkReference(
      contactName: 'Emma Richardson',
      contactDetails: 'e.richardson@westfield.com | +44 20 7946 0831',
      typeOfWork: 'Retail Electrical Upgrades',
      workType: 'Commercial',
      briefDescription:
          'LED retrofitting and 3-phase board replacements for 14 retail units.',
    ),

    // Contractor Declaration
    declarationAccuracyAccepted: true,
    declarationCompetenceAccepted: true,
    declarationSafetyDocumentationAccepted: true,
    declarationHealthSafetyResponsibilityAccepted: true,
    confirmationFullName: 'Alex Thompson',
    confirmationPosition: 'Managing Director',
    typedSignature: 'Alex Thompson',
    signatureType: 'typed',
    confirmationDate: '2026-11-17',
    applicationSubmissionStatus: 'Draft In Progress',
    applicationReferenceId: 'FX-VER-2026-085',
    isCompleted: true,
    lastSaved: DateTime(2026, 11, 17),
  );

  // ── 10. CHECKLIST MUTATION HELPER ──
  static List<ProviderDemoChecklistItem> getChecklistForProject(String projectId) {
    if (_projectChecklists.containsKey(projectId)) {
      return List.from(_projectChecklists[projectId]!);
    }
    // Return standard template for any other project ID
    return [
      ProviderDemoChecklistItem(
        id: 'chk-t1',
        projectId: projectId,
        title: 'Site Safety Protocol & PPE Verification',
        description: 'Review site risk assessment and inspect required PPE.',
        isCompleted: true,
        category: 'Safety',
      ),
      ProviderDemoChecklistItem(
        id: 'chk-t2',
        projectId: projectId,
        title: 'Baseline Photographic Survey',
        description: 'Record initial condition photos before work starts.',
        isCompleted: true,
        category: 'Inspection',
      ),
      ProviderDemoChecklistItem(
        id: 'chk-t3',
        projectId: projectId,
        title: 'Primary Scope of Work Execution',
        description: 'Execute planned service according to project specifications.',
        isCompleted: false,
        category: 'Execution',
      ),
      ProviderDemoChecklistItem(
        id: 'chk-t4',
        projectId: projectId,
        title: 'Quality Check & Site Cleanup',
        description: 'Ensure area is clean, safe, and ready for client sign-off.',
        isCompleted: false,
        category: 'Quality',
      ),
    ];
  }

  static void toggleChecklistItem(String projectId, String itemId) {
    final list = _projectChecklists.putIfAbsent(
      projectId,
      () => getChecklistForProject(projectId),
    );
    final idx = list.indexWhere((item) => item.id == itemId);
    if (idx != -1) {
      final current = list[idx];
      list[idx] = current.copyWith(
        isCompleted: !current.isCompleted,
        completedAt: !current.isCompleted ? DateTime.now() : null,
      );
    }
  }

  static void resetChecklists() {
    _projectChecklists = _buildInitialChecklists();
  }
}
