/// Represents an individual safety incident entry under Step 6 (Q36).
class SafetyIncidentRecord {
  final String id;
  final String date;
  final String details;
  final String correctiveActions;

  const SafetyIncidentRecord({
    required this.id,
    this.date = '',
    this.details = '',
    this.correctiveActions = '',
  });

  SafetyIncidentRecord copyWith({
    String? id,
    String? date,
    String? details,
    String? correctiveActions,
  }) {
    return SafetyIncidentRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      details: details ?? this.details,
      correctiveActions: correctiveActions ?? this.correctiveActions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'details': details,
        'correctiveActions': correctiveActions,
      };

  factory SafetyIncidentRecord.fromJson(Map<String, dynamic> json) =>
      SafetyIncidentRecord(
        id: json['id']?.toString() ?? '',
        date: json['date']?.toString() ?? '',
        details: json['details']?.toString() ?? '',
        correctiveActions: json['correctiveActions']?.toString() ?? '',
      );
}

/// Represents an individual client work reference under Step 8 (Q54).
class ProviderWorkReference {
  final String contactName;
  final String contactDetails;
  final String typeOfWork;
  final String workType; // 'Domestic', 'Commercial'
  final String briefDescription;

  const ProviderWorkReference({
    this.contactName = '',
    this.contactDetails = '',
    this.typeOfWork = '',
    this.workType = 'Domestic',
    this.briefDescription = '',
  });

  ProviderWorkReference copyWith({
    String? contactName,
    String? contactDetails,
    String? typeOfWork,
    String? workType,
    String? briefDescription,
  }) {
    return ProviderWorkReference(
      contactName: contactName ?? this.contactName,
      contactDetails: contactDetails ?? this.contactDetails,
      typeOfWork: typeOfWork ?? this.typeOfWork,
      workType: workType ?? this.workType,
      briefDescription: briefDescription ?? this.briefDescription,
    );
  }

  Map<String, dynamic> toJson() => {
        'contactName': contactName,
        'contactDetails': contactDetails,
        'typeOfWork': typeOfWork,
        'workType': workType,
        'briefDescription': briefDescription,
      };

  factory ProviderWorkReference.fromJson(Map<String, dynamic> json) =>
      ProviderWorkReference(
        contactName: json['contactName']?.toString() ?? '',
        contactDetails: json['contactDetails']?.toString() ?? '',
        typeOfWork: json['typeOfWork']?.toString() ?? '',
        workType: json['workType']?.toString() ?? 'Domestic',
        briefDescription: json['briefDescription']?.toString() ?? '',
      );
}

/// Model representing the Provider Document Verification draft state across the 8-step workflow.
class ProviderVerificationDraft {
  // Step 1: Company Details
  final String companyName;
  final String addressLine1;
  final String addressLine2;
  final String city;
  final String county;
  final String postcode;
  final String country;
  final String registrationNumber;
  final bool isRegistrationNotApplicable;

  // Step 1: Main Contact
  final String contactFullName;
  final String contactJobTitle;
  final String contactPhone;
  final String contactEmail;

  // Step 1: Geographical Coverage
  final List<String> selectedRegions;
  final bool hasOtherArea;
  final String otherArea;

  // Shared: Work Type ('Domestic', 'Commercial', 'Both')
  final String workType;

  // Step 1: Services Provided
  final List<String> selectedServices;
  final bool hasOtherService;
  final String otherService;

  // Step 2: Select Services
  final List<String> selectedElectricalServices;
  final List<String> selectedOtherServices;
  final Map<String, dynamic> serviceExperiences; // {serviceName: years}
  final Map<String, String> serviceDescriptions; // {serviceName: description}

  // Step 3: Technical Competence (Section A)
  final String technicalStandardsName;
  final String technicalStandardsPosition;
  final String technicalStandardsExperienceYears;
  final Map<String, dynamic>? coreQualificationsAttachment; // {name, path, sizeInBytes}
  final String bs7671Process;
  final String testingQualificationsStatus; // 'Yes', 'No', 'N/A'
  final Map<String, dynamic>? testingQualificationAttachment;
  final String scopeOfTesting; // 'Both (Initial & Periodic)', 'Initial Verification', 'Periodic Inspection', 'N/A'
  final String practicalElectricalExperience;
  final String employApprenticesStatus; // 'Yes', 'No'
  final String apprenticeSupervision;
  final String ecsCardsStatus; // 'Yes', 'No', 'N/A'

  // Step 3: Registration (Section B)
  final String competentPersonScheme; // 'NICEIC', 'NAPIT', 'Other', 'None', 'N/A'
  final String otherSchemeName;
  final String schemeCategory;
  final String schemeRegistrationNumber;
  final Map<String, dynamic>? schemeCertificateAttachment;
  final List<String> registeredWorkCategories; // ['Commercial', 'Domestic', 'Industrial']
  final String supervisorFullName;
  final String supervisorPosition;
  final String buildingRegsNotificationProcess;
  final String signatoryName;
  final String signatoryPosition;
  final String signatoryQualityControlProcess;

  // Step 4: Insurance (Section A – Public Liability)
  final String hasPublicLiability; // 'Yes', 'No'
  final String publicLiabilityInsurer;
  final String publicLiabilityPolicyNumber;
  final String publicLiabilityLimit;
  final String publicLiabilityExpiry;
  final String publicLiabilityActivitiesCovered;
  final Map<String, dynamic>? publicLiabilityAttachment;

  // Step 4: Insurance (Section B – Employers' Liability)
  final String employersLiabilityStatus; // 'Yes', 'No', 'Exempt'
  final String employersLiabilityInsurer;
  final String employersLiabilityLimit;
  final String employersLiabilityExpiry;
  final Map<String, dynamic>? employersLiabilityAttachment;

  // Step 4: Insurance (Section C – Professional Indemnity)
  final String professionalIndemnityStatus; // 'Yes', 'No', 'N/A'
  final String professionalIndemnityInsurer;
  final String professionalIndemnityPolicyNumber;
  final String professionalIndemnityLimit;
  final String professionalIndemnityExpiry;
  final Map<String, dynamic>? professionalIndemnityAttachment;
  final String professionalIndemnityExplanation;

  // Step 4: Insurance (Section D – Coverage Details)
  final String subcontractorCoverageStatus; // 'Yes', 'No', 'Partially'
  final String coverageRestrictions;
  final Map<String, dynamic>? coverageSupportingAttachment;

  // Step 5: Health & Safety (Section A: Responsible Person / Adviser Q26 & Q27)
  final String advisoryType; // 'Internal', 'External', 'None'
  final String adviserFullName;
  final String adviserPosition;
  final String adviserContactNumber;
  final String adviserQualifications;
  final String adviserYearsOfExperience;

  // Step 5: Health & Safety (Section B: Health & Safety Policy Q28)
  final String hasHealthSafetyPolicy; // 'Yes', 'No', 'N/A'
  final Map<String, dynamic>? healthSafetyPolicyAttachment;

  // Step 5: Health & Safety (Section C: Risk Assessment Templates Q29)
  final List<String> selectedRiskAssessmentCategories;
  final Map<String, dynamic> riskAssessmentAttachments; // {categorySlug: metadata}

  // Step 5: Health & Safety (Section D: Method Statements & Safe Isolation Q30)
  final Map<String, dynamic>? ramsAttachment;
  final Map<String, dynamic>? safeIsolationAttachment;

  // Step 5: Health & Safety (Safety Management Q31–Q34)
  final String riskAssessmentReviewProcess; // Q31
  final String liveElectricalWorkControls; // Q32
  final String trainingSupervisionProcess; // Q33
  final String firstAidEmergencyArrangements; // Q34

  // Step 5: Health & Safety (Section I: Health & Safety Support Q35)
  final String healthSafetySupportStatus; // 'Yes', 'Discuss', 'No'
  final List<String> selectedSupportAreas;
  final String otherSupportSpecification;

