import 'dart:io';

import '../api/provider_api_service.dart';
import '../models/provider_verification_draft.dart';

class ProviderVerificationRepository {
  final ProviderApiService _apiService;

  ProviderVerificationRepository({ProviderApiService? apiService})
      : _apiService = apiService ?? ProviderApiService();

  Map<String, dynamic> _unwrapMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response;
    }
    return {};
  }

  /// Fetch verification progress and status from GET /api/provider/verification.
  Future<Map<String, dynamic>> getVerificationStatus() async =>
      _unwrapMap(await _apiService.getVerificationStatus());

  /// Upload a single verification document via POST /api/provider/verification/documents.
  Future<Map<String, dynamic>> uploadDocument(
    String docType,
    String filePath,
  ) async =>
      _unwrapMap(await _apiService.uploadVerificationDocument(docType, filePath));

  /// Collects local file paths attached across [draft] and uploads them to the
  /// backend verification documents endpoint.
  Future<int> uploadDraftDocuments(ProviderVerificationDraft draft) async {
    final docs = <String, String?>{
      'core_qualifications': draft.coreQualificationsAttachment?['path']?.toString(),
      'testing_qualification': draft.testingQualificationAttachment?['path']?.toString(),
      'scheme_certificate': draft.schemeCertificateAttachment?['path']?.toString(),
      'public_liability': draft.publicLiabilityAttachment?['path']?.toString(),
      'employers_liability': draft.employersLiabilityAttachment?['path']?.toString(),
      'professional_indemnity': draft.professionalIndemnityAttachment?['path']?.toString(),
      'coverage_supporting': draft.coverageSupportingAttachment?['path']?.toString(),
      'health_safety_policy': draft.healthSafetyPolicyAttachment?['path']?.toString(),
      'rams': draft.ramsAttachment?['path']?.toString(),
      'safe_isolation': draft.safeIsolationAttachment?['path']?.toString(),
      'calibration_log': draft.calibrationLogAttachment?['path']?.toString(),
      'electrical_installation_cert':
          draft.electricalInstallationCertAttachment?['path']?.toString(),
      'minor_electrical_works':
          draft.minorElectricalWorksAttachment?['path']?.toString(),
      'eicr_reports': draft.eicrReportsAttachment?['path']?.toString(),
      'pat_testing_records': draft.patTestingRecordsAttachment?['path']?.toString(),
      'emergency_lighting_certs':
          draft.emergencyLightingCertsAttachment?['path']?.toString(),
      'building_regs_compliance':
          draft.buildingRegsComplianceAttachment?['path']?.toString(),
      'contractor_signature': draft.signatureFileReference,
    };

    for (final entry in draft.riskAssessmentAttachments.entries) {
      if (entry.value is Map) {
        docs['risk_assessment_${entry.key}'] =
            (entry.value as Map)['path']?.toString();
      }
    }

    int uploadedCount = 0;
    for (final entry in docs.entries) {
      final path = entry.value;
      if (path == null || path.trim().isEmpty) continue;
      if (!File(path).existsSync()) continue;
      await uploadDocument(entry.key, path);
      uploadedCount++;
    }
    return uploadedCount;
  }
}
