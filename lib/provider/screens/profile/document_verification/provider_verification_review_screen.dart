import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/utils/shared_preferences_helper.dart';
import '../../../models/provider_verification_draft.dart';
import '../../../repositories/provider_verification_repository.dart';
import 'steps/provider_company_information_step.dart';
import 'steps/provider_select_services_step.dart';
import 'steps/provider_technical_competence_step.dart';
import 'steps/provider_insurance_step.dart';
import 'steps/provider_health_safety_step.dart';
import 'steps/provider_accidents_safety_step.dart';
import 'steps/provider_inspection_certification_step.dart';
import 'steps/provider_subcontractors_service_delivery_step.dart';
import 'provider_contractor_declaration_screen.dart';

/// Final Review Screen for the Provider Document Verification workflow.
/// Displays a comprehensive summary of all 8 steps with section-level edit navigation.
class ProviderVerificationReviewScreen extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderVerificationReviewScreen({super.key, this.initialDraft});

  @override
  State<ProviderVerificationReviewScreen> createState() =>
      _ProviderVerificationReviewScreenState();
}

class _ProviderVerificationReviewScreenState
    extends State<ProviderVerificationReviewScreen> {
  late ProviderVerificationDraft _draft;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    if (widget.initialDraft != null) {
      _draft = widget.initialDraft!;
      setState(() => _isLoading = false);
      return;
    }

    final jsonMap = await SharedPreferencesHelper.getProviderVerificationDraft();
    if (jsonMap != null) {
      _draft = ProviderVerificationDraft.fromJson(jsonMap);
    } else {
      _draft = ProviderVerificationDraft.empty();
    }

    try {
      final token = await SharedPreferencesHelper.getToken();
      if (token != null && token.isNotEmpty) {
        final remote = await ProviderVerificationRepository().getVerificationStatus();
        if (remote.isNotEmpty && mounted) {
          final status = remote['status']?.toString() ??
              remote['verificationStatus']?.toString();
          final refId = remote['referenceId']?.toString() ??
              remote['applicationReferenceId']?.toString();
          if ((status != null && status.isNotEmpty) ||
              (refId != null && refId.isNotEmpty)) {
            _draft = _draft.copyWith(
              applicationSubmissionStatus:
                  status ?? _draft.applicationSubmissionStatus,
              applicationReferenceId: refId ?? _draft.applicationReferenceId,
            );
          }
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSubmit() async {
    final updated = _draft.copyWith(
      currentStep: 8,
      lastSaved: DateTime.now(),
    );
    _draft = updated;
    await SharedPreferencesHelper.saveProviderVerificationDraft(updated.toJson());

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderContractorDeclarationScreen(initialDraft: _draft),
      ),
    ).then((_) => _loadDraft());
  }

  void _navigateToStep(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    ).then((_) => _loadDraft());
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF4F8F3),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF0F766E)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),

                    // Step 1 Summary
                    _buildStepCard(
                      stepNumber: 1,
                      title: 'Company Information',
                      onEdit: () => _navigateToStep(
                        ProviderCompanyInformationStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow('Company Name', _draft.companyName.isEmpty ? 'Not set' : _draft.companyName),
                        _buildRow('Address', '${_draft.addressLine1}, ${_draft.city} ${_draft.postcode}'.trim()),
                        _buildRow('Contact', '${_draft.contactFullName} (${_draft.contactJobTitle})'),
                        _buildRow('Phone', _draft.contactPhone),
                        _buildRow('Email', _draft.contactEmail),
                        _buildRow('Work Type', _draft.workType),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step 2 Summary
                    _buildStepCard(
                      stepNumber: 2,
                      title: 'Selected Services',
                      onEdit: () => _navigateToStep(
                        ProviderSelectServicesStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow(
                          'Electrical Services',
                          _draft.selectedElectricalServices.isEmpty
                              ? 'None selected'
                              : _draft.selectedElectricalServices.join(', '),
                        ),
                        if (_draft.selectedOtherServices.isNotEmpty)
                          _buildRow('Other Services', _draft.selectedOtherServices.join(', ')),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step 3 Summary
                    _buildStepCard(
                      stepNumber: 3,
                      title: 'Technical Competence & Registration',
                      onEdit: () => _navigateToStep(
                        ProviderTechnicalCompetenceStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow('Responsible Person', _draft.technicalStandardsName),
                        _buildRow('BS 7671 Process', _draft.bs7671Process),
                        _buildRow('Scheme Provider', _draft.competentPersonScheme),
                        _buildRow('Scheme Reg Number', _draft.schemeRegistrationNumber),
                        _buildRow('Principal Duty Holder', _draft.supervisorFullName),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step 4 Summary
                    _buildStepCard(
                      stepNumber: 4,
                      title: 'Insurance',
                      onEdit: () => _navigateToStep(
                        ProviderInsuranceStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow('Public Liability', '${_draft.hasPublicLiability} - ${_draft.publicLiabilityInsurer}'),
                        _buildRow('Employers Liability', '${_draft.employersLiabilityStatus} - ${_draft.employersLiabilityInsurer}'),
                        _buildRow('Professional Indemnity', _draft.professionalIndemnityStatus),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step 5 Summary
                    _buildStepCard(
                      stepNumber: 5,
                      title: 'Health & Safety',
                      onEdit: () => _navigateToStep(
                        ProviderHealthSafetyStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow('Advisory Type', _draft.advisoryType),
                        _buildRow('Health & Safety Policy', _draft.hasHealthSafetyPolicy),
                        _buildRow('RAMS Uploaded', _draft.ramsAttachment != null ? 'Yes' : 'No'),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step 6 Summary
                    _buildStepCard(
                      stepNumber: 6,
                      title: 'Accidents & Safety Record',
                      onEdit: () => _navigateToStep(
                        ProviderAccidentsSafetyStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow('Accidents Reported', _draft.hasAccidentsReported),
                        _buildRow('Incident Count', '${_draft.incidents.length} recorded'),
                        _buildRow('RIDDOR Reports', _draft.hasRiddorReports),
                        _buildRow('Enforcement Actions', _draft.hasEnforcementActions),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step 7 Summary
                    _buildStepCard(
                      stepNumber: 7,
                      title: 'Inspection, Testing & Certification',
                      onEdit: () => _navigateToStep(
                        ProviderInspectionCertificationStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow(
                          'Testing Equipment',
                          _draft.isEquipmentNotApplicable ? 'N/A' : (_draft.inspectionEquipmentDetails.isEmpty ? 'Not specified' : _draft.inspectionEquipmentDetails),
                        ),
                        _buildRow('Standard Timescale', _draft.standardTimescale),
                        _buildRow(
                          'Records Retention',
                          _draft.isRecordsRetentionNotApplicable ? 'N/A' : _draft.recordsRetentionExplanation,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Step 8 Summary
                    _buildStepCard(
                      stepNumber: 8,
                      title: 'Subcontractors & Service Delivery',
                      onEdit: () => _navigateToStep(
                        ProviderSubcontractorsServiceDeliveryStep(initialDraft: _draft),
                      ),
                      children: [
                        _buildRow('Uses Subcontractors', _draft.usesSubcontractors),
                        if (_draft.usesSubcontractors == 'Yes')
                          _buildRow('Subcontracted Services', _draft.subcontractedServicesDescription),
                        _buildRow('Supervision Person', _draft.supervisionResponsiblePerson),
                        _buildRow('Workmanship Guarantee', _draft.hasWorkmanshipGuarantee),
                        _buildRow('Reference #1', '${_draft.firstReference.contactName} (${_draft.firstReference.workType})'),
                        _buildRow('Reference #2', '${_draft.secondReference.contactName} (${_draft.secondReference.workType})'),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Submit Area
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    offset: const Offset(0, -2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  key: const Key('provider_btn_review_submit'),
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Confirm & Submit Application',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                key: const Key('provider_review_back_button'),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Color(0xFF0F172A),
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'FINAL REVIEW',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F766E),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Verification Summary & Review',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Review all collected information before submitting your provider verification application.',
          style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF64748B)),
        ),
      ],
    );
  }

  Widget _buildStepCard({
    required int stepNumber,
    required String title,
    required VoidCallback onEdit,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F7F5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'STEP $stepNumber',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F766E),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              TextButton(
                key: Key('provider_btn_edit_step_$stepNumber'),
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Edit',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F766E),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: Color(0xFFF1F5F9)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