  // Step 6: Accidents & Safety Record (Q36–Q40)
  final String hasAccidentsReported; // 'Yes', 'No'
  final List<SafetyIncidentRecord> incidents;
  final String hasRiddorReports; // 'Yes', 'No'
  final String riddorDetails;
  final String hasEnforcementActions; // 'Yes', 'No'
  final String enforcementDetails;
  final String hasOngoingInvestigations; // 'Yes', 'No'
  final String investigationDetails;
  final String nearMissesLessonsLearned; // Q40

  // Step 7: Inspection, Testing & Certification (Q41–Q47)
  final String inspectionEquipmentDetails;
  final bool isEquipmentNotApplicable;
  final String calibrationProcess;
  final Map<String, dynamic>? calibrationLogAttachment;
  final bool isCalibrationNotApplicable;
  final Map<String, dynamic>? electricalInstallationCertAttachment;
  final bool isElectricalInstallationCertNA;
  final Map<String, dynamic>? minorElectricalWorksAttachment;
  final bool isMinorElectricalWorksNA;
  final Map<String, dynamic>? eicrReportsAttachment;
  final bool isEicrReportsNA;
  final Map<String, dynamic>? patTestingRecordsAttachment;
  final bool isPatTestingRecordsNA;
  final Map<String, dynamic>? emergencyLightingCertsAttachment;
  final bool isEmergencyLightingCertsNA;
  final Map<String, dynamic>? buildingRegsComplianceAttachment;
  final bool isBuildingRegsComplianceNA;
  final String approvalResponsiblePersonName;
  final String approvalJobTitle;
  final String approvalProcessExplanation;
  final bool isApprovalNotApplicable;
  final String dangerousConditionsProcedure;
  final bool isDangerousConditionsNotApplicable;
  final String standardTimescale;
  final String timescaleAdditionalDetails;
  final bool isTimescaleNotApplicable;
  final String recordsRetentionExplanation;
  final bool isRecordsRetentionNotApplicable;

  // Step 8: Subcontractors & Service Delivery (Q48–Q54)
  final String usesSubcontractors; // 'Yes', 'No'
  final String subcontractedServicesDescription;
  final String subcontractorCompetenceProcess;
  final bool isSubcontractorCompetenceNA;
  final String supervisionResponsiblePerson;
  final String supervisionQualityExplanation;
  final String normalWorkingHours;
  final String emergencyResponseArrangements;
  final String emergencyResponseTimes;
  final String workingHoursAdditionalExplanation;
  final String quotationsVariationsProcess;
  final String hasWorkmanshipGuarantee; // 'Yes', 'No'
  final String guaranteeTermsDuration;
  final String complaintsProcedure;
  final ProviderWorkReference firstReference;
  final ProviderWorkReference secondReference;

  // Final Declaration & Submission Stage
  final bool declarationAccuracyAccepted;
  final bool declarationCompetenceAccepted;
  final bool declarationSafetyDocumentationAccepted;
  final bool declarationHealthSafetyResponsibilityAccepted;
  final String confirmationFullName;
  final String confirmationPosition;
  final String signatureType; // 'drawn', 'typed'
  final String typedSignature;
  final String signatureFileReference;
  final String confirmationDate;
  final String applicationSubmissionStatus; // 'Draft', 'Ready for Submission', 'Submitted', 'Failed'
  final String applicationReferenceId;
  final DateTime? submittedAt;

  // Workflow meta
  final int currentStep;
  final bool isCompleted;
  final DateTime lastSaved;

  const ProviderVerificationDraft({
    this.companyName = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.city = '',
    this.county = '',
    this.postcode = '',
    this.country = 'England',
    this.registrationNumber = '',
    this.isRegistrationNotApplicable = false,
    this.contactFullName = '',
    this.contactJobTitle = '',
    this.contactPhone = '',
    this.contactEmail = '',
    this.selectedRegions = const [],
    this.hasOtherArea = false,
    this.otherArea = '',
    this.workType = 'Both',
    this.selectedServices = const [],
    this.hasOtherService = false,
    this.otherService = '',
    this.selectedElectricalServices = const [],
    this.selectedOtherServices = const [],
    this.serviceExperiences = const {},
    this.serviceDescriptions = const {},
    this.technicalStandardsName = '',
    this.technicalStandardsPosition = '',
    this.technicalStandardsExperienceYears = '',
    this.coreQualificationsAttachment,
    this.bs7671Process = '',
    this.testingQualificationsStatus = 'Yes',
    this.testingQualificationAttachment,
    this.scopeOfTesting = 'Both (Initial & Periodic)',
    this.practicalElectricalExperience = '',
    this.employApprenticesStatus = 'Yes',
    this.apprenticeSupervision = '',
    this.ecsCardsStatus = 'Yes',
    this.competentPersonScheme = 'NICEIC',
    this.otherSchemeName = '',
    this.schemeCategory = '',
    this.schemeRegistrationNumber = '',
    this.schemeCertificateAttachment,
    this.registeredWorkCategories = const ['Commercial'],
    this.supervisorFullName = '',
    this.supervisorPosition = '',
    this.buildingRegsNotificationProcess = '',
    this.signatoryName = '',
    this.signatoryPosition = '',
    this.signatoryQualityControlProcess = '',
    this.hasPublicLiability = 'Yes',
    this.publicLiabilityInsurer = '',
    this.publicLiabilityPolicyNumber = '',
    this.publicLiabilityLimit = '',
    this.publicLiabilityExpiry = '',
    this.publicLiabilityActivitiesCovered = '',
    this.publicLiabilityAttachment,
    this.employersLiabilityStatus = 'Yes',
    this.employersLiabilityInsurer = '',
    this.employersLiabilityLimit = '',
    this.employersLiabilityExpiry = '',
    this.employersLiabilityAttachment,
    this.professionalIndemnityStatus = 'N/A',
    this.professionalIndemnityInsurer = '',
    this.professionalIndemnityPolicyNumber = '',
    this.professionalIndemnityLimit = '',
    this.professionalIndemnityExpiry = '',
    this.professionalIndemnityAttachment,
    this.professionalIndemnityExplanation =
        'Services provided do not involve design-based consultancy or high-value reporting that requires PI cover according to our current client contracts.',
    this.subcontractorCoverageStatus = 'Yes',
    this.coverageRestrictions = '',
    this.coverageSupportingAttachment,
    this.advisoryType = 'Internal',
    this.adviserFullName = '',
    this.adviserPosition = '',
    this.adviserContactNumber = '',
    this.adviserQualifications = '',
    this.adviserYearsOfExperience = '',
    this.hasHealthSafetyPolicy = 'Yes',
    this.healthSafetyPolicyAttachment,
    this.selectedRiskAssessmentCategories = const [],
    this.riskAssessmentAttachments = const {},
    this.ramsAttachment,
    this.safeIsolationAttachment,
    this.riskAssessmentReviewProcess = '',
    this.liveElectricalWorkControls = '',
    this.trainingSupervisionProcess = '',
    this.firstAidEmergencyArrangements = '',
    this.healthSafetySupportStatus = 'Discuss',
    this.selectedSupportAreas = const [],
    this.otherSupportSpecification = '',
    this.hasAccidentsReported = 'Yes',
    this.incidents = const [],
    this.hasRiddorReports = 'No',
    this.riddorDetails = '',
    this.hasEnforcementActions = 'No',
    this.enforcementDetails = '',
    this.hasOngoingInvestigations = 'No',
    this.investigationDetails = '',
    this.nearMissesLessonsLearned = '',
    this.inspectionEquipmentDetails = '',
    this.isEquipmentNotApplicable = false,
    this.calibrationProcess = '',
    this.calibrationLogAttachment,
    this.isCalibrationNotApplicable = false,
    this.electricalInstallationCertAttachment,
    this.isElectricalInstallationCertNA = false,
    this.minorElectricalWorksAttachment,
    this.isMinorElectricalWorksNA = false,
    this.eicrReportsAttachment,
    this.isEicrReportsNA = false,
    this.patTestingRecordsAttachment,
    this.isPatTestingRecordsNA = false,
    this.emergencyLightingCertsAttachment,
    this.isEmergencyLightingCertsNA = false,
    this.buildingRegsComplianceAttachment,
    this.isBuildingRegsComplianceNA = false,
    this.approvalResponsiblePersonName = '',
    this.approvalJobTitle = '',
    this.approvalProcessExplanation = '',
    this.isApprovalNotApplicable = false,
    this.dangerousConditionsProcedure = '',
    this.isDangerousConditionsNotApplicable = false,
    this.standardTimescale = 'Within 14 working days',
    this.timescaleAdditionalDetails = '',
    this.isTimescaleNotApplicable = false,
    this.recordsRetentionExplanation = '',
    this.isRecordsRetentionNotApplicable = false,
    this.usesSubcontractors = 'Yes',
    this.subcontractedServicesDescription = '',
    this.subcontractorCompetenceProcess = '',
    this.isSubcontractorCompetenceNA = false,
    this.supervisionResponsiblePerson = '',
    this.supervisionQualityExplanation = '',
    this.normalWorkingHours = '',
    this.emergencyResponseArrangements = '',
    this.emergencyResponseTimes = '',
    this.workingHoursAdditionalExplanation = '',
    this.quotationsVariationsProcess = '',
    this.hasWorkmanshipGuarantee = 'Yes',
    this.guaranteeTermsDuration = '',
    this.complaintsProcedure = '',
    this.firstReference = const ProviderWorkReference(workType: 'Domestic'),
    this.secondReference = const ProviderWorkReference(workType: 'Commercial'),
    this.declarationAccuracyAccepted = false,
    this.declarationCompetenceAccepted = false,
    this.declarationSafetyDocumentationAccepted = false,
    this.declarationHealthSafetyResponsibilityAccepted = false,
    this.confirmationFullName = '',
    this.confirmationPosition = '',
    this.signatureType = 'drawn',
    this.typedSignature = '',
    this.signatureFileReference = '',
    this.confirmationDate = '',
    this.applicationSubmissionStatus = 'Draft',
    this.applicationReferenceId = '',
    this.submittedAt,
    this.currentStep = 1,
    this.isCompleted = false,
    required this.lastSaved,
  });

