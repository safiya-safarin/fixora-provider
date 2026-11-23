import 'package:flutter/material.dart';
import '../../shared/utils/shared_preferences_helper.dart';
import '../models/provider_verification_draft.dart';
import '../screens/profile/document_verification/provider_contractor_declaration_screen.dart';
import '../screens/profile/document_verification/steps/provider_accidents_safety_step.dart';
import '../screens/profile/document_verification/steps/provider_company_information_step.dart';
import '../screens/profile/document_verification/steps/provider_health_safety_step.dart';
import '../screens/profile/document_verification/steps/provider_inspection_certification_step.dart';
import '../screens/profile/document_verification/steps/provider_insurance_step.dart';
import '../screens/profile/document_verification/steps/provider_select_services_step.dart';
import '../screens/profile/document_verification/steps/provider_subcontractors_service_delivery_step.dart';
import '../screens/profile/document_verification/steps/provider_technical_competence_step.dart';

/// Individual step verification check result
class ProviderVerificationStepCheck {
  final int stepNumber;
  final String stepTitle;
  final int completedRequirements;
  final int totalRequirements;
  final bool isComplete;
  final List<String> missingRequirements;

  const ProviderVerificationStepCheck({
    required this.stepNumber,
    required this.stepTitle,
    required this.completedRequirements,
    required this.totalRequirements,
    required this.isComplete,
    this.missingRequirements = const [],
  });

  double get ratio =>
      totalRequirements == 0 ? 0.0 : (completedRequirements / totalRequirements);
}

/// Comprehensive progress report across all 8 verification steps and declaration
class ProviderVerificationProgressReport {
  final int percentage; // 0 to 100
  final int completedStepsCount; // 0 to 8
  final bool isPristineEmpty;
  final bool isAllStepsComplete;
  final int nextIncompleteStep; // 1 to 8, or 9 for Contractor Declaration
  final Map<int, ProviderVerificationStepCheck> stepChecks;
  final String verificationStatus; // 'Not Started', 'Draft In Progress', 'Ready for Submission', 'Submitted', 'Under Review', 'Approved'
  final bool isSubmitted;
  final bool isApproved;

  const ProviderVerificationProgressReport({
    required this.percentage,
    this.completedStepsCount = 0,
    required this.isPristineEmpty,
    required this.isAllStepsComplete,
    required this.nextIncompleteStep,
    required this.stepChecks,
    required this.verificationStatus,
    this.isSubmitted = false,
    this.isApproved = false,
  });
}

/// Centralized calculator for Provider Verification progress, step completion,
/// and resume navigation across the 8-step workflow.
class ProviderVerificationProgressCalculator {
  /// Checks whether a draft is pristine / untouched (contains no meaningful user input)
  static bool isDraftEmpty(ProviderVerificationDraft? draft) {
    if (draft == null) return true;

    final hasCompanyName = draft.companyName.trim().isNotEmpty;
    final hasAddress = draft.addressLine1.trim().isNotEmpty ||
        draft.city.trim().isNotEmpty ||
        draft.postcode.trim().isNotEmpty;
    final hasContact = draft.contactFullName.trim().isNotEmpty ||
        draft.contactPhone.trim().isNotEmpty ||
        draft.contactEmail.trim().isNotEmpty;
    final hasRegions = draft.selectedRegions.isNotEmpty;
    final hasServices = draft.selectedServices.isNotEmpty;
    final hasElectricalServices = draft.selectedElectricalServices.isNotEmpty;
    final hasOtherServices = draft.selectedOtherServices.isNotEmpty;
    final hasTechStandards =
        draft.technicalStandardsName.trim().isNotEmpty ||
            draft.technicalStandardsPosition.trim().isNotEmpty;
    final hasCoreAttachment = draft.coreQualificationsAttachment != null;
    final hasInsurance = draft.publicLiabilityInsurer.trim().isNotEmpty ||
        draft.publicLiabilityPolicyNumber.trim().isNotEmpty;
    final hasAdviser = draft.adviserFullName.trim().isNotEmpty;
    final hasIncidents = draft.incidents.isNotEmpty;
    final hasEquipment = draft.inspectionEquipmentDetails.trim().isNotEmpty;
    final hasCalibration = draft.calibrationProcess.trim().isNotEmpty ||
        draft.calibrationLogAttachment != null;
    final hasSubcontracting =
        draft.subcontractedServicesDescription.trim().isNotEmpty ||
            draft.supervisionResponsiblePerson.trim().isNotEmpty;
    final hasRef1 = draft.firstReference.contactName.trim().isNotEmpty;
    final hasRef2 = draft.secondReference.contactName.trim().isNotEmpty;
    final hasDeclaration = draft.confirmationFullName.trim().isNotEmpty ||
        draft.typedSignature.trim().isNotEmpty;

    return !hasCompanyName &&
        !hasAddress &&
        !hasContact &&
        !hasRegions &&
        !hasServices &&
        !hasElectricalServices &&
        !hasOtherServices &&
        !hasTechStandards &&
        !hasCoreAttachment &&
        !hasInsurance &&
        !hasAdviser &&
        !hasIncidents &&
        !hasEquipment &&
        !hasCalibration &&
        !hasSubcontracting &&
        !hasRef1 &&
        !hasRef2 &&
        !hasDeclaration;
  }

