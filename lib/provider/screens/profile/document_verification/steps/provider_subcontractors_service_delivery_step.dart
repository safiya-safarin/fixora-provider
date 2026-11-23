import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../provider_verification_review_screen.dart';
import '../../../../widgets/verification_step_header.dart';
import '../../../../widgets/verification_progress_indicator.dart';

/// Step 8 of 8: Subcontractors & Service Delivery in the Provider Documents & Verification workflow.
/// Collects Q48 (Subcontractor Usage), Q49 (Competence & Checks), Q50 (Supervision),
/// Q51 (Working Hours & Emergency Response), Q52 (Quotations & Variations),
/// Q53 (Workmanship Guarantee), and Q54 (Two Comparable References).
class ProviderSubcontractorsServiceDeliveryStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderSubcontractorsServiceDeliveryStep({
    super.key,
    this.initialDraft,
  });

  @override
  State<ProviderSubcontractorsServiceDeliveryStep> createState() =>
      ProviderSubcontractorsServiceDeliveryStepState();
}

class ProviderSubcontractorsServiceDeliveryStepState
    extends State<ProviderSubcontractorsServiceDeliveryStep> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Field keys for scroll-to-error
  final _q48Key = GlobalKey();
  final _q49Key = GlobalKey();
  final _q50Key = GlobalKey();
  final _q51Key = GlobalKey();
  final _q52Key = GlobalKey();
  final _q53Key = GlobalKey();
  final _q54Key = GlobalKey();

  // ── Q48: Subcontractor Usage ──
  String _usesSubcontractors = 'Yes'; // 'Yes', 'No'
  late final TextEditingController _subcontractedServicesController;
  String? _q48Error;

  // ── Q49: Subcontractor Competence & Checks ──
  late final TextEditingController _subcontractorCompetenceController;
  bool _isSubcontractorCompetenceNA = false;
  String? _q49Error;

  // ── Q50: Responsibility & Supervision ──
  late final TextEditingController _supervisionPersonController;
  late final TextEditingController _supervisionExplanationController;
  String? _q50PersonError;
  String? _q50ExplanationError;

  // ── Q51: Working Hours & Emergency Response ──
  late final TextEditingController _normalWorkingHoursController;
  late final TextEditingController _emergencyArrangementsController;
  late final TextEditingController _emergencyResponseTimesController;
  late final TextEditingController _workingHoursAdditionalController;
  String? _q51HoursError;

  // ── Q52: Quotations, Variations and Additional Work ──
  late final TextEditingController _quotationsVariationsController;
  String? _q52Error;

  // ── Q53: Workmanship Guarantee & Complaints Procedure ──
  String _hasWorkmanshipGuarantee = 'Yes'; // 'Yes', 'No'
  late final TextEditingController _guaranteeTermsController;
  late final TextEditingController _complaintsProcedureController;
  String? _q53GuaranteeError;

  // ── Q54: References for Comparable Work (2 References) ──
  late final TextEditingController _ref1NameController;
  late final TextEditingController _ref1ContactController;
  late final TextEditingController _ref1TypeController;
  String _ref1WorkType = 'Domestic'; // 'Domestic', 'Commercial'
  late final TextEditingController _ref1DescController;
  String? _ref1Error;

  late final TextEditingController _ref2NameController;
  late final TextEditingController _ref2ContactController;
  late final TextEditingController _ref2TypeController;
  String _ref2WorkType = 'Commercial'; // 'Domestic', 'Commercial'
  late final TextEditingController _ref2DescController;
  String? _ref2Error;

  // Central Draft & Auto-Save
  ProviderVerificationDraft? _currentDraft;
  Timer? _autoSaveDebounce;

  @override
  void initState() {
    super.initState();
    _subcontractedServicesController = TextEditingController();
    _subcontractorCompetenceController = TextEditingController();
    _supervisionPersonController = TextEditingController();
    _supervisionExplanationController = TextEditingController();
    _normalWorkingHoursController = TextEditingController();
    _emergencyArrangementsController = TextEditingController();
    _emergencyResponseTimesController = TextEditingController();
    _workingHoursAdditionalController = TextEditingController();
    _quotationsVariationsController = TextEditingController();
    _guaranteeTermsController = TextEditingController();
    _complaintsProcedureController = TextEditingController();

    _ref1NameController = TextEditingController();
    _ref1ContactController = TextEditingController();
    _ref1TypeController = TextEditingController();
    _ref1DescController = TextEditingController();

    _ref2NameController = TextEditingController();
    _ref2ContactController = TextEditingController();
    _ref2TypeController = TextEditingController();
    _ref2DescController = TextEditingController();

    _loadInitialDraft();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();
    _subcontractedServicesController.dispose();
    _subcontractorCompetenceController.dispose();
    _supervisionPersonController.dispose();
    _supervisionExplanationController.dispose();
    _normalWorkingHoursController.dispose();
    _emergencyArrangementsController.dispose();
    _emergencyResponseTimesController.dispose();
    _workingHoursAdditionalController.dispose();
    _quotationsVariationsController.dispose();
    _guaranteeTermsController.dispose();
    _complaintsProcedureController.dispose();

    _ref1NameController.dispose();
    _ref1ContactController.dispose();
    _ref1TypeController.dispose();
    _ref1DescController.dispose();

    _ref2NameController.dispose();
    _ref2ContactController.dispose();
    _ref2TypeController.dispose();
    _ref2DescController.dispose();

    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialDraft() async {
    ProviderVerificationDraft? draft = widget.initialDraft;
    if (draft == null) {
      final jsonMap =
          await SharedPreferencesHelper.getProviderVerificationDraft();
      if (jsonMap != null) {
        draft = ProviderVerificationDraft.fromJson(jsonMap);
      }
    }

    if (draft != null) {
      _currentDraft = draft;
      setState(() {
        _usesSubcontractors = draft!.usesSubcontractors.isNotEmpty
            ? draft.usesSubcontractors
            : 'Yes';
        _subcontractedServicesController.text =
            draft.subcontractedServicesDescription;

        _subcontractorCompetenceController.text =
            draft.subcontractorCompetenceProcess;
        _isSubcontractorCompetenceNA = draft.isSubcontractorCompetenceNA;

        _supervisionPersonController.text =
            draft.supervisionResponsiblePerson;
        _supervisionExplanationController.text =
            draft.supervisionQualityExplanation;

        _normalWorkingHoursController.text = draft.normalWorkingHours;
        _emergencyArrangementsController.text =
            draft.emergencyResponseArrangements;
        _emergencyResponseTimesController.text = draft.emergencyResponseTimes;
        _workingHoursAdditionalController.text =
            draft.workingHoursAdditionalExplanation;

        _quotationsVariationsController.text =
            draft.quotationsVariationsProcess;

        _hasWorkmanshipGuarantee = draft.hasWorkmanshipGuarantee.isNotEmpty
            ? draft.hasWorkmanshipGuarantee
            : 'Yes';
        _guaranteeTermsController.text = draft.guaranteeTermsDuration;
        _complaintsProcedureController.text = draft.complaintsProcedure;

        // References
        _ref1NameController.text = draft.firstReference.contactName;
        _ref1ContactController.text = draft.firstReference.contactDetails;
        _ref1TypeController.text = draft.firstReference.typeOfWork;
        _ref1WorkType = draft.firstReference.workType.isNotEmpty
            ? draft.firstReference.workType
            : 'Domestic';
        _ref1DescController.text = draft.firstReference.briefDescription;

        _ref2NameController.text = draft.secondReference.contactName;
        _ref2ContactController.text = draft.secondReference.contactDetails;
        _ref2TypeController.text = draft.secondReference.typeOfWork;
        _ref2WorkType = draft.secondReference.workType.isNotEmpty
            ? draft.secondReference.workType
            : 'Commercial';
        _ref2DescController.text = draft.secondReference.briefDescription;
      });
    }
  }

  void _triggerAutoSave() {
    _autoSaveDebounce?.cancel();
    _autoSaveDebounce = Timer(const Duration(milliseconds: 600), () async {
      final draft = _buildCurrentDraft();
      _currentDraft = draft;
      await SharedPreferencesHelper.saveProviderVerificationDraft(
          draft.toJson());
    });
  }

  ProviderVerificationDraft _buildCurrentDraft({int step = 8}) {
    final base = _currentDraft ?? ProviderVerificationDraft.empty();

    final ref1 = ProviderWorkReference(
      contactName: _ref1NameController.text.trim(),
      contactDetails: _ref1ContactController.text.trim(),
      typeOfWork: _ref1TypeController.text.trim(),
      workType: _ref1WorkType,
      briefDescription: _ref1DescController.text.trim(),
    );

    final ref2 = ProviderWorkReference(
      contactName: _ref2NameController.text.trim(),
      contactDetails: _ref2ContactController.text.trim(),
      typeOfWork: _ref2TypeController.text.trim(),
      workType: _ref2WorkType,
      briefDescription: _ref2DescController.text.trim(),
    );

    return base.copyWith(
      usesSubcontractors: _usesSubcontractors,
      subcontractedServicesDescription:
          _subcontractedServicesController.text.trim(),
      subcontractorCompetenceProcess:
          _subcontractorCompetenceController.text.trim(),
      isSubcontractorCompetenceNA: _isSubcontractorCompetenceNA,
      supervisionResponsiblePerson:
          _supervisionPersonController.text.trim(),
      supervisionQualityExplanation:
          _supervisionExplanationController.text.trim(),
      normalWorkingHours: _normalWorkingHoursController.text.trim(),
      emergencyResponseArrangements:
          _emergencyArrangementsController.text.trim(),
      emergencyResponseTimes:
          _emergencyResponseTimesController.text.trim(),
      workingHoursAdditionalExplanation:
          _workingHoursAdditionalController.text.trim(),
      quotationsVariationsProcess:
          _quotationsVariationsController.text.trim(),
      hasWorkmanshipGuarantee: _hasWorkmanshipGuarantee,
      guaranteeTermsDuration: _guaranteeTermsController.text.trim(),
      complaintsProcedure: _complaintsProcedureController.text.trim(),
      firstReference: ref1,
      secondReference: ref2,
      currentStep: step,
      lastSaved: DateTime.now(),
    );
  }

  /// Exposed for testing draft inspection
  ProviderVerificationDraft buildCurrentDraftForTesting() => _buildCurrentDraft();

  void _scrollToKey(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = key.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _handleSaveAsDraft() async {
    final draft = _buildCurrentDraft();
    _currentDraft = draft;
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Verification draft saved locally.',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _handleReviewAndContinue() async {
    bool hasErrors = false;
    GlobalKey? firstErrorKey;

    setState(() {
      _q48Error = null;
      _q49Error = null;
      _q50PersonError = null;
      _q50ExplanationError = null;
      _q51HoursError = null;
      _q52Error = null;
      _q53GuaranteeError = null;
      _ref1Error = null;
      _ref2Error = null;

      // Q48 validation
      if (_usesSubcontractors == 'Yes' &&
          _subcontractedServicesController.text.trim().isEmpty) {
        _q48Error = 'Please specify subcontracted services or select No.';
        hasErrors = true;
        firstErrorKey ??= _q48Key;
      }

      // Q49 validation
      if (!_isSubcontractorCompetenceNA &&
          _subcontractorCompetenceController.text.trim().isEmpty) {
        _q49Error = 'Please explain verification process or check Not applicable.';
        hasErrors = true;
        firstErrorKey ??= _q49Key;
      }

      // Q50 validation
      if (_supervisionPersonController.text.trim().isEmpty) {
        _q50PersonError = "Please enter responsible person's name or role.";
        hasErrors = true;
        firstErrorKey ??= _q50Key;
      }

      // Q51 validation
      if (_normalWorkingHoursController.text.trim().isEmpty) {
        _q51HoursError = 'Please enter normal working hours.';
        hasErrors = true;
        firstErrorKey ??= _q51Key;
      }

      // Q52 validation
      if (_quotationsVariationsController.text.trim().isEmpty) {
        _q52Error = 'Please describe your approval workflow.';
        hasErrors = true;
        firstErrorKey ??= _q52Key;
      }

      // Q53 validation
      if (_hasWorkmanshipGuarantee == 'Yes' &&
          _guaranteeTermsController.text.trim().isEmpty) {
        _q53GuaranteeError = 'Please describe guarantee terms and duration.';
        hasErrors = true;
        firstErrorKey ??= _q53Key;
      }

      // Q54 validation: Reference 1 required
      if (_ref1NameController.text.trim().isEmpty ||
          _ref1ContactController.text.trim().isEmpty) {
        _ref1Error = 'Please enter contact name and details for first reference.';
        hasErrors = true;
        firstErrorKey ??= _q54Key;
      }

      // Q54 validation: Reference 2 required
      if (_ref2NameController.text.trim().isEmpty ||
          _ref2ContactController.text.trim().isEmpty) {
        _ref2Error = 'Please enter contact name and details for second reference.';
        hasErrors = true;
        firstErrorKey ??= _q54Key;
      }
    });

    if (hasErrors) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please complete all required fields.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      if (firstErrorKey != null) {
        _scrollToKey(firstErrorKey!);
      }
      return;
    }

    final draft = _buildCurrentDraft(step: 8);
    _currentDraft = draft;
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderVerificationReviewScreen(initialDraft: draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3), // Pale green page background
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with back arrow and STEP 8 OF 8 pill badge
                      VerificationStepHeader(
                        currentStep: 8,
                        totalSteps: 8,
                        title: 'Subcontractors & Service Delivery',
                        subtitle:
                            'Tell us how you deliver work, manage subcontractors and support customers.',
                        showStepPill: true,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 16),

                      // Solid 100% completed progress bar
                      const VerificationProgressIndicator(
                        currentStep: 8,
                        totalSteps: 8,
                      ),
                      const SizedBox(height: 20),

                      // ── SECTION A: Q48 SUBCONTRACTOR USAGE ──
                      _buildQ48Section(),
                      const SizedBox(height: 20),

                      // ── SECTION B: Q49 SUBCONTRACTOR COMPETENCE & CHECKS ──
                      _buildQ49Section(),
                      const SizedBox(height: 20),

                      // ── SECTION C: Q50 RESPONSIBILITY & SUPERVISION ──
                      _buildQ50Section(),
                      const SizedBox(height: 20),

                      // ── SECTION D: Q51 WORKING HOURS & EMERGENCY RESPONSE ──
                      _buildQ51Section(),
                      const SizedBox(height: 20),

                      // ── SECTION E: Q52 QUOTATIONS & VARIATIONS ──
                      _buildQ52Section(),
                      const SizedBox(height: 20),

                      // ── SECTION F: Q53 WORKMANSHIP GUARANTEE & COMPLAINTS ──
                      _buildQ53Section(),
                      const SizedBox(height: 20),

                      // ── SECTION G: Q54 REFERENCES FOR COMPARABLE WORK ──
                      _buildQ54Section(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Bottom Action Bar (Save as Draft outlined on left + Review & Continue teal on right)
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  // ── Q48 SECTION ──
  Widget _buildQ48Section() {
    return Container(
      key: _q48Key,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _q48Error != null
              ? const Color(0xFFE11D48)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q48. Do you use subcontractors for any part of your delivery?',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildRadioOption(
                  key: const Key('provider_radio_q48_yes'),
                  label: 'Yes',
                  isSelected: _usesSubcontractors == 'Yes',
                  onTap: () {
                    setState(() {
                      _usesSubcontractors = 'Yes';
                      _q48Error = null;
                      _isSubcontractorCompetenceNA = false;
                    });
                    _triggerAutoSave();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRadioOption(
                  key: const Key('provider_radio_q48_no'),
                  label: 'No',
                  isSelected: _usesSubcontractors == 'No',
                  onTap: () {
                    setState(() {
                      _usesSubcontractors = 'No';
                      _q48Error = null;
                      _isSubcontractorCompetenceNA = true;
                    });
                    _triggerAutoSave();
                  },
                ),
              ),
            ],
          ),
          if (_usesSubcontractors == 'Yes') ...[
            const SizedBox(height: 14),
            Text(
              'Which services or types of work do you subcontract?',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('provider_input_q48_services'),
              controller: _subcontractedServicesController,
              minLines: 3,
              maxLines: 6,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: const Color(0xFF0F172A),
              ),
              decoration: _fieldInputDecoration(
                hint: 'e.g. Electrical, Plumbing, Specialist Scaffolding...',
              ),
              onChanged: (_) {
                if (_q48Error != null) setState(() => _q48Error = null);
                _triggerAutoSave();
              },
            ),
          ],
          if (_q48Error != null) ...[
            const SizedBox(height: 8),
            Text(
              _q48Error!,
              style: GoogleFonts.poppins(
                color: const Color(0xFFE11D48),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Q49 SECTION ──
  Widget _buildQ49Section() {
    return Container(
      key: _q49Key,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _q49Error != null
              ? const Color(0xFFE11D48)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q49. Subcontractor Competence & Checks',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Explain how you verify competence, insurance, and professional registration for your subcontractors.',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('provider_input_q49_competence'),
            controller: _subcontractorCompetenceController,
            enabled: !_isSubcontractorCompetenceNA,
            minLines: 4,
            maxLines: 8,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: _isSubcontractorCompetenceNA
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF0F172A),
            ),
            decoration: _fieldInputDecoration(
              hint: 'Outline your verification process...',
              fillColor: _isSubcontractorCompetenceNA
                  ? const Color(0xFFF1F5F9)
                  : Colors.white,
            ),
            onChanged: (_) {
              if (_q49Error != null) setState(() => _q49Error = null);
              _triggerAutoSave();
            },
          ),
          if (_q49Error != null) ...[
            const SizedBox(height: 8),
            Text(
              _q49Error!,
              style: GoogleFonts.poppins(
                color: const Color(0xFFE11D48),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: 12),
          _buildCheckboxRow(
            key: const Key('provider_checkbox_q49_na'),
            value: _isSubcontractorCompetenceNA,
            label: 'Not applicable (we do not subcontract)',
            onChanged: (val) {
              setState(() {
                _isSubcontractorCompetenceNA = val;
                if (val) _q49Error = null;
              });
              _triggerAutoSave();
            },
          ),
        ],
      ),
    );
  }

  // ── Q50 SECTION ──
  Widget _buildQ50Section() {
    return Container(
      key: _q50Key,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: (_q50PersonError != null || _q50ExplanationError != null)
              ? const Color(0xFFE11D48)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q50. Responsibility & Supervision',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),

          _buildFieldHeader('RESPONSIBLE PERSON\'S NAME OR ROLE'),
          const SizedBox(height: 6),
          TextField(
            key: const Key('provider_input_q50_person'),
            controller: _supervisionPersonController,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'e.g. Operations Director'),
            onChanged: (_) {
              if (_q50PersonError != null) setState(() => _q50PersonError = null);
              _triggerAutoSave();
            },
          ),
          if (_q50PersonError != null) ...[
            const SizedBox(height: 6),
            Text(
              _q50PersonError!,
              style: GoogleFonts.poppins(color: const Color(0xFFE11D48), fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),

          _buildFieldHeader('SUPERVISION & QUALITY EXPLANATION'),
          const SizedBox(height: 2),
          Text(
            'Explain how you handle supervision, quality control, certification, and Building Regs compliance.',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B)),
          ),
          const SizedBox(height: 6),
          TextField(
            key: const Key('provider_input_q50_explanation'),
            controller: _supervisionExplanationController,
            minLines: 4,
            maxLines: 8,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'Explain your oversight procedures...'),
            onChanged: (_) {
              if (_q50ExplanationError != null) {
                setState(() => _q50ExplanationError = null);
              }
              _triggerAutoSave();
            },
          ),
        ],
      ),
    );
  }

  // ── Q51 SECTION ──
  Widget _buildQ51Section() {
    return Container(
      key: _q51Key,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _q51HoursError != null
              ? const Color(0xFFE11D48)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q51. Working Hours & Emergency Response',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),

          _buildFieldHeader('NORMAL WORKING HOURS'),
          const SizedBox(height: 6),
          TextField(
            key: const Key('provider_input_q51_hours'),
            controller: _normalWorkingHoursController,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'e.g. Mon-Fri, 08:00 - 17:00'),
            onChanged: (_) {
              if (_q51HoursError != null) setState(() => _q51HoursError = null);
              _triggerAutoSave();
            },
          ),
          if (_q51HoursError != null) ...[
            const SizedBox(height: 6),
            Text(
              _q51HoursError!,
              style: GoogleFonts.poppins(color: const Color(0xFFE11D48), fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),

          _buildFieldHeader('EMERGENCY RESPONSE ARRANGEMENTS'),
          const SizedBox(height: 6),
          TextField(
            key: const Key('provider_input_q51_arrangements'),
            controller: _emergencyArrangementsController,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'e.g. 24/7 Out of hours helpline'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 14),

          _buildFieldHeader('USUAL EMERGENCY RESPONSE TIMES'),
          const SizedBox(height: 6),
          TextField(
            key: const Key('provider_input_q51_response_times'),
            controller: _emergencyResponseTimesController,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'e.g. Within 4 hours'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 14),

          _buildFieldHeader('ADDITIONAL EXPLANATION'),
          const SizedBox(height: 6),
          TextField(
            key: const Key('provider_input_q51_additional'),
            controller: _workingHoursAdditionalController,
            minLines: 3,
            maxLines: 6,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'Any other details...'),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ),
    );
  }

  // ── Q52 SECTION ──
  Widget _buildQ52Section() {
    return Container(
      key: _q52Key,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _q52Error != null
              ? const Color(0xFFE11D48)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q52. Quotations, Variations and Additional Work',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Describe the process for agreeing and approving initial quotes, variations to scope, and any additional works required during the project.',
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('provider_input_q52_quotations'),
            controller: _quotationsVariationsController,
            minLines: 4,
            maxLines: 8,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'Detail your approval workflow...'),
            onChanged: (_) {
              if (_q52Error != null) setState(() => _q52Error = null);
              _triggerAutoSave();
            },
          ),
          if (_q52Error != null) ...[
            const SizedBox(height: 8),
            Text(
              _q52Error!,
              style: GoogleFonts.poppins(
                color: const Color(0xFFE11D48),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Q53 SECTION ──
  Widget _buildQ53Section() {
    return Container(
      key: _q53Key,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _q53GuaranteeError != null
              ? const Color(0xFFE11D48)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Q53. Workmanship Guarantee',
            style: GoogleFonts.poppins(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildRadioOption(
                  key: const Key('provider_radio_q53_yes'),
                  label: 'Yes',
                  isSelected: _hasWorkmanshipGuarantee == 'Yes',
                  onTap: () {
                    setState(() {
                      _hasWorkmanshipGuarantee = 'Yes';
                      _q53GuaranteeError = null;
                    });
                    _triggerAutoSave();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRadioOption(
                  key: const Key('provider_radio_q53_no'),
                  label: 'No',
                  isSelected: _hasWorkmanshipGuarantee == 'No',
                  onTap: () {
                    setState(() {
                      _hasWorkmanshipGuarantee = 'No';
                      _q53GuaranteeError = null;
                    });
                    _triggerAutoSave();
                  },
                ),
              ),
            ],
          ),
          if (_hasWorkmanshipGuarantee == 'Yes') ...[
            const SizedBox(height: 14),
            _buildFieldHeader('EXPLAIN THE GUARANTEE'),
            const SizedBox(height: 6),
            TextField(
              key: const Key('provider_input_q53_guarantee'),
              controller: _guaranteeTermsController,
              minLines: 3,
              maxLines: 6,
              style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
              decoration: _fieldInputDecoration(hint: 'Terms and duration...'),
              onChanged: (_) {
                if (_q53GuaranteeError != null) {
                  setState(() => _q53GuaranteeError = null);
                }
                _triggerAutoSave();
              },
            ),
          ],
          if (_q53GuaranteeError != null) ...[
            const SizedBox(height: 6),
            Text(
              _q53GuaranteeError!,
              style: GoogleFonts.poppins(color: const Color(0xFFE11D48), fontSize: 12),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 16),
          Text(
            'Complaints Procedure',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('provider_input_q53_complaints'),
            controller: _complaintsProcedureController,
            minLines: 4,
            maxLines: 8,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(
              hint: 'Outline your step-by-step complaints handling process...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ),
    );
  }

  // ── Q54 SECTION ──
  Widget _buildQ54Section() {
    return Column(
      key: _q54Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Q54. References for Comparable Work',
          style: GoogleFonts.poppins(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Please provide two references of work completed in the last 12 months.',
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            color: const Color(0xFF64748B),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),

        // FIRST REFERENCE CARD
        _buildReferenceCard(
          referenceNumber: 1,
          title: 'FIRST REFERENCE',
          nameController: _ref1NameController,
          contactController: _ref1ContactController,
          typeController: _ref1TypeController,
          descController: _ref1DescController,
          selectedWorkType: _ref1WorkType,
          onWorkTypeChanged: (val) {
            setState(() => _ref1WorkType = val);
            _triggerAutoSave();
          },
          nameKey: const Key('provider_input_q54_ref1_name'),
          contactKey: const Key('provider_input_q54_ref1_contact'),
          typeKey: const Key('provider_input_q54_ref1_type'),
          descKey: const Key('provider_input_q54_ref1_desc'),
          domesticKey: const Key('provider_radio_q54_ref1_domestic'),
          commercialKey: const Key('provider_radio_q54_ref1_commercial'),
          errorMessage: _ref1Error,
        ),
        const SizedBox(height: 14),

        // SECOND REFERENCE CARD
        _buildReferenceCard(
          referenceNumber: 2,
          title: 'SECOND REFERENCE',
          nameController: _ref2NameController,
          contactController: _ref2ContactController,
          typeController: _ref2TypeController,
          descController: _ref2DescController,
          selectedWorkType: _ref2WorkType,
          onWorkTypeChanged: (val) {
            setState(() => _ref2WorkType = val);
            _triggerAutoSave();
          },
          nameKey: const Key('provider_input_q54_ref2_name'),
          contactKey: const Key('provider_input_q54_ref2_contact'),
          typeKey: const Key('provider_input_q54_ref2_type'),
          descKey: const Key('provider_input_q54_ref2_desc'),
          domesticKey: const Key('provider_radio_q54_ref2_domestic'),
          commercialKey: const Key('provider_radio_q54_ref2_commercial'),
          errorMessage: _ref2Error,
        ),
      ],
    );
  }

  Widget _buildReferenceCard({
    required int referenceNumber,
    required String title,
    required TextEditingController nameController,
    required TextEditingController contactController,
    required TextEditingController typeController,
    required TextEditingController descController,
    required String selectedWorkType,
    required ValueChanged<String> onWorkTypeChanged,
    required Key nameKey,
    required Key contactKey,
    required Key typeKey,
    required Key descKey,
    required Key domesticKey,
    required Key commercialKey,
    String? errorMessage,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: errorMessage != null
              ? const Color(0xFFE11D48)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$referenceNumber ',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F766E),
                ),
              ),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F766E),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: nameKey,
            controller: nameController,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'Contact/Org Name'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 10),
          TextField(
            key: contactKey,
            controller: contactController,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'Contact Details (Phone/Email)'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 10),
          TextField(
            key: typeKey,
            controller: typeController,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'Type of Work'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildSmallRadio(
                key: domesticKey,
                label: 'Domestic',
                isSelected: selectedWorkType == 'Domestic',
                onTap: () => onWorkTypeChanged('Domestic'),
              ),
              const SizedBox(width: 24),
              _buildSmallRadio(
                key: commercialKey,
                label: 'Commercial',
                isSelected: selectedWorkType == 'Commercial',
                onTap: () => onWorkTypeChanged('Commercial'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            key: descKey,
            controller: descController,
            minLines: 3,
            maxLines: 6,
            style: GoogleFonts.poppins(fontSize: 13.5, color: const Color(0xFF0F172A)),
            decoration: _fieldInputDecoration(hint: 'Brief Description of work'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: GoogleFonts.poppins(
                color: const Color(0xFFE11D48),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── SHARED HELPERS ──
  Widget _buildFieldHeader(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF64748B),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildRadioOption({
    required Key key,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFECFDF5) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF94A3B8),
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0F766E),
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallRadio({
    required Key key,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF94A3B8),
                width: 1.5,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0F766E),
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected ? const Color(0xFF0F766E) : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxRow({
    required Key key,
    required bool value,
    required String label,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              key: key,
              value: value,
              onChanged: (val) => onChanged(val ?? false),
              activeColor: const Color(0xFF0F766E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              side: const BorderSide(color: Color(0xFF94A3B8), width: 1.3),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldInputDecoration({
    required String hint,
    Color fillColor = Colors.white,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
      ),
    );
  }

  // ── FIXED BOTTOM ACTION BAR ──
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          // Save as Draft outlined button on left
          Expanded(
            flex: 4,
            child: SizedBox(
              height: 48,
              child: OutlinedButton(
                key: const Key('provider_btn_save_draft'),
                onPressed: _handleSaveAsDraft,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Save as Draft',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Review & Continue filled teal button on right
          Expanded(
            flex: 6,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const Key('provider_btn_review_continue'),
                onPressed: _handleReviewAndContinue,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Review & Continue',
                      style: GoogleFonts.poppins(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