  ProviderVerificationDraft copyWith({
    String? companyName,
    String? addressLine1,
    String? addressLine2,
    String? city,
    String? county,
    String? postcode,
    String? country,
    String? registrationNumber,
    bool? isRegistrationNotApplicable,
    String? contactFullName,
    String? contactJobTitle,
    String? contactPhone,
    String? contactEmail,
    List<String>? selectedRegions,
    bool? hasOtherArea,
    String? otherArea,
    String? workType,
    List<String>? selectedServices,
    bool? hasOtherService,
    String? otherService,
    List<String>? selectedElectricalServices,
    List<String>? selectedOtherServices,
    Map<String, dynamic>? serviceExperiences,
    Map<String, String>? serviceDescriptions,
    String? technicalStandardsName,
    String? technicalStandardsPosition,
    String? technicalStandardsExperienceYears,
    Map<String, dynamic>? coreQualificationsAttachment,
    String? bs7671Process,
    String? testingQualificationsStatus,
    Map<String, dynamic>? testingQualificationAttachment,
    String? scopeOfTesting,
    String? practicalElectricalExperience,
    String? employApprenticesStatus,
    String? apprenticeSupervision,
    String? ecsCardsStatus,
    String? competentPersonScheme,
    String? otherSchemeName,
    String? schemeCategory,
    String? schemeRegistrationNumber,
    Map<String, dynamic>? schemeCertificateAttachment,
    List<String>? registeredWorkCategories,
    String? supervisorFullName,
    String? supervisorPosition,
    String? buildingRegsNotificationProcess,
    String? signatoryName,
    String? signatoryPosition,
    String? signatoryQualityControlProcess,
    String? hasPublicLiability,
    String? publicLiabilityInsurer,
    String? publicLiabilityPolicyNumber,
    String? publicLiabilityLimit,
    String? publicLiabilityExpiry,
    String? publicLiabilityActivitiesCovered,
    Map<String, dynamic>? publicLiabilityAttachment,
    String? employersLiabilityStatus,
    String? employersLiabilityInsurer,
    String? employersLiabilityLimit,
    String? employersLiabilityExpiry,
    Map<String, dynamic>? employersLiabilityAttachment,
    String? professionalIndemnityStatus,
    String? professionalIndemnityInsurer,
    String? professionalIndemnityPolicyNumber,
    String? professionalIndemnityLimit,
    String? professionalIndemnityExpiry,
    Map<String, dynamic>? professionalIndemnityAttachment,
    String? professionalIndemnityExplanation,
    String? subcontractorCoverageStatus,
    String? coverageRestrictions,
    Map<String, dynamic>? coverageSupportingAttachment,
    String? advisoryType,
    String? adviserFullName,
    String? adviserPosition,
    String? adviserContactNumber,
    String? adviserQualifications,
    String? adviserYearsOfExperience,
    String? hasHealthSafetyPolicy,
    Map<String, dynamic>? healthSafetyPolicyAttachment,
    List<String>? selectedRiskAssessmentCategories,
    Map<String, dynamic>? riskAssessmentAttachments,
    Map<String, dynamic>? ramsAttachment,
    Map<String, dynamic>? safeIsolationAttachment,
    String? riskAssessmentReviewProcess,
    String? liveElectricalWorkControls,
    String? trainingSupervisionProcess,
    String? firstAidEmergencyArrangements,
    String? healthSafetySupportStatus,
    List<String>? selectedSupportAreas,
    String? otherSupportSpecification,
    String? hasAccidentsReported,
    List<SafetyIncidentRecord>? incidents,
    String? hasRiddorReports,
    String? riddorDetails,
    String? hasEnforcementActions,
    String? enforcementDetails,
    String? hasOngoingInvestigations,
    String? investigationDetails,
    String? nearMissesLessonsLearned,
    String? inspectionEquipmentDetails,
    bool? isEquipmentNotApplicable,
    String? calibrationProcess,
    Map<String, dynamic>? calibrationLogAttachment,
    bool? isCalibrationNotApplicable,
    Map<String, dynamic>? electricalInstallationCertAttachment,
    bool? isElectricalInstallationCertNA,
    Map<String, dynamic>? minorElectricalWorksAttachment,
    bool? isMinorElectricalWorksNA,
    Map<String, dynamic>? eicrReportsAttachment,
    bool? isEicrReportsNA,
    Map<String, dynamic>? patTestingRecordsAttachment,
    bool? isPatTestingRecordsNA,
    Map<String, dynamic>? emergencyLightingCertsAttachment,
    bool? isEmergencyLightingCertsNA,
    Map<String, dynamic>? buildingRegsComplianceAttachment,
    bool? isBuildingRegsComplianceNA,
    String? approvalResponsiblePersonName,
    String? approvalJobTitle,
    String? approvalProcessExplanation,
    bool? isApprovalNotApplicable,
    String? dangerousConditionsProcedure,
    bool? isDangerousConditionsNotApplicable,
    String? standardTimescale,
    String? timescaleAdditionalDetails,
    bool? isTimescaleNotApplicable,
    String? recordsRetentionExplanation,
    bool? isRecordsRetentionNotApplicable,
    String? usesSubcontractors,
    String? subcontractedServicesDescription,
    String? subcontractorCompetenceProcess,
    bool? isSubcontractorCompetenceNA,
    String? supervisionResponsiblePerson,
    String? supervisionQualityExplanation,
    String? normalWorkingHours,
    String? emergencyResponseArrangements,
    String? emergencyResponseTimes,
    String? workingHoursAdditionalExplanation,
    String? quotationsVariationsProcess,
    String? hasWorkmanshipGuarantee,
    String? guaranteeTermsDuration,
    String? complaintsProcedure,
    ProviderWorkReference? firstReference,
    ProviderWorkReference? secondReference,
    bool? declarationAccuracyAccepted,
    bool? declarationCompetenceAccepted,
    bool? declarationSafetyDocumentationAccepted,
    bool? declarationHealthSafetyResponsibilityAccepted,
    String? confirmationFullName,
    String? confirmationPosition,
    String? signatureType,
    String? typedSignature,
    String? signatureFileReference,
    String? confirmationDate,
    String? applicationSubmissionStatus,
    String? applicationReferenceId,
    DateTime? submittedAt,
    int? currentStep,
    bool? isCompleted,
    DateTime? lastSaved,
  }) {
    return ProviderVerificationDraft(
      companyName: companyName ?? this.companyName,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      county: county ?? this.county,
      postcode: postcode ?? this.postcode,
      country: country ?? this.country,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      isRegistrationNotApplicable:
          isRegistrationNotApplicable ?? this.isRegistrationNotApplicable,
      contactFullName: contactFullName ?? this.contactFullName,
      contactJobTitle: contactJobTitle ?? this.contactJobTitle,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      selectedRegions: selectedRegions ?? this.selectedRegions,
      hasOtherArea: hasOtherArea ?? this.hasOtherArea,
      otherArea: otherArea ?? this.otherArea,
      workType: workType ?? this.workType,
      selectedServices: selectedServices ?? this.selectedServices,
      hasOtherService: hasOtherService ?? this.hasOtherService,
      otherService: otherService ?? this.otherService,
      selectedElectricalServices:
          selectedElectricalServices ?? this.selectedElectricalServices,
      selectedOtherServices:
          selectedOtherServices ?? this.selectedOtherServices,
      serviceExperiences: serviceExperiences ?? this.serviceExperiences,
      serviceDescriptions: serviceDescriptions ?? this.serviceDescriptions,
      technicalStandardsName:
          technicalStandardsName ?? this.technicalStandardsName,
      technicalStandardsPosition:
          technicalStandardsPosition ?? this.technicalStandardsPosition,
      technicalStandardsExperienceYears: technicalStandardsExperienceYears ??
          this.technicalStandardsExperienceYears,
      coreQualificationsAttachment:
          coreQualificationsAttachment ?? this.coreQualificationsAttachment,
      bs7671Process: bs7671Process ?? this.bs7671Process,
      testingQualificationsStatus:
          testingQualificationsStatus ?? this.testingQualificationsStatus,
      testingQualificationAttachment: testingQualificationAttachment ??
          this.testingQualificationAttachment,
      scopeOfTesting: scopeOfTesting ?? this.scopeOfTesting,
      practicalElectricalExperience:
          practicalElectricalExperience ?? this.practicalElectricalExperience,
      employApprenticesStatus:
          employApprenticesStatus ?? this.employApprenticesStatus,
      apprenticeSupervision:
          apprenticeSupervision ?? this.apprenticeSupervision,
      ecsCardsStatus: ecsCardsStatus ?? this.ecsCardsStatus,
      competentPersonScheme:
          competentPersonScheme ?? this.competentPersonScheme,
      otherSchemeName: otherSchemeName ?? this.otherSchemeName,
      schemeCategory: schemeCategory ?? this.schemeCategory,
      schemeRegistrationNumber:
          schemeRegistrationNumber ?? this.schemeRegistrationNumber,
      schemeCertificateAttachment:
          schemeCertificateAttachment ?? this.schemeCertificateAttachment,
      registeredWorkCategories:
          registeredWorkCategories ?? this.registeredWorkCategories,
      supervisorFullName: supervisorFullName ?? this.supervisorFullName,
      supervisorPosition: supervisorPosition ?? this.supervisorPosition,
      buildingRegsNotificationProcess: buildingRegsNotificationProcess ??
          this.buildingRegsNotificationProcess,
      signatoryName: signatoryName ?? this.signatoryName,
      signatoryPosition: signatoryPosition ?? this.signatoryPosition,
      signatoryQualityControlProcess: signatoryQualityControlProcess ??
          this.signatoryQualityControlProcess,
      hasPublicLiability: hasPublicLiability ?? this.hasPublicLiability,
      publicLiabilityInsurer:
          publicLiabilityInsurer ?? this.publicLiabilityInsurer,
      publicLiabilityPolicyNumber:
          publicLiabilityPolicyNumber ?? this.publicLiabilityPolicyNumber,
      publicLiabilityLimit: publicLiabilityLimit ?? this.publicLiabilityLimit,
      publicLiabilityExpiry:
          publicLiabilityExpiry ?? this.publicLiabilityExpiry,
      publicLiabilityActivitiesCovered: publicLiabilityActivitiesCovered ??
          this.publicLiabilityActivitiesCovered,
      publicLiabilityAttachment:
          publicLiabilityAttachment ?? this.publicLiabilityAttachment,
      employersLiabilityStatus:
          employersLiabilityStatus ?? this.employersLiabilityStatus,
      employersLiabilityInsurer:
          employersLiabilityInsurer ?? this.employersLiabilityInsurer,
      employersLiabilityLimit:
          employersLiabilityLimit ?? this.employersLiabilityLimit,
      employersLiabilityExpiry:
          employersLiabilityExpiry ?? this.employersLiabilityExpiry,
      employersLiabilityAttachment:
          employersLiabilityAttachment ?? this.employersLiabilityAttachment,
      professionalIndemnityStatus:
          professionalIndemnityStatus ?? this.professionalIndemnityStatus,
      professionalIndemnityInsurer:
          professionalIndemnityInsurer ?? this.professionalIndemnityInsurer,
      professionalIndemnityPolicyNumber: professionalIndemnityPolicyNumber ??
          this.professionalIndemnityPolicyNumber,
      professionalIndemnityLimit:
          professionalIndemnityLimit ?? this.professionalIndemnityLimit,
      professionalIndemnityExpiry:
          professionalIndemnityExpiry ?? this.professionalIndemnityExpiry,
      professionalIndemnityAttachment: professionalIndemnityAttachment ??
          this.professionalIndemnityAttachment,
      professionalIndemnityExplanation: professionalIndemnityExplanation ??
          this.professionalIndemnityExplanation,
      subcontractorCoverageStatus:
          subcontractorCoverageStatus ?? this.subcontractorCoverageStatus,
      coverageRestrictions:
          coverageRestrictions ?? this.coverageRestrictions,
      coverageSupportingAttachment:
          coverageSupportingAttachment ?? this.coverageSupportingAttachment,
      advisoryType: advisoryType ?? this.advisoryType,
      adviserFullName: adviserFullName ?? this.adviserFullName,
      adviserPosition: adviserPosition ?? this.adviserPosition,
      adviserContactNumber: adviserContactNumber ?? this.adviserContactNumber,
      adviserQualifications:
          adviserQualifications ?? this.adviserQualifications,
      adviserYearsOfExperience:
          adviserYearsOfExperience ?? this.adviserYearsOfExperience,
      hasHealthSafetyPolicy:
          hasHealthSafetyPolicy ?? this.hasHealthSafetyPolicy,
      healthSafetyPolicyAttachment:
          healthSafetyPolicyAttachment ?? this.healthSafetyPolicyAttachment,
      selectedRiskAssessmentCategories: selectedRiskAssessmentCategories ??
          this.selectedRiskAssessmentCategories,
      riskAssessmentAttachments:
          riskAssessmentAttachments ?? this.riskAssessmentAttachments,
      ramsAttachment: ramsAttachment ?? this.ramsAttachment,
      safeIsolationAttachment:
          safeIsolationAttachment ?? this.safeIsolationAttachment,
      riskAssessmentReviewProcess:
          riskAssessmentReviewProcess ?? this.riskAssessmentReviewProcess,
      liveElectricalWorkControls:
          liveElectricalWorkControls ?? this.liveElectricalWorkControls,
      trainingSupervisionProcess:
          trainingSupervisionProcess ?? this.trainingSupervisionProcess,
      firstAidEmergencyArrangements:
          firstAidEmergencyArrangements ?? this.firstAidEmergencyArrangements,
      healthSafetySupportStatus:
          healthSafetySupportStatus ?? this.healthSafetySupportStatus,
      selectedSupportAreas: selectedSupportAreas ?? this.selectedSupportAreas,
      otherSupportSpecification:
          otherSupportSpecification ?? this.otherSupportSpecification,
      hasAccidentsReported:
          hasAccidentsReported ?? this.hasAccidentsReported,
      incidents: incidents ?? this.incidents,
      hasRiddorReports: hasRiddorReports ?? this.hasRiddorReports,
      riddorDetails: riddorDetails ?? this.riddorDetails,
      hasEnforcementActions:
          hasEnforcementActions ?? this.hasEnforcementActions,
      enforcementDetails: enforcementDetails ?? this.enforcementDetails,
      hasOngoingInvestigations:
          hasOngoingInvestigations ?? this.hasOngoingInvestigations,
      investigationDetails:
          investigationDetails ?? this.investigationDetails,
      nearMissesLessonsLearned:
          nearMissesLessonsLearned ?? this.nearMissesLessonsLearned,
      inspectionEquipmentDetails:
          inspectionEquipmentDetails ?? this.inspectionEquipmentDetails,
      isEquipmentNotApplicable:
          isEquipmentNotApplicable ?? this.isEquipmentNotApplicable,
      calibrationProcess: calibrationProcess ?? this.calibrationProcess,
      calibrationLogAttachment:
          calibrationLogAttachment ?? this.calibrationLogAttachment,
      isCalibrationNotApplicable:
          isCalibrationNotApplicable ?? this.isCalibrationNotApplicable,
      electricalInstallationCertAttachment:
          electricalInstallationCertAttachment ??
              this.electricalInstallationCertAttachment,
      isElectricalInstallationCertNA:
          isElectricalInstallationCertNA ?? this.isElectricalInstallationCertNA,
      minorElectricalWorksAttachment:
          minorElectricalWorksAttachment ?? this.minorElectricalWorksAttachment,
      isMinorElectricalWorksNA:
          isMinorElectricalWorksNA ?? this.isMinorElectricalWorksNA,
      eicrReportsAttachment:
          eicrReportsAttachment ?? this.eicrReportsAttachment,
      isEicrReportsNA: isEicrReportsNA ?? this.isEicrReportsNA,
      patTestingRecordsAttachment:
          patTestingRecordsAttachment ?? this.patTestingRecordsAttachment,
      isPatTestingRecordsNA:
          isPatTestingRecordsNA ?? this.isPatTestingRecordsNA,
      emergencyLightingCertsAttachment: emergencyLightingCertsAttachment ??
          this.emergencyLightingCertsAttachment,
      isEmergencyLightingCertsNA:
          isEmergencyLightingCertsNA ?? this.isEmergencyLightingCertsNA,
      buildingRegsComplianceAttachment: buildingRegsComplianceAttachment ??
          this.buildingRegsComplianceAttachment,
      isBuildingRegsComplianceNA:
          isBuildingRegsComplianceNA ?? this.isBuildingRegsComplianceNA,
      approvalResponsiblePersonName:
          approvalResponsiblePersonName ?? this.approvalResponsiblePersonName,
      approvalJobTitle: approvalJobTitle ?? this.approvalJobTitle,
      approvalProcessExplanation:
          approvalProcessExplanation ?? this.approvalProcessExplanation,
      isApprovalNotApplicable:
          isApprovalNotApplicable ?? this.isApprovalNotApplicable,
      dangerousConditionsProcedure:
          dangerousConditionsProcedure ?? this.dangerousConditionsProcedure,
      isDangerousConditionsNotApplicable:
          isDangerousConditionsNotApplicable ??
              this.isDangerousConditionsNotApplicable,
      standardTimescale: standardTimescale ?? this.standardTimescale,
      timescaleAdditionalDetails:
          timescaleAdditionalDetails ?? this.timescaleAdditionalDetails,
      isTimescaleNotApplicable:
          isTimescaleNotApplicable ?? this.isTimescaleNotApplicable,
      recordsRetentionExplanation:
          recordsRetentionExplanation ?? this.recordsRetentionExplanation,
      isRecordsRetentionNotApplicable:
          isRecordsRetentionNotApplicable ??
              this.isRecordsRetentionNotApplicable,
      usesSubcontractors: usesSubcontractors ?? this.usesSubcontractors,
      subcontractedServicesDescription: subcontractedServicesDescription ??
          this.subcontractedServicesDescription,
      subcontractorCompetenceProcess:
          subcontractorCompetenceProcess ?? this.subcontractorCompetenceProcess,
      isSubcontractorCompetenceNA:
          isSubcontractorCompetenceNA ?? this.isSubcontractorCompetenceNA,
      supervisionResponsiblePerson:
          supervisionResponsiblePerson ?? this.supervisionResponsiblePerson,
      supervisionQualityExplanation:
          supervisionQualityExplanation ?? this.supervisionQualityExplanation,
      normalWorkingHours: normalWorkingHours ?? this.normalWorkingHours,
      emergencyResponseArrangements:
          emergencyResponseArrangements ?? this.emergencyResponseArrangements,
      emergencyResponseTimes:
          emergencyResponseTimes ?? this.emergencyResponseTimes,
      workingHoursAdditionalExplanation: workingHoursAdditionalExplanation ??
          this.workingHoursAdditionalExplanation,
      quotationsVariationsProcess:
          quotationsVariationsProcess ?? this.quotationsVariationsProcess,
      hasWorkmanshipGuarantee:
          hasWorkmanshipGuarantee ?? this.hasWorkmanshipGuarantee,
      guaranteeTermsDuration:
          guaranteeTermsDuration ?? this.guaranteeTermsDuration,
      complaintsProcedure: complaintsProcedure ?? this.complaintsProcedure,
      firstReference: firstReference ?? this.firstReference,
      secondReference: secondReference ?? this.secondReference,
      declarationAccuracyAccepted:
          declarationAccuracyAccepted ?? this.declarationAccuracyAccepted,
      declarationCompetenceAccepted:
          declarationCompetenceAccepted ?? this.declarationCompetenceAccepted,
      declarationSafetyDocumentationAccepted:
          declarationSafetyDocumentationAccepted ??
              this.declarationSafetyDocumentationAccepted,
      declarationHealthSafetyResponsibilityAccepted:
          declarationHealthSafetyResponsibilityAccepted ??
              this.declarationHealthSafetyResponsibilityAccepted,
      confirmationFullName:
          confirmationFullName ?? this.confirmationFullName,
      confirmationPosition:
          confirmationPosition ?? this.confirmationPosition,
      signatureType: signatureType ?? this.signatureType,
      typedSignature: typedSignature ?? this.typedSignature,
      signatureFileReference:
          signatureFileReference ?? this.signatureFileReference,
      confirmationDate: confirmationDate ?? this.confirmationDate,
      applicationSubmissionStatus:
          applicationSubmissionStatus ?? this.applicationSubmissionStatus,
      applicationReferenceId:
          applicationReferenceId ?? this.applicationReferenceId,
      submittedAt: submittedAt ?? this.submittedAt,
      currentStep: currentStep ?? this.currentStep,
      isCompleted: isCompleted ?? this.isCompleted,
      lastSaved: lastSaved ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyName': companyName,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'city': city,
      'county': county,
      'postcode': postcode,
      'country': country,
      'registrationNumber': registrationNumber,
      'isRegistrationNotApplicable': isRegistrationNotApplicable,
      'contactFullName': contactFullName,
      'contactJobTitle': contactJobTitle,
      'contactPhone': contactPhone,
      'contactEmail': contactEmail,
      'selectedRegions': selectedRegions,
      'hasOtherArea': hasOtherArea,
      'otherArea': otherArea,
      'workType': workType,
      'selectedServices': selectedServices,
      'hasOtherService': hasOtherService,
      'otherService': otherService,
      'selectedElectricalServices': selectedElectricalServices,
      'selectedOtherServices': selectedOtherServices,
      'serviceExperiences': serviceExperiences,
      'serviceDescriptions': serviceDescriptions,
      'technicalStandardsName': technicalStandardsName,
      'technicalStandardsPosition': technicalStandardsPosition,
      'technicalStandardsExperienceYears': technicalStandardsExperienceYears,
      'coreQualificationsAttachment': coreQualificationsAttachment,
      'bs7671Process': bs7671Process,
      'testingQualificationsStatus': testingQualificationsStatus,
      'testingQualificationAttachment': testingQualificationAttachment,
      'scopeOfTesting': scopeOfTesting,
      'practicalElectricalExperience': practicalElectricalExperience,
      'employApprenticesStatus': employApprenticesStatus,
      'apprenticeSupervision': apprenticeSupervision,
      'ecsCardsStatus': ecsCardsStatus,
      'competentPersonScheme': competentPersonScheme,
      'otherSchemeName': otherSchemeName,
      'schemeCategory': schemeCategory,
      'schemeRegistrationNumber': schemeRegistrationNumber,
      'schemeCertificateAttachment': schemeCertificateAttachment,
      'registeredWorkCategories': registeredWorkCategories,
      'supervisorFullName': supervisorFullName,
      'supervisorPosition': supervisorPosition,
      'buildingRegsNotificationProcess': buildingRegsNotificationProcess,
      'signatoryName': signatoryName,
      'signatoryPosition': signatoryPosition,
      'signatoryQualityControlProcess': signatoryQualityControlProcess,
      'hasPublicLiability': hasPublicLiability,
      'publicLiabilityInsurer': publicLiabilityInsurer,
      'publicLiabilityPolicyNumber': publicLiabilityPolicyNumber,
      'publicLiabilityLimit': publicLiabilityLimit,
      'publicLiabilityExpiry': publicLiabilityExpiry,
      'publicLiabilityActivitiesCovered': publicLiabilityActivitiesCovered,
      'publicLiabilityAttachment': publicLiabilityAttachment,
      'employersLiabilityStatus': employersLiabilityStatus,
      'employersLiabilityInsurer': employersLiabilityInsurer,
      'employersLiabilityLimit': employersLiabilityLimit,
      'employersLiabilityExpiry': employersLiabilityExpiry,
      'employersLiabilityAttachment': employersLiabilityAttachment,
      'professionalIndemnityStatus': professionalIndemnityStatus,
      'professionalIndemnityInsurer': professionalIndemnityInsurer,
      'professionalIndemnityPolicyNumber': professionalIndemnityPolicyNumber,
      'professionalIndemnityLimit': professionalIndemnityLimit,
      'professionalIndemnityExpiry': professionalIndemnityExpiry,
      'professionalIndemnityAttachment': professionalIndemnityAttachment,
      'professionalIndemnityExplanation': professionalIndemnityExplanation,
      'subcontractorCoverageStatus': subcontractorCoverageStatus,
      'coverageRestrictions': coverageRestrictions,
      'coverageSupportingAttachment': coverageSupportingAttachment,
      'advisoryType': advisoryType,
      'adviserFullName': adviserFullName,
      'adviserPosition': adviserPosition,
      'adviserContactNumber': adviserContactNumber,
      'adviserQualifications': adviserQualifications,
      'adviserYearsOfExperience': adviserYearsOfExperience,
      'hasHealthSafetyPolicy': hasHealthSafetyPolicy,
      'healthSafetyPolicyAttachment': healthSafetyPolicyAttachment,
      'selectedRiskAssessmentCategories': selectedRiskAssessmentCategories,
      'riskAssessmentAttachments': riskAssessmentAttachments,
      'ramsAttachment': ramsAttachment,
      'safeIsolationAttachment': safeIsolationAttachment,
      'riskAssessmentReviewProcess': riskAssessmentReviewProcess,
      'liveElectricalWorkControls': liveElectricalWorkControls,
      'trainingSupervisionProcess': trainingSupervisionProcess,
      'firstAidEmergencyArrangements': firstAidEmergencyArrangements,
      'healthSafetySupportStatus': healthSafetySupportStatus,
      'selectedSupportAreas': selectedSupportAreas,
      'otherSupportSpecification': otherSupportSpecification,
      'hasAccidentsReported': hasAccidentsReported,
      'incidents': incidents.map((e) => e.toJson()).toList(),
      'hasRiddorReports': hasRiddorReports,
      'riddorDetails': riddorDetails,
      'hasEnforcementActions': hasEnforcementActions,
      'enforcementDetails': enforcementDetails,
      'hasOngoingInvestigations': hasOngoingInvestigations,
      'investigationDetails': investigationDetails,
      'nearMissesLessonsLearned': nearMissesLessonsLearned,
      'inspectionEquipmentDetails': inspectionEquipmentDetails,
      'isEquipmentNotApplicable': isEquipmentNotApplicable,
      'calibrationProcess': calibrationProcess,
      'calibrationLogAttachment': calibrationLogAttachment,
      'isCalibrationNotApplicable': isCalibrationNotApplicable,
      'electricalInstallationCertAttachment':
          electricalInstallationCertAttachment,
      'isElectricalInstallationCertNA': isElectricalInstallationCertNA,
      'minorElectricalWorksAttachment': minorElectricalWorksAttachment,
      'isMinorElectricalWorksNA': isMinorElectricalWorksNA,
      'eicrReportsAttachment': eicrReportsAttachment,
      'isEicrReportsNA': isEicrReportsNA,
      'patTestingRecordsAttachment': patTestingRecordsAttachment,
      'isPatTestingRecordsNA': isPatTestingRecordsNA,
      'emergencyLightingCertsAttachment': emergencyLightingCertsAttachment,
      'isEmergencyLightingCertsNA': isEmergencyLightingCertsNA,
      'buildingRegsComplianceAttachment': buildingRegsComplianceAttachment,
      'isBuildingRegsComplianceNA': isBuildingRegsComplianceNA,
      'approvalResponsiblePersonName': approvalResponsiblePersonName,
      'approvalJobTitle': approvalJobTitle,
      'approvalProcessExplanation': approvalProcessExplanation,
      'isApprovalNotApplicable': isApprovalNotApplicable,
      'dangerousConditionsProcedure': dangerousConditionsProcedure,
      'isDangerousConditionsNotApplicable': isDangerousConditionsNotApplicable,
      'standardTimescale': standardTimescale,
      'timescaleAdditionalDetails': timescaleAdditionalDetails,
      'isTimescaleNotApplicable': isTimescaleNotApplicable,
      'recordsRetentionExplanation': recordsRetentionExplanation,
      'isRecordsRetentionNotApplicable': isRecordsRetentionNotApplicable,
      'usesSubcontractors': usesSubcontractors,
      'subcontractedServicesDescription': subcontractedServicesDescription,
      'subcontractorCompetenceProcess': subcontractorCompetenceProcess,
      'isSubcontractorCompetenceNA': isSubcontractorCompetenceNA,
      'supervisionResponsiblePerson': supervisionResponsiblePerson,
      'supervisionQualityExplanation': supervisionQualityExplanation,
      'normalWorkingHours': normalWorkingHours,
      'emergencyResponseArrangements': emergencyResponseArrangements,
      'emergencyResponseTimes': emergencyResponseTimes,
      'workingHoursAdditionalExplanation': workingHoursAdditionalExplanation,
      'quotationsVariationsProcess': quotationsVariationsProcess,
      'hasWorkmanshipGuarantee': hasWorkmanshipGuarantee,
      'guaranteeTermsDuration': guaranteeTermsDuration,
      'complaintsProcedure': complaintsProcedure,
      'firstReference': firstReference.toJson(),
      'secondReference': secondReference.toJson(),
      'declarationAccuracyAccepted': declarationAccuracyAccepted,
      'declarationCompetenceAccepted': declarationCompetenceAccepted,
      'declarationSafetyDocumentationAccepted':
          declarationSafetyDocumentationAccepted,
      'declarationHealthSafetyResponsibilityAccepted':
          declarationHealthSafetyResponsibilityAccepted,
      'confirmationFullName': confirmationFullName,
      'confirmationPosition': confirmationPosition,
      'signatureType': signatureType,
      'typedSignature': typedSignature,
      'signatureFileReference': signatureFileReference,
      'confirmationDate': confirmationDate,
      'applicationSubmissionStatus': applicationSubmissionStatus,
      'applicationReferenceId': applicationReferenceId,
      'submittedAt': submittedAt?.toIso8601String(),
      'currentStep': currentStep,
      'isCompleted': isCompleted,
      'lastSaved': lastSaved.toIso8601String(),
    };
  }