  // ── STEP 1: COMPANY INFORMATION (13 requirements) ──
  static ProviderVerificationStepCheck checkStep1(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 13;
    final List<String> missing = [];

    if (draft.companyName.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Company Name');
    }

    if (draft.addressLine1.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Address Line 1');
    }

    if (draft.city.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('City');
    }

    if (draft.postcode.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Postcode');
    }

    if (draft.country.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Country');
    }

    final hasValidReg = draft.isRegistrationNotApplicable ||
        (draft.registrationNumber.trim().isNotEmpty &&
            draft.registrationNumber.trim().length >= 5);
    if (hasValidReg) {
      completed++;
    } else {
      missing.add('Company Registration Number');
    }

    if (draft.contactFullName.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Contact Full Name');
    }

    if (draft.contactJobTitle.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Contact Job Title');
    }

    if (draft.contactPhone.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Contact Phone');
    }

    if (draft.contactEmail.trim().isNotEmpty &&
        draft.contactEmail.contains('@')) {
      completed++;
    } else {
      missing.add('Contact Email');
    }

    if (draft.selectedRegions.isNotEmpty) {
      completed++;
    } else {
      missing.add('Geographical Regions');
    }

    if (draft.workType.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Work Type');
    }

    if (draft.selectedServices.isNotEmpty) {
      completed++;
    } else {
      missing.add('Services Provided');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 1,
      stepTitle: 'Company Information',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── STEP 2: SELECT SERVICES (2 requirements) ──
  static ProviderVerificationStepCheck checkStep2(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 2;
    final List<String> missing = [];

    final hasServices = draft.selectedElectricalServices.isNotEmpty ||
        draft.selectedOtherServices.isNotEmpty;
    if (hasServices) {
      completed++;
    } else {
      missing.add('At least one trade service selected');
    }

    // Must have experience specified for selected services
    final hasExperiences = draft.serviceExperiences.isNotEmpty;
    if (hasExperiences) {
      completed++;
    } else {
      missing.add('Service experience details');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 2,
      stepTitle: 'Select Services',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── STEP 3: TECHNICAL COMPETENCE & REGISTRATION (6 requirements) ──
  static ProviderVerificationStepCheck checkStep3(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 6;
    final List<String> missing = [];

    if (draft.technicalStandardsName.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Responsible Person Name');
    }

    if (draft.technicalStandardsPosition.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Responsible Person Position');
    }

    final hasCoreAttachment = draft.coreQualificationsAttachment != null &&
        (draft.coreQualificationsAttachment!['name']?.toString().trim().isNotEmpty ??
            false);
    if (hasCoreAttachment) {
      completed++;
    } else {
      missing.add('Core Qualifications Certificate');
    }

    final hasExpOrProcess = draft.bs7671Process.trim().isNotEmpty ||
        draft.practicalElectricalExperience.trim().isNotEmpty;
    if (hasExpOrProcess) {
      completed++;
    } else {
      missing.add('BS 7671 / Practical Experience');
    }

    final hasTestingQual = draft.testingQualificationsStatus != 'Yes' ||
        (draft.testingQualificationAttachment != null &&
            (draft.testingQualificationAttachment!['name']
                    ?.toString()
                    .trim()
                    .isNotEmpty ??
                false));
    if (hasTestingQual) {
      completed++;
    } else {
      missing.add('Testing & Inspection Qualifications Certificate');
    }

    final hasScheme = draft.competentPersonScheme == 'None' ||
        draft.competentPersonScheme == 'N/A' ||
        (draft.competentPersonScheme == 'Other'
            ? draft.otherSchemeName.trim().isNotEmpty
            : draft.schemeRegistrationNumber.trim().isNotEmpty);
    if (hasScheme) {
      completed++;
    } else {
      missing.add('Competent Person Scheme Details');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 3,
      stepTitle: 'Technical Competence & Registration',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── STEP 4: INSURANCE (4 requirements) ──
  static ProviderVerificationStepCheck checkStep4(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 4;
    final List<String> missing = [];

    // Public liability
    final hasPL = draft.hasPublicLiability == 'No' ||
        (draft.publicLiabilityInsurer.trim().isNotEmpty &&
            draft.publicLiabilityLimit.trim().isNotEmpty &&
            draft.publicLiabilityAttachment != null);
    if (hasPL) {
      completed++;
    } else {
      missing.add('Public Liability Insurance');
    }

    // Employers' liability
    final hasEL = draft.employersLiabilityStatus == 'No' ||
        draft.employersLiabilityStatus == 'Exempt' ||
        (draft.employersLiabilityInsurer.trim().isNotEmpty &&
            draft.employersLiabilityLimit.trim().isNotEmpty);
    if (hasEL) {
      completed++;
    } else {
      missing.add('Employers Liability Insurance');
    }

    // Professional indemnity
    final hasPI = draft.professionalIndemnityStatus == 'N/A' ||
        (draft.professionalIndemnityStatus == 'Yes'
            ? (draft.professionalIndemnityInsurer.trim().isNotEmpty &&
                draft.professionalIndemnityLimit.trim().isNotEmpty)
            : draft.professionalIndemnityExplanation.trim().isNotEmpty);
    if (hasPI) {
      completed++;
    } else {
      missing.add('Professional Indemnity Insurance');
    }

    // Subcontractor coverage
    if (draft.subcontractorCoverageStatus.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Subcontractor Coverage Status');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 4,
      stepTitle: 'Insurance',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── STEP 5: HEALTH & SAFETY (3 requirements) ──
  static ProviderVerificationStepCheck checkStep5(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 3;
    final List<String> missing = [];

    final hasAdviser = draft.advisoryType == 'None' ||
        (draft.adviserFullName.trim().isNotEmpty &&
            draft.adviserPosition.trim().isNotEmpty);
    if (hasAdviser) {
      completed++;
    } else {
      missing.add('Health & Safety Adviser Details');
    }

    final hasPolicy = draft.hasHealthSafetyPolicy == 'No' ||
        draft.hasHealthSafetyPolicy == 'N/A' ||
        draft.healthSafetyPolicyAttachment != null;
    if (hasPolicy) {
      completed++;
    } else {
      missing.add('Health & Safety Policy Document');
    }

    final hasRams = draft.ramsAttachment != null ||
        draft.safeIsolationAttachment != null ||
        draft.riskAssessmentReviewProcess.trim().isNotEmpty ||
        draft.selectedRiskAssessmentCategories.isNotEmpty;
    if (hasRams) {
      completed++;
    } else {
      missing.add('Risk Assessments & RAMS');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 5,
      stepTitle: 'Health & Safety',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── STEP 6: ACCIDENTS & SAFETY RECORD (4 requirements) ──
  static ProviderVerificationStepCheck checkStep6(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 4;
    final List<String> missing = [];

    // Accidents
    final hasAccidents = draft.hasAccidentsReported == 'No' ||
        (draft.incidents.isNotEmpty &&
            draft.incidents.every((inc) =>
                inc.date.trim().isNotEmpty && inc.details.trim().isNotEmpty));
    if (hasAccidents) {
      completed++;
    } else {
      missing.add('Accident & Injury Details');
    }

    // RIDDOR
    final hasRiddor = draft.hasRiddorReports == 'No' ||
        draft.riddorDetails.trim().isNotEmpty;
    if (hasRiddor) {
      completed++;
    } else {
      missing.add('RIDDOR Reports Information');
    }

    // Enforcement actions
    final hasEnforcement = draft.hasEnforcementActions == 'No' ||
        draft.enforcementDetails.trim().isNotEmpty;
    if (hasEnforcement) {
      completed++;
    } else {
      missing.add('Enforcement Actions Information');
    }

    // Investigations
    final hasInvestigations = draft.hasOngoingInvestigations == 'No' ||
        draft.investigationDetails.trim().isNotEmpty;
    if (hasInvestigations) {
      completed++;
    } else {
      missing.add('Ongoing Investigations Information');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 6,
      stepTitle: 'Accidents & Safety Record',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── STEP 7: INSPECTION, TESTING & CERTIFICATION (6 requirements) ──
  static ProviderVerificationStepCheck checkStep7(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 6;
    final List<String> missing = [];

    if (draft.isEquipmentNotApplicable ||
        draft.inspectionEquipmentDetails.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Inspection & Testing Equipment');
    }

    if (draft.isCalibrationNotApplicable ||
        draft.calibrationProcess.trim().isNotEmpty ||
        draft.calibrationLogAttachment != null) {
      completed++;
    } else {
      missing.add('Equipment Calibration Details');
    }

    if (draft.isApprovalNotApplicable ||
        (draft.approvalResponsiblePersonName.trim().isNotEmpty &&
            draft.approvalJobTitle.trim().isNotEmpty)) {
      completed++;
    } else {
      missing.add('Report Approval Responsible Person');
    }

    if (draft.isDangerousConditionsNotApplicable ||
        draft.dangerousConditionsProcedure.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Dangerous Conditions Procedure');
    }

    if (draft.isTimescaleNotApplicable ||
        draft.standardTimescale.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Certificate Issuance Timescale');
    }

    if (draft.isRecordsRetentionNotApplicable ||
        draft.recordsRetentionExplanation.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Records Retention Process');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 7,
      stepTitle: 'Inspection, Testing & Certification',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── STEP 8: SUBCONTRACTORS & SERVICE DELIVERY (7 requirements) ──
  static ProviderVerificationStepCheck checkStep8(ProviderVerificationDraft draft) {
    int completed = 0;
    const int total = 7;
    final List<String> missing = [];

    if (draft.usesSubcontractors == 'No' ||
        draft.subcontractedServicesDescription.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Subcontracted Services Description');
    }

    if (draft.isSubcontractorCompetenceNA ||
        draft.subcontractorCompetenceProcess.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Subcontractor Competence Verification');
    }

    if (draft.supervisionResponsiblePerson.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Quality Supervision Responsible Person');
    }

    if (draft.normalWorkingHours.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Normal Working Hours');
    }

    if (draft.quotationsVariationsProcess.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Quotations & Variations Process');
    }

    if (draft.hasWorkmanshipGuarantee == 'No' ||
        draft.guaranteeTermsDuration.trim().isNotEmpty) {
      completed++;
    } else {
      missing.add('Workmanship Guarantee Terms');
    }

    final hasRef1 = draft.firstReference.contactName.trim().isNotEmpty &&
        draft.firstReference.contactDetails.trim().isNotEmpty;
    final hasRef2 = draft.secondReference.contactName.trim().isNotEmpty &&
        draft.secondReference.contactDetails.trim().isNotEmpty;
    if (hasRef1 && hasRef2) {
      completed++;
    } else {
      missing.add('Two Client Trade References');
    }

    return ProviderVerificationStepCheck(
      stepNumber: 8,
      stepTitle: 'Subcontractors & Service Delivery',
      completedRequirements: completed,
      totalRequirements: total,
      isComplete: completed == total,
      missingRequirements: missing,
    );
  }

  // ── DECLARATION CHECK ──
  static bool checkDeclaration(ProviderVerificationDraft draft) {
    final hasDeclarations = draft.declarationAccuracyAccepted &&
        draft.declarationCompetenceAccepted &&
        draft.declarationSafetyDocumentationAccepted &&
        draft.declarationHealthSafetyResponsibilityAccepted;
    final hasConfirmation = draft.confirmationFullName.trim().isNotEmpty &&
        draft.confirmationPosition.trim().isNotEmpty;
    final hasSignature = draft.signatureType == 'drawn'
        ? draft.signatureFileReference.trim().isNotEmpty
        : draft.typedSignature.trim().isNotEmpty;
    return hasDeclarations && hasConfirmation && hasSignature;
  }

  /// Check whether a specific step (1 to 8) is fully complete
  static bool isStepComplete(int stepNumber, ProviderVerificationDraft draft) {
    switch (stepNumber) {
      case 1:
        return checkStep1(draft).isComplete;
      case 2:
        return checkStep2(draft).isComplete;
      case 3:
        return checkStep3(draft).isComplete;
      case 4:
        return checkStep4(draft).isComplete;
      case 5:
        return checkStep5(draft).isComplete;
      case 6:
        return checkStep6(draft).isComplete;
      case 7:
        return checkStep7(draft).isComplete;
      case 8:
        return checkStep8(draft).isComplete;
      default:
        return false;
    }
  }

  /// Calculates the comprehensive progress report across all 8 steps.
  static ProviderVerificationProgressReport calculateReport(
    ProviderVerificationDraft? draft, {
    bool isBackendVerified = false,
  }) {
    if (draft == null || isDraftEmpty(draft)) {
      final emptyChecks = <int, ProviderVerificationStepCheck>{};
      for (int i = 1; i <= 8; i++) {
        emptyChecks[i] = ProviderVerificationStepCheck(
          stepNumber: i,
          stepTitle: _stepTitle(i),
          completedRequirements: 0,
          totalRequirements: _stepTotal(i),
          isComplete: false,
        );
      }
      return ProviderVerificationProgressReport(
        percentage: 0,
        completedStepsCount: 0,
        isPristineEmpty: true,
        isAllStepsComplete: false,
        nextIncompleteStep: 1,
        stepChecks: emptyChecks,
        verificationStatus: isBackendVerified ? 'Approved' : 'Not Started',
        isSubmitted: false,
        isApproved: isBackendVerified,
      );
    }

    final stepChecks = <int, ProviderVerificationStepCheck>{
      1: checkStep1(draft),
      2: checkStep2(draft),
      3: checkStep3(draft),
      4: checkStep4(draft),
      5: checkStep5(draft),
      6: checkStep6(draft),
      7: checkStep7(draft),
      8: checkStep8(draft),
    };

    int completedSteps = 0;
    int firstIncomplete = 9;

    for (int i = 1; i <= 8; i++) {
      final check = stepChecks[i]!;
      if (check.isComplete) {
        completedSteps++;
      } else if (firstIncomplete == 9) {
        firstIncomplete = i;
      }
    }

    // Exact Step-Based Percentage Formula:
    // Progress Percentage = (Completed Steps / 8) * 100
    // Examples:
    // 0/8: 0%
    // 1/8: 13% (12.5 rounded)
    // 2/8: 25%
    // 3/8: 38% (37.5 rounded)
    // 4/8: 50%
    // 5/8: 63% (62.5 rounded)
    // 6/8: 75%
    // 7/8: 88% (87.5 rounded)
    // 8/8: 100%
    final calculatedPercent = ((completedSteps / 8.0) * 100).round();

    final isAllStepsComplete = completedSteps == 8;
    final finalPercent = isBackendVerified ? 100 : calculatedPercent;

    final isSubmitted = draft.applicationSubmissionStatus == 'Submitted' ||
        draft.applicationSubmissionStatus == 'Under Review';
    final isReadyForSubmission = isAllStepsComplete &&
        (draft.applicationSubmissionStatus == 'Ready for Submission' ||
            checkDeclaration(draft));

    String status;
    if (isBackendVerified) {
      status = 'Approved';
    } else if (draft.applicationSubmissionStatus == 'Under Review') {
      status = 'Under Review';
    } else if (isSubmitted) {
      status = 'Submitted';
    } else if (isReadyForSubmission) {
      status = 'Ready for Submission';
    } else if (finalPercent > 0) {
      status = 'Draft In Progress';
    } else {
      status = 'Not Started';
    }

    return ProviderVerificationProgressReport(
      percentage: finalPercent,
      completedStepsCount: completedSteps,
      isPristineEmpty: false,
      isAllStepsComplete: isAllStepsComplete,
      nextIncompleteStep: firstIncomplete,
      stepChecks: stepChecks,
      verificationStatus: status,
      isSubmitted: isSubmitted,
      isApproved: isBackendVerified,
    );
  }

  /// Merges saved company information, services coverage, and user credentials
  /// into a ProviderVerificationDraft if the draft has empty fields for them.
  static ProviderVerificationDraft mergeWithSavedData(
    ProviderVerificationDraft draft, {
    Map<String, dynamic>? companyInfo,
    Map<String, dynamic>? servicesCoverage,
    String? userName,
    String? userEmail,
    String? contactPerson,
    String? phone,
  }) {
    String companyName = draft.companyName;
    if (companyName.trim().isEmpty) {
      companyName = (companyInfo?['companyName'] as String?)?.trim() ??
          userName?.trim() ??
          '';
    }

    String addressLine1 = draft.addressLine1;
    if (addressLine1.trim().isEmpty) {
      addressLine1 = (companyInfo?['addressLine1'] as String?)?.trim() ?? '';
    }

    String addressLine2 = draft.addressLine2;
    if (addressLine2.trim().isEmpty) {
      addressLine2 = (companyInfo?['addressLine2'] as String?)?.trim() ?? '';
    }

    String city = draft.city;
    if (city.trim().isEmpty) {
      city = (companyInfo?['city'] as String?)?.trim() ?? '';
    }

    String county = draft.county;
    if (county.trim().isEmpty) {
      county = (companyInfo?['state'] as String?)?.trim() ??
          (companyInfo?['county'] as String?)?.trim() ??
          '';
    }

    String postcode = draft.postcode;
    if (postcode.trim().isEmpty) {
      postcode = (companyInfo?['postcode'] as String?)?.trim() ?? '';
    }

    String country = draft.country;
    if (country.trim().isEmpty) {
      country = (companyInfo?['country'] as String?)?.trim() ?? 'England';
    }

    String regNumber = draft.registrationNumber;
    bool isRegNA = draft.isRegistrationNotApplicable;
    if (regNumber.trim().isEmpty && !isRegNA) {
      final savedReg = (companyInfo?['registrationNumber'] as String?)?.trim() ??
          (companyInfo?['companyRegNumber'] as String?)?.trim();
      if (savedReg != null && savedReg.isNotEmpty) {
        regNumber = savedReg;
      }
    }

    String contactName = draft.contactFullName;
    if (contactName.trim().isEmpty) {
      contactName = (companyInfo?['contactName'] as String?)?.trim() ??
          (companyInfo?['primaryContactName'] as String?)?.trim() ??
          contactPerson?.trim() ??
          '';
    }

    String contactJobTitle = draft.contactJobTitle;
    if (contactJobTitle.trim().isEmpty) {
      contactJobTitle = (companyInfo?['contactJobTitle'] as String?)?.trim() ??
          (companyInfo?['jobTitle'] as String?)?.trim() ??
          (contactName.isNotEmpty ? 'Director' : '');
    }

    String contactPhone = draft.contactPhone;
    if (contactPhone.trim().isEmpty) {
      contactPhone = (companyInfo?['businessPhone'] as String?)?.trim() ??
          (companyInfo?['phone'] as String?)?.trim() ??
          phone?.trim() ??
          '';
    }

    String contactEmail = draft.contactEmail;
    if (contactEmail.trim().isEmpty) {
      contactEmail = (companyInfo?['businessEmail'] as String?)?.trim() ??
          (companyInfo?['email'] as String?)?.trim() ??
          userEmail?.trim() ??
          '';
    }

    List<String> regions = draft.selectedRegions;
    if (regions.isEmpty) {
      if (companyInfo != null && companyInfo['selectedRegions'] is List) {
        regions = List<String>.from(companyInfo['selectedRegions']);
      } else if (servicesCoverage != null) {
        final areas = servicesCoverage['coverageAreas'];
        if (areas is List) {
          regions = areas.map((e) => e.toString()).toList();
        } else if (servicesCoverage['selectedRegion'] is String) {
          final reg = (servicesCoverage['selectedRegion'] as String).trim();
          if (reg.isNotEmpty) regions = [reg];
        }
      }
    }

    List<String> services = draft.selectedServices;
    if (services.isEmpty) {
      if (companyInfo != null && companyInfo['selectedServices'] is List) {
        services = List<String>.from(companyInfo['selectedServices']);
      } else if (servicesCoverage != null) {
        final states = servicesCoverage['serviceStates'];
        if (states is Map) {
          services = states.entries
              .where((e) => e.value == true)
              .map((e) => e.key.toString())
              .toList();
        }
      }
    }

    String workType = draft.workType;
    if (workType.trim().isEmpty) {
      workType = (companyInfo?['workType'] as String?)?.trim() ?? 'Both';
    }

    return draft.copyWith(
      companyName: companyName,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      city: city,
      county: county,
      postcode: postcode,
      country: country,
      registrationNumber: regNumber,
      isRegistrationNotApplicable: isRegNA,
      contactFullName: contactName,
      contactJobTitle: contactJobTitle,
      contactPhone: contactPhone,
      contactEmail: contactEmail,
      selectedRegions: regions,
      selectedServices: services,
      workType: workType,
    );
  }

  /// Asynchronously loads the effective ProviderVerificationDraft by checking
  /// SharedPreferences for a stored draft, merging any saved company information,
  /// services coverage, and profile data.
  static Future<ProviderVerificationDraft> loadEffectiveDraft() async {
    final draftMap =
        await SharedPreferencesHelper.getProviderVerificationDraft();
    ProviderVerificationDraft draft = draftMap != null && draftMap.isNotEmpty
        ? ProviderVerificationDraft.fromJson(draftMap)
        : ProviderVerificationDraft.empty();

    final companyInfo =
        await SharedPreferencesHelper.getProviderCompanyInfo();
    final servicesCoverage =
        await SharedPreferencesHelper.getProviderServicesCoverage();
    final userName = await SharedPreferencesHelper.getUserName();
    final userEmail = await SharedPreferencesHelper.getUserEmail();
    final contactPerson =
        await SharedPreferencesHelper.getProviderContactPerson();
    final phone = await SharedPreferencesHelper.getProviderPhone();

    return mergeWithSavedData(
      draft,
      companyInfo: companyInfo,
      servicesCoverage: servicesCoverage,
      userName: userName,
      userEmail: userEmail,
      contactPerson: contactPerson,
      phone: phone,
    );
  }

  /// Calculates the effective progress report from persistent storage
  static Future<ProviderVerificationProgressReport> getEffectiveReport({
    bool isBackendVerified = false,
  }) async {
    final draft = await loadEffectiveDraft();
    return calculateReport(draft, isBackendVerified: isBackendVerified);
  }

  /// Resolves the effective resume screen from persistent storage
  static Future<Widget> getEffectiveResumeScreen() async {
    final draft = await loadEffectiveDraft();
    return getResumeScreen(draft);
  }

  /// Convenience method to compute integer percentage
  static int calculateProgressPercentage(
    ProviderVerificationDraft? draft, {
    bool isBackendVerified = false,
  }) {
    return calculateReport(draft, isBackendVerified: isBackendVerified).percentage;
  }

  /// Identifies the resume step number:
  /// - 1..8: The first incomplete step in the workflow.
  /// - 9: When all 8 steps are complete, routes to Contractor Declaration / Review.
  static int getResumeStepNumber(ProviderVerificationDraft? draft) {
    return calculateReport(draft).nextIncompleteStep;
  }

  /// Resolves the exact existing widget destination for resume navigation.
  static Widget getResumeScreen(ProviderVerificationDraft? draft) {
    final resumeStep = getResumeStepNumber(draft);

    switch (resumeStep) {
      case 1:
        return ProviderCompanyInformationStep(initialDraft: draft);
      case 2:
        return ProviderSelectServicesStep(initialDraft: draft);
      case 3:
        return ProviderTechnicalCompetenceStep(initialDraft: draft);
      case 4:
        return ProviderInsuranceStep(initialDraft: draft);
      case 5:
        return ProviderHealthSafetyStep(initialDraft: draft);
      case 6:
        return ProviderAccidentsSafetyStep(initialDraft: draft);
      case 7:
        return ProviderInspectionCertificationStep(initialDraft: draft);
      case 8:
        return ProviderSubcontractorsServiceDeliveryStep(initialDraft: draft);
      case 9:
      default:
        // All 8 steps complete: navigate to Contractor Declaration or Review
        return ProviderContractorDeclarationScreen(initialDraft: draft);
    }
  }

  static String _stepTitle(int step) {
    switch (step) {
      case 1:
        return 'Company Information';
      case 2:
        return 'Select Services';
      case 3:
        return 'Technical Competence & Registration';
      case 4:
        return 'Insurance';
      case 5:
        return 'Health & Safety';
      case 6:
        return 'Accidents & Safety Record';
      case 7:
        return 'Inspection, Testing & Certification';
      case 8:
        return 'Subcontractors & Service Delivery';
      default:
        return 'Step $step';
    }
  }

  static int _stepTotal(int step) {
    switch (step) {
      case 1:
        return 13;
      case 2:
        return 2;
      case 3:
        return 6;
      case 4:
        return 4;
      case 5:
        return 3;
      case 6:
        return 4;
      case 7:
        return 6;
      case 8:
        return 7;
      default:
        return 1;
    }
  }
}