  factory ProviderVerificationDraft.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['lastSaved'] ?? '');
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return ProviderVerificationDraft(
      companyName: json['companyName']?.toString() ?? '',
      addressLine1: json['addressLine1']?.toString() ?? '',
      addressLine2: json['addressLine2']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      county: json['county']?.toString() ?? '',
      postcode: json['postcode']?.toString() ?? '',
      country: json['country']?.toString() ?? 'England',
      registrationNumber: json['registrationNumber']?.toString() ?? '',
      isRegistrationNotApplicable:
          json['isRegistrationNotApplicable'] == true,
      contactFullName: json['contactFullName']?.toString() ?? '',
      contactJobTitle: json['contactJobTitle']?.toString() ?? '',
      contactPhone: json['contactPhone']?.toString() ?? '',
      contactEmail: json['contactEmail']?.toString() ?? '',
      selectedRegions: (json['selectedRegions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      hasOtherArea: json['hasOtherArea'] == true,
      otherArea: json['otherArea']?.toString() ?? '',
      workType: json['workType']?.toString() ?? 'Both',
      selectedServices: (json['selectedServices'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      hasOtherService: json['hasOtherService'] == true,
      otherService: json['otherService']?.toString() ?? '',
      selectedElectricalServices:
          (json['selectedElectricalServices'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
      selectedOtherServices:
          (json['selectedOtherServices'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
      serviceExperiences:
          (json['serviceExperiences'] as Map<String, dynamic>?)
                  ?.map((k, v) => MapEntry(k, v)) ??
              const {},
      serviceDescriptions:
          (json['serviceDescriptions'] as Map<String, dynamic>?)
                  ?.map((k, v) => MapEntry(k, v?.toString() ?? '')) ??
              const {},
      technicalStandardsName:
          json['technicalStandardsName']?.toString() ?? '',
      technicalStandardsPosition:
          json['technicalStandardsPosition']?.toString() ?? '',
      technicalStandardsExperienceYears:
          json['technicalStandardsExperienceYears']?.toString() ?? '',
      coreQualificationsAttachment:
          json['coreQualificationsAttachment'] as Map<String, dynamic>?,
      bs7671Process: json['bs7671Process']?.toString() ?? '',
      testingQualificationsStatus:
          json['testingQualificationsStatus']?.toString() ?? 'Yes',
      testingQualificationAttachment:
          json['testingQualificationAttachment'] as Map<String, dynamic>?,
      scopeOfTesting: json['scopeOfTesting']?.toString() ??
          'Both (Initial & Periodic)',
      practicalElectricalExperience:
          json['practicalElectricalExperience']?.toString() ?? '',
      employApprenticesStatus:
          json['employApprenticesStatus']?.toString() ?? 'Yes',
      apprenticeSupervision:
          json['apprenticeSupervision']?.toString() ?? '',
      ecsCardsStatus: json['ecsCardsStatus']?.toString() ?? 'Yes',
      competentPersonScheme:
          json['competentPersonScheme']?.toString() ?? 'NICEIC',
      otherSchemeName: json['otherSchemeName']?.toString() ?? '',
      schemeCategory: json['schemeCategory']?.toString() ?? '',
      schemeRegistrationNumber:
          json['schemeRegistrationNumber']?.toString() ?? '',
      schemeCertificateAttachment:
          json['schemeCertificateAttachment'] as Map<String, dynamic>?,
      registeredWorkCategories:
          (json['registeredWorkCategories'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const ['Commercial'],
      supervisorFullName: json['supervisorFullName']?.toString() ?? '',
      supervisorPosition: json['supervisorPosition']?.toString() ?? '',
      buildingRegsNotificationProcess:
          json['buildingRegsNotificationProcess']?.toString() ?? '',
      signatoryName: json['signatoryName']?.toString() ?? '',
      signatoryPosition: json['signatoryPosition']?.toString() ?? '',
      signatoryQualityControlProcess:
          json['signatoryQualityControlProcess']?.toString() ?? '',
      hasPublicLiability:
          json['hasPublicLiability']?.toString() ?? 'Yes',
      publicLiabilityInsurer:
          json['publicLiabilityInsurer']?.toString() ?? '',
      publicLiabilityPolicyNumber:
          json['publicLiabilityPolicyNumber']?.toString() ?? '',
      publicLiabilityLimit:
          json['publicLiabilityLimit']?.toString() ?? '',
      publicLiabilityExpiry:
          json['publicLiabilityExpiry']?.toString() ?? '',
      publicLiabilityActivitiesCovered:
          json['publicLiabilityActivitiesCovered']?.toString() ?? '',
      publicLiabilityAttachment:
          json['publicLiabilityAttachment'] as Map<String, dynamic>?,
      employersLiabilityStatus:
          json['employersLiabilityStatus']?.toString() ?? 'Yes',
      employersLiabilityInsurer:
          json['employersLiabilityInsurer']?.toString() ?? '',
      employersLiabilityLimit:
          json['employersLiabilityLimit']?.toString() ?? '',
      employersLiabilityExpiry:
          json['employersLiabilityExpiry']?.toString() ?? '',
      employersLiabilityAttachment:
          json['employersLiabilityAttachment'] as Map<String, dynamic>?,
      professionalIndemnityStatus:
          json['professionalIndemnityStatus']?.toString() ?? 'N/A',
      professionalIndemnityInsurer:
          json['professionalIndemnityInsurer']?.toString() ?? '',
      professionalIndemnityPolicyNumber:
          json['professionalIndemnityPolicyNumber']?.toString() ?? '',
      professionalIndemnityLimit:
          json['professionalIndemnityLimit']?.toString() ?? '',
      professionalIndemnityExpiry:
          json['professionalIndemnityExpiry']?.toString() ?? '',
      professionalIndemnityAttachment:
          json['professionalIndemnityAttachment'] as Map<String, dynamic>?,
      professionalIndemnityExplanation:
          json['professionalIndemnityExplanation']?.toString() ??
              'Services provided do not involve design-based consultancy or high-value reporting that requires PI cover according to our current client contracts.',
      subcontractorCoverageStatus:
          json['subcontractorCoverageStatus']?.toString() ?? 'Yes',
      coverageRestrictions:
          json['coverageRestrictions']?.toString() ?? '',
      coverageSupportingAttachment:
          json['coverageSupportingAttachment'] as Map<String, dynamic>?,
      advisoryType:
          json['advisoryType']?.toString() ?? 'Internal',
      adviserFullName:
          json['adviserFullName']?.toString() ?? '',
      adviserPosition:
          json['adviserPosition']?.toString() ?? '',
      adviserContactNumber:
          json['adviserContactNumber']?.toString() ?? '',
      adviserQualifications:
          json['adviserQualifications']?.toString() ?? '',
      adviserYearsOfExperience:
          json['adviserYearsOfExperience']?.toString() ?? '',
      hasHealthSafetyPolicy:
          json['hasHealthSafetyPolicy']?.toString() ?? 'Yes',
      healthSafetyPolicyAttachment:
          json['healthSafetyPolicyAttachment'] as Map<String, dynamic>?,
      selectedRiskAssessmentCategories:
          (json['selectedRiskAssessmentCategories'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
      riskAssessmentAttachments:
          (json['riskAssessmentAttachments'] as Map<String, dynamic>?) ??
              const {},
      ramsAttachment:
          json['ramsAttachment'] as Map<String, dynamic>?,
      safeIsolationAttachment:
          json['safeIsolationAttachment'] as Map<String, dynamic>?,
      riskAssessmentReviewProcess:
          json['riskAssessmentReviewProcess']?.toString() ?? '',
      liveElectricalWorkControls:
          json['liveElectricalWorkControls']?.toString() ?? '',
      trainingSupervisionProcess:
          json['trainingSupervisionProcess']?.toString() ?? '',
      firstAidEmergencyArrangements:
          json['firstAidEmergencyArrangements']?.toString() ?? '',
      healthSafetySupportStatus:
          json['healthSafetySupportStatus']?.toString() ?? 'Discuss',
      selectedSupportAreas:
          (json['selectedSupportAreas'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              const [],
      otherSupportSpecification:
          json['otherSupportSpecification']?.toString() ?? '',
      hasAccidentsReported:
          json['hasAccidentsReported']?.toString() ?? 'Yes',
      incidents: (json['incidents'] as List<dynamic>?)
              ?.map((e) =>
                  SafetyIncidentRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      hasRiddorReports:
          json['hasRiddorReports']?.toString() ?? 'No',
      riddorDetails: json['riddorDetails']?.toString() ?? '',
      hasEnforcementActions:
          json['hasEnforcementActions']?.toString() ?? 'No',
      enforcementDetails:
          json['enforcementDetails']?.toString() ?? '',
      hasOngoingInvestigations:
          json['hasOngoingInvestigations']?.toString() ?? 'No',
      investigationDetails:
          json['investigationDetails']?.toString() ?? '',
      nearMissesLessonsLearned:
          json['nearMissesLessonsLearned']?.toString() ?? '',
      inspectionEquipmentDetails:
          json['inspectionEquipmentDetails']?.toString() ?? '',
      isEquipmentNotApplicable:
          json['isEquipmentNotApplicable'] == true,
      calibrationProcess: json['calibrationProcess']?.toString() ?? '',
      calibrationLogAttachment:
          json['calibrationLogAttachment'] as Map<String, dynamic>?,
      isCalibrationNotApplicable:
          json['isCalibrationNotApplicable'] == true,
      electricalInstallationCertAttachment:
          json['electricalInstallationCertAttachment']
              as Map<String, dynamic>?,
      isElectricalInstallationCertNA:
          json['isElectricalInstallationCertNA'] == true,
      minorElectricalWorksAttachment:
          json['minorElectricalWorksAttachment'] as Map<String, dynamic>?,
      isMinorElectricalWorksNA:
          json['isMinorElectricalWorksNA'] == true,
      eicrReportsAttachment:
          json['eicrReportsAttachment'] as Map<String, dynamic>?,
      isEicrReportsNA: json['isEicrReportsNA'] == true,
      patTestingRecordsAttachment:
          json['patTestingRecordsAttachment'] as Map<String, dynamic>?,
      isPatTestingRecordsNA:
          json['isPatTestingRecordsNA'] == true,
      emergencyLightingCertsAttachment:
          json['emergencyLightingCertsAttachment'] as Map<String, dynamic>?,
      isEmergencyLightingCertsNA:
          json['isEmergencyLightingCertsNA'] == true,
      buildingRegsComplianceAttachment:
          json['buildingRegsComplianceAttachment'] as Map<String, dynamic>?,
      isBuildingRegsComplianceNA:
          json['isBuildingRegsComplianceNA'] == true,
      approvalResponsiblePersonName:
          json['approvalResponsiblePersonName']?.toString() ?? '',
      approvalJobTitle: json['approvalJobTitle']?.toString() ?? '',
      approvalProcessExplanation:
          json['approvalProcessExplanation']?.toString() ?? '',
      isApprovalNotApplicable:
          json['isApprovalNotApplicable'] == true,
      dangerousConditionsProcedure:
          json['dangerousConditionsProcedure']?.toString() ?? '',
      isDangerousConditionsNotApplicable:
          json['isDangerousConditionsNotApplicable'] == true,
      standardTimescale: json['standardTimescale']?.toString() ??
          'Within 14 working days',
      timescaleAdditionalDetails:
          json['timescaleAdditionalDetails']?.toString() ?? '',
      isTimescaleNotApplicable:
          json['isTimescaleNotApplicable'] == true,
      recordsRetentionExplanation:
          json['recordsRetentionExplanation']?.toString() ?? '',
      isRecordsRetentionNotApplicable:
          json['isRecordsRetentionNotApplicable'] == true,
      usesSubcontractors:
          json['usesSubcontractors']?.toString() ?? 'Yes',
      subcontractedServicesDescription:
          json['subcontractedServicesDescription']?.toString() ?? '',
      subcontractorCompetenceProcess:
          json['subcontractorCompetenceProcess']?.toString() ?? '',
      isSubcontractorCompetenceNA:
          json['isSubcontractorCompetenceNA'] == true,
      supervisionResponsiblePerson:
          json['supervisionResponsiblePerson']?.toString() ?? '',
      supervisionQualityExplanation:
          json['supervisionQualityExplanation']?.toString() ?? '',
      normalWorkingHours: json['normalWorkingHours']?.toString() ?? '',
      emergencyResponseArrangements:
          json['emergencyResponseArrangements']?.toString() ?? '',
      emergencyResponseTimes:
          json['emergencyResponseTimes']?.toString() ?? '',
      workingHoursAdditionalExplanation:
          json['workingHoursAdditionalExplanation']?.toString() ?? '',
      quotationsVariationsProcess:
          json['quotationsVariationsProcess']?.toString() ?? '',
      hasWorkmanshipGuarantee:
          json['hasWorkmanshipGuarantee']?.toString() ?? 'Yes',
      guaranteeTermsDuration:
          json['guaranteeTermsDuration']?.toString() ?? '',
      complaintsProcedure: json['complaintsProcedure']?.toString() ?? '',
      firstReference: json['firstReference'] != null
          ? ProviderWorkReference.fromJson(
              json['firstReference'] as Map<String, dynamic>)
          : const ProviderWorkReference(workType: 'Domestic'),
      secondReference: json['secondReference'] != null
          ? ProviderWorkReference.fromJson(
              json['secondReference'] as Map<String, dynamic>)
          : const ProviderWorkReference(workType: 'Commercial'),
      declarationAccuracyAccepted:
          json['declarationAccuracyAccepted'] == true,
      declarationCompetenceAccepted:
          json['declarationCompetenceAccepted'] == true,
      declarationSafetyDocumentationAccepted:
          json['declarationSafetyDocumentationAccepted'] == true,
      declarationHealthSafetyResponsibilityAccepted:
          json['declarationHealthSafetyResponsibilityAccepted'] == true,
      confirmationFullName:
          json['confirmationFullName']?.toString() ?? '',
      confirmationPosition:
          json['confirmationPosition']?.toString() ?? '',
      signatureType: json['signatureType']?.toString() ?? 'drawn',
      typedSignature: json['typedSignature']?.toString() ?? '',
      signatureFileReference:
          json['signatureFileReference']?.toString() ?? '',
      confirmationDate: json['confirmationDate']?.toString() ?? '',
      applicationSubmissionStatus:
          json['applicationSubmissionStatus']?.toString() ?? 'Draft',
      applicationReferenceId:
          json['applicationReferenceId']?.toString() ?? '',
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'].toString())
          : null,
      currentStep: (json['currentStep'] as int?) ?? 1,
      isCompleted: json['isCompleted'] == true,
      lastSaved: parsedDate,
    );
  }

  static ProviderVerificationDraft empty() {
    return ProviderVerificationDraft(
      country: 'England',
      workType: 'Both',
      registeredWorkCategories: const ['Commercial'],
      competentPersonScheme: 'NICEIC',
      testingQualificationsStatus: 'Yes',
      scopeOfTesting: 'Both (Initial & Periodic)',
      employApprenticesStatus: 'Yes',
      ecsCardsStatus: 'Yes',
      hasPublicLiability: 'Yes',
      employersLiabilityStatus: 'Yes',
      professionalIndemnityStatus: 'N/A',
      subcontractorCoverageStatus: 'Yes',
      advisoryType: 'Internal',
      hasHealthSafetyPolicy: 'Yes',
      healthSafetySupportStatus: 'Discuss',
      hasAccidentsReported: 'Yes',
      hasRiddorReports: 'No',
      hasEnforcementActions: 'No',
      hasOngoingInvestigations: 'No',
      standardTimescale: 'Within 14 working days',
      usesSubcontractors: 'Yes',
      hasWorkmanshipGuarantee: 'Yes',
      firstReference: const ProviderWorkReference(workType: 'Domestic'),
      secondReference: const ProviderWorkReference(workType: 'Commercial'),
      declarationAccuracyAccepted: false,
      declarationCompetenceAccepted: false,
      declarationSafetyDocumentationAccepted: false,
      declarationHealthSafetyResponsibilityAccepted: false,
      confirmationFullName: '',
      confirmationPosition: '',
      signatureType: 'drawn',
      typedSignature: '',
      signatureFileReference: '',
      confirmationDate: '',
      applicationSubmissionStatus: 'Draft',
      applicationReferenceId: '',
      submittedAt: null,
      lastSaved: DateTime.now(),
    );
  }
}
