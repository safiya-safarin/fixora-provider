import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../../../../widgets/verification_progress_indicator.dart';
import '../../../../widgets/verification_section_card.dart';
import '../../../../widgets/verification_step_header.dart';
import 'provider_accidents_safety_step.dart';

/// Step 5 of the 8-step Provider Document Verification workflow:
/// Health & Safety.
/// Features Section A (Q26 & Q27: Responsible Person / Adviser),
/// Section B (Q28: Health & Safety Policy),
/// Section C (Q29: Risk Assessment Templates),
/// Section D (Q30: Method Statements & Safe Isolation),
/// Safety Management (Q31-Q34: Review, Live Work, Training, First Aid),
/// and Section I (Q35: Health & Safety Support).
class ProviderHealthSafetyStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderHealthSafetyStep({
    super.key,
    this.initialDraft,
  });

  @override
  State<ProviderHealthSafetyStep> createState() =>
      ProviderHealthSafetyStepState();
}

class ProviderHealthSafetyStepState extends State<ProviderHealthSafetyStep> {
  final _formKey = GlobalKey<FormState>();

  // ── SECTION A: RESPONSIBLE PERSON / ADVISER (Q26 & Q27) ──
  String _advisoryType = 'Internal'; // 'Internal', 'External', 'None'
  late final TextEditingController _adviserFullNameController;
  late final TextEditingController _adviserPositionController;
  late final TextEditingController _adviserContactController;
  late final TextEditingController _adviserQualificationsController;
  late final TextEditingController _adviserExpController;

  // ── SECTION B: HEALTH & SAFETY POLICY (Q28) ──
  String _hasHealthSafetyPolicy = 'Yes'; // 'Yes', 'No', 'N/A'
  Map<String, dynamic>? _policyAttachment;

  // ── SECTION C: RISK ASSESSMENT TEMPLATES (Q29) ──
  static const List<Map<String, String>> _kRiskAssessmentCategories = [
    {
      'id': 'electrical_testing',
      'title': 'Electrical installation, maintenance and testing',
    },
    {
      'id': 'safe_isolation',
      'title': 'Safe isolation and prevention of re-energisation',
    },
    {
      'id': 'live_electrical_work',
      'title': 'Work near live electrical equipment',
    },
    {
      'id': 'work_at_height',
      'title': 'Work at height',
    },
    {
      'id': 'asbestos',
      'title': 'Asbestos and concealed building materials',
    },
    {
      'id': 'drilling_hazardous',
      'title': 'Drilling, dust and hazardous substances',
    },
    {
      'id': 'manual_handling',
      'title': 'Manual handling',
    },
    {
      'id': 'lone_working',
      'title': 'Lone working',
    },
    {
      'id': 'occupied_premises',
      'title': 'Work in occupied premises',
    },
    {
      'id': 'vulnerable_people',
      'title': 'Work around vulnerable people',
    },
  ];

  final Set<String> _selectedRiskAssessmentCategories = {};
  final Map<String, Map<String, dynamic>> _riskAssessmentAttachments = {};

  // ── SECTION D: METHOD STATEMENTS & SAFE ISOLATION (Q30) ──
  Map<String, dynamic>? _ramsAttachment;
  Map<String, dynamic>? _safeIsolationAttachment;

  // ── SAFETY MANAGEMENT (Q31–Q34) ──
  late final TextEditingController _q31ReviewProcessController;
  late final TextEditingController _q32LiveWorkControlsController;
  late final TextEditingController _q33TrainingSupervisionController;
  late final TextEditingController _q34FirstAidEmergencyController;

  // ── SECTION I: HEALTH & SAFETY SUPPORT (Q35) ──
  String _healthSafetySupportStatus = 'Discuss'; // 'Yes', 'Discuss', 'No'
  static const List<Map<String, String>> _kSupportAreas = [
    {
      'id': 'risk_assessments_method_statements',
      'title': 'Risk assessments and method statements',
    },
    {
      'id': 'policies_procedures',
      'title': 'Health and safety policies and procedures',
    },
    {
      'id': 'site_inspections_audits',
      'title': 'Site inspections and audits',
    },
    {
      'id': 'training_toolbox_talks',
      'title': 'Training and toolbox talks',
    },
    {
      'id': 'accident_investigation',
      'title': 'Accident investigation and reporting',
    },
    {
      'id': 'competent_advice',
      'title': 'Competent health and safety advice',
    },
    {
      'id': 'other',
      'title': 'Other — please specify',
    },
  ];

  final Set<String> _selectedSupportAreas = {};
  late final TextEditingController _otherSupportController;

  // Central Draft & Auto-Save
  ProviderVerificationDraft? _currentDraft;
  Timer? _autoSaveDebounce;

  @override
  void initState() {
    super.initState();
    _initControllers();
    _loadInitialDraft();
  }

  void _initControllers() {
    _adviserFullNameController = TextEditingController();
    _adviserPositionController = TextEditingController();
    _adviserContactController = TextEditingController();
    _adviserQualificationsController = TextEditingController();
    _adviserExpController = TextEditingController();

    _q31ReviewProcessController = TextEditingController();
    _q32LiveWorkControlsController = TextEditingController();
    _q33TrainingSupervisionController = TextEditingController();
    _q34FirstAidEmergencyController = TextEditingController();

    _otherSupportController = TextEditingController();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();

    _adviserFullNameController.dispose();
    _adviserPositionController.dispose();
    _adviserContactController.dispose();
    _adviserQualificationsController.dispose();
    _adviserExpController.dispose();

    _q31ReviewProcessController.dispose();
    _q32LiveWorkControlsController.dispose();
    _q33TrainingSupervisionController.dispose();
    _q34FirstAidEmergencyController.dispose();

    _otherSupportController.dispose();

    super.dispose();
  }

  Future<void> _loadInitialDraft() async {
    ProviderVerificationDraft? draft = widget.initialDraft;

    if (draft == null) {
      try {
        final savedDraftMap =
            await SharedPreferencesHelper.getProviderVerificationDraft();
        if (savedDraftMap != null && savedDraftMap.isNotEmpty) {
          draft = ProviderVerificationDraft.fromJson(savedDraftMap);
        }
      } catch (_) {}
    }

    draft ??= ProviderVerificationDraft.empty();
    _currentDraft = draft;

    if (mounted) {
      setState(() {
        _advisoryType = draft!.advisoryType.isNotEmpty
            ? draft.advisoryType
            : 'Internal';
        _adviserFullNameController.text = draft.adviserFullName;
        _adviserPositionController.text = draft.adviserPosition;
        _adviserContactController.text = draft.adviserContactNumber;
        _adviserQualificationsController.text = draft.adviserQualifications;
        _adviserExpController.text = draft.adviserYearsOfExperience;

        _hasHealthSafetyPolicy = draft.hasHealthSafetyPolicy.isNotEmpty
            ? draft.hasHealthSafetyPolicy
            : 'Yes';
        _policyAttachment = draft.healthSafetyPolicyAttachment;

        _selectedRiskAssessmentCategories.clear();
        if (draft.selectedRiskAssessmentCategories.isNotEmpty) {
          _selectedRiskAssessmentCategories
              .addAll(draft.selectedRiskAssessmentCategories);
        } else {
          // Pre-populate reference screenshot defaults: items 1, 2, 4, 5, 7
          _selectedRiskAssessmentCategories.addAll([
            'electrical_testing',
            'safe_isolation',
            'work_at_height',
            'asbestos',
            'manual_handling',
          ]);
        }

        _riskAssessmentAttachments.clear();
        if (draft.riskAssessmentAttachments.isNotEmpty) {
          draft.riskAssessmentAttachments.forEach((key, val) {
            if (val is Map<String, dynamic>) {
              _riskAssessmentAttachments[key] = val;
            }
          });
        } else {
          // Pre-seed mock attachments matching screenshot 2 for pre-selected rows
          for (final cat in [
            'electrical_testing',
            'safe_isolation',
            'work_at_height',
            'asbestos',
            'manual_handling'
          ]) {
            _riskAssessmentAttachments[cat] = {
              'name': 'RA_${cat}_Template.pdf',
              'sizeInBytes': 1024 * 512,
              'path': '/mock/RA_${cat}_Template.pdf',
            };
          }
        }

        _ramsAttachment = draft.ramsAttachment;
        _safeIsolationAttachment = draft.safeIsolationAttachment;

        _q31ReviewProcessController.text = draft.riskAssessmentReviewProcess;
        _q32LiveWorkControlsController.text = draft.liveElectricalWorkControls;
        _q33TrainingSupervisionController.text =
            draft.trainingSupervisionProcess;
        _q34FirstAidEmergencyController.text =
            draft.firstAidEmergencyArrangements;

        _healthSafetySupportStatus =
            draft.healthSafetySupportStatus.isNotEmpty
                ? draft.healthSafetySupportStatus
                : 'Discuss';

        _selectedSupportAreas.clear();
        if (draft.selectedSupportAreas.isNotEmpty) {
          _selectedSupportAreas.addAll(draft.selectedSupportAreas);
        } else {
          // Pre-populate reference screenshot 4/5 defaults: items 1 and 3
          _selectedSupportAreas.addAll([
            'risk_assessments_method_statements',
            'site_inspections_audits',
          ]);
        }

        _otherSupportController.text = draft.otherSupportSpecification;
      });
    }
  }

  ProviderVerificationDraft _buildCurrentDraft({int step = 5}) {
    final base = _currentDraft ?? ProviderVerificationDraft.empty();

    return base.copyWith(
      advisoryType: _advisoryType,
      adviserFullName: _adviserFullNameController.text.trim(),
      adviserPosition: _adviserPositionController.text.trim(),
      adviserContactNumber: _adviserContactController.text.trim(),
      adviserQualifications: _adviserQualificationsController.text.trim(),
      adviserYearsOfExperience: _adviserExpController.text.trim(),
      hasHealthSafetyPolicy: _hasHealthSafetyPolicy,
      healthSafetyPolicyAttachment: _policyAttachment,
      selectedRiskAssessmentCategories:
          _selectedRiskAssessmentCategories.toList(),
      riskAssessmentAttachments: _riskAssessmentAttachments,
      ramsAttachment: _ramsAttachment,
      safeIsolationAttachment: _safeIsolationAttachment,
      riskAssessmentReviewProcess: _q31ReviewProcessController.text.trim(),
      liveElectricalWorkControls: _q32LiveWorkControlsController.text.trim(),
      trainingSupervisionProcess: _q33TrainingSupervisionController.text.trim(),
      firstAidEmergencyArrangements:
          _q34FirstAidEmergencyController.text.trim(),
      healthSafetySupportStatus: _healthSafetySupportStatus,
      selectedSupportAreas: _selectedSupportAreas.toList(),
      otherSupportSpecification: _otherSupportController.text.trim(),
      currentStep: step,
      lastSaved: DateTime.now(),
    );
  }

  void _triggerAutoSave() {
    _autoSaveDebounce?.cancel();
    _autoSaveDebounce = Timer(const Duration(milliseconds: 600), () async {
      final draft = _buildCurrentDraft();
      _currentDraft = draft;
      await SharedPreferencesHelper.saveProviderVerificationDraft(
        draft.toJson(),
      );
    });
  }

  // Document Picker Helper
  Future<void> _pickDocument({
    required Function(Map<String, dynamic> metadata) onSelected,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'doc', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        if (file.size > 10 * 1024 * 1024) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'File size exceeds 10 MB limit.',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
              backgroundColor: const Color(0xFFE11D48),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          return;
        }

        final ext = file.extension?.toLowerCase() ?? '';
        if (!['pdf', 'docx', 'doc', 'jpg', 'jpeg', 'png'].contains(ext)) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unsupported format. Please select PDF or DOCX.',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
              backgroundColor: const Color(0xFFE11D48),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
          return;
        }

        final metadata = {
          'name': file.name,
          'sizeInBytes': file.size,
          'path': file.path,
        };

        setState(() {
          onSelected(metadata);
        });
        _triggerAutoSave();
      }
    } catch (_) {}
  }

  // Programmatic testing hook
  void setAttachmentForTesting({
    required String target,
    required dynamic metadata,
    String? categoryId,
  }) {
    setState(() {
      if (target == 'policy') {
        _policyAttachment = metadata as Map<String, dynamic>?;
      } else if (target == 'rams') {
        _ramsAttachment = metadata as Map<String, dynamic>?;
      } else if (target == 'safe_isolation') {
        _safeIsolationAttachment = metadata as Map<String, dynamic>?;
      } else if (target == 'risk_assessment' && categoryId != null) {
        if (metadata == null) {
          _riskAssessmentAttachments.remove(categoryId);
        } else {
          _riskAssessmentAttachments[categoryId] =
              metadata as Map<String, dynamic>;
        }
      }
    });
    _triggerAutoSave();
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

  Future<void> _handleSaveAndContinue() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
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
      return;
    }

    final draft = _buildCurrentDraft(step: 6);
    _currentDraft = draft;
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderAccidentsSafetyStep(initialDraft: draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3), // Pale mint page background
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with back arrow and STEP 5 OF 8 pill badge
                      VerificationStepHeader(
                        currentStep: 5,
                        totalSteps: 8,
                        title: 'Health & Safety',
                        subtitle:
                            'Tell us how your company manages health and safety.',
                        showStepPill: true,
                        showStepTextBelowTitle: false,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 14),

                      // Progress Indicator (Step 5 of 8)
                      const VerificationProgressIndicator(
                        currentStep: 5,
                        totalSteps: 8,
                      ),
                      const SizedBox(height: 20),

                      // ── SECTION A: RESPONSIBLE PERSON / ADVISER (Q26 & Q27) ──
                      _buildSectionACard(),
                      const SizedBox(height: 20),

                      // ── SECTION B: HEALTH & SAFETY POLICY (Q28) ──
                      _buildSectionBCard(),
                      const SizedBox(height: 20),

                      // ── SECTION C: RISK ASSESSMENT TEMPLATES (Q29) ──
                      _buildSectionCCard(),
                      const SizedBox(height: 20),

                      // ── SECTION D: METHOD STATEMENTS & SAFE ISOLATION (Q30) ──
                      _buildSectionDCard(),
                      const SizedBox(height: 20),

                      // ── SAFETY MANAGEMENT (Q31–Q34) ──
                      _buildSafetyManagementCard(),
                      const SizedBox(height: 20),

                      // ── SECTION I: HEALTH & SAFETY SUPPORT (Q35) ──
                      _buildSectionICard(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Bottom Action Bar (Stacked buttons matching screenshot 5)
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  // ── SECTION A: RESPONSIBLE PERSON / ADVISER (Q26 & Q27) ──
  Widget _buildSectionACard() {
    final showDetails = _advisoryType != 'None';

    return VerificationSectionCard(
      cardKey: const Key('provider_card_responsible_person'),
      title: 'Q26 & Q27  Responsible Person / Adviser',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ADVISORY TYPE',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          _buildAdvisoryTypeSelector(),
          if (showDetails) ...[
            const SizedBox(height: 16),
            _buildFieldLabel('Full Name'),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('provider_input_adviser_full_name'),
              controller: _adviserFullNameController,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF0F172A),
              ),
              decoration: _inputDecoration(hintText: 'e.g. John Smith'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (showDetails && (val == null || val.trim().isEmpty)) {
                  return 'Full name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildFieldLabel('Position / Job Title'),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('provider_input_adviser_position'),
              controller: _adviserPositionController,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF0F172A),
              ),
              decoration: _inputDecoration(hintText: 'e.g. Director'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (showDetails && (val == null || val.trim().isEmpty)) {
                  return 'Position is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildFieldLabel('Contact Number'),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('provider_input_adviser_contact'),
              controller: _adviserContactController,
              keyboardType: TextInputType.phone,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF0F172A),
              ),
              decoration: _inputDecoration(hintText: '+44 0000 000000'),
              onChanged: (_) => _triggerAutoSave(),
            ),
            const SizedBox(height: 12),
            _buildFieldLabel('Qualifications'),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('provider_input_adviser_qualifications'),
              controller: _adviserQualificationsController,
              maxLines: 3,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF0F172A),
              ),
              decoration: _inputDecoration(
                hintText: 'List key certifications (e.g. NEBOSH)',
              ),
              onChanged: (_) => _triggerAutoSave(),
            ),
            const SizedBox(height: 12),
            _buildFieldLabel('Years of Experience'),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('provider_input_adviser_experience'),
              controller: _adviserExpController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF0F172A),
              ),
              decoration: _inputDecoration(hintText: '0'),
              onChanged: (_) => _triggerAutoSave(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdvisoryTypeSelector() {
    final options = ['Internal', 'External', 'None'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = _advisoryType == opt;
          final slug = opt.toLowerCase();

          return Expanded(
            child: GestureDetector(
              key: Key('provider_advisory_$slug'),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() => _advisoryType = opt);
                _triggerAutoSave();
              },
              child: Container(
                height: 38,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  opt,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF0F766E)
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── SECTION B: HEALTH & SAFETY POLICY (Q28) ──
  Widget _buildSectionBCard() {
    final showUpload = _hasHealthSafetyPolicy == 'Yes';

    return VerificationSectionCard(
      cardKey: const Key('provider_card_health_safety_policy'),
      title: 'Q28  Do you have a written Health & Safety Policy?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSegmentedControl(
            options: const ['Yes', 'No', 'N/A'],
            selected: _hasHealthSafetyPolicy,
            onChanged: (val) {
              setState(() => _hasHealthSafetyPolicy = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_policy',
          ),
          if (showUpload) ...[
            const SizedBox(height: 14),
            _buildDashedUploadBox(
              key: const Key('provider_upload_policy_doc'),
              title: 'Upload Policy Document',
              subtitle: 'PDF or DOCX (max 10MB)',
              attachment: _policyAttachment,
              attachmentKey: const Key('provider_card_policy_attached_file'),
              removeKey: const Key('provider_btn_remove_policy_doc'),
              onTap: () {
                _pickDocument(onSelected: (meta) => _policyAttachment = meta);
              },
              onRemove: () {
                setState(() => _policyAttachment = null);
                _triggerAutoSave();
              },
            ),
          ],
        ],
      ),
    );
  }

  // ── SECTION C: RISK ASSESSMENT TEMPLATES (Q29) ──
  Widget _buildSectionCCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_risk_assessments'),
      title: 'Q29  Risk Assessment Templates',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select all that apply and upload current examples.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),
          ..._kRiskAssessmentCategories.map((cat) {
            final id = cat['id']!;
            final title = cat['title']!;
            final isChecked = _selectedRiskAssessmentCategories.contains(id);
            final attachment = _riskAssessmentAttachments[id];

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildRiskAssessmentRow(
                id: id,
                title: title,
                isChecked: isChecked,
                attachment: attachment,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildRiskAssessmentRow({
    required String id,
    required String title,
    required bool isChecked,
    required Map<String, dynamic>? attachment,
  }) {
    return Container(
      key: Key('provider_ra_item_$id'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isChecked ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Checkbox
          GestureDetector(
            key: Key('provider_ra_checkbox_$id'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                if (isChecked) {
                  _selectedRiskAssessmentCategories.remove(id);
                } else {
                  _selectedRiskAssessmentCategories.add(id);
                }
              });
              _triggerAutoSave();
            },
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isChecked ? const Color(0xFF0F766E) : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isChecked
                      ? const Color(0xFF0F766E)
                      : const Color(0xFFCBD5E1),
                  width: 1.5,
                ),
              ),
              child: isChecked
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),

          // Label
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  if (isChecked) {
                    _selectedRiskAssessmentCategories.remove(id);
                  } else {
                    _selectedRiskAssessmentCategories.add(id);
                  }
                });
                _triggerAutoSave();
              },
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                  height: 1.3,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Action button (Paperclip if attached, or '+' if not)
          GestureDetector(
            key: Key('provider_ra_action_$id'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (attachment != null) {
                // If attached, tapping allows remove/replace
                _showAttachmentActionSheet(
                  title: title,
                  attachmentName: attachment['name']?.toString() ?? '',
                  onReplace: () {
                    _pickDocument(
                      onSelected: (meta) {
                        _riskAssessmentAttachments[id] = meta;
                      },
                    );
                  },
                  onRemove: () {
                    setState(() {
                      _riskAssessmentAttachments.remove(id);
                    });
                    _triggerAutoSave();
                  },
                );
              } else {
                // Pick document
                _pickDocument(
                  onSelected: (meta) {
                    _riskAssessmentAttachments[id] = meta;
                    _selectedRiskAssessmentCategories.add(id);
                  },
                );
              }
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: attachment != null
                    ? const Color(0xFFE6F7F5)
                    : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: attachment != null
                      ? const Color(0xFF0F766E)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Icon(
                attachment != null
                    ? Icons.attach_file_rounded
                    : Icons.add_rounded,
                size: 18,
                color: attachment != null
                    ? const Color(0xFF0F766E)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentActionSheet({
    required String title,
    required String attachmentName,
    required VoidCallback onReplace,
    required VoidCallback onRemove,
  }) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  attachmentName,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.file_upload_outlined,
                      color: Color(0xFF0F766E)),
                  title: Text('Replace Document',
                      style: GoogleFonts.poppins(fontSize: 13)),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onReplace();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline,
                      color: Color(0xFFE11D48)),
                  title: Text('Remove Document',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: const Color(0xFFE11D48))),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    onRemove();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── SECTION D: METHOD STATEMENTS & SAFE ISOLATION (Q30) ──
  Widget _buildSectionDCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_method_statements'),
      title: 'Q30  Method Statements & Safe Isolation',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sub-card 1: METHOD STATEMENTS (RAMS)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'METHOD STATEMENTS (RAMS)',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF475569),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                if (_ramsAttachment != null)
                  _buildUploadedFileRow(
                    cardKey: const Key('provider_card_rams_attached'),
                    removeKey: const Key('provider_btn_remove_rams'),
                    name: _ramsAttachment!['name']?.toString() ??
                        'RAMS_Document.pdf',
                    onRemove: () {
                      setState(() => _ramsAttachment = null);
                      _triggerAutoSave();
                    },
                  )
                else
                  _buildUploadButton(
                    buttonKey: const Key('provider_btn_upload_rams'),
                    label: '+ Upload RAMS Document',
                    onTap: () {
                      _pickDocument(onSelected: (meta) => _ramsAttachment = meta);
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Sub-card 2: SAFE ISOLATION PROCEDURE
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SAFE ISOLATION PROCEDURE',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF475569),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                if (_safeIsolationAttachment != null)
                  _buildUploadedFileRow(
                    cardKey: const Key('provider_card_safe_isolation_attached'),
                    removeKey:
                        const Key('provider_btn_remove_safe_isolation'),
                    name: _safeIsolationAttachment!['name']?.toString() ??
                        'Safe_Isolation_Procedure.pdf',
                    onRemove: () {
                      setState(() => _safeIsolationAttachment = null);
                      _triggerAutoSave();
                    },
                  )
                else
                  _buildUploadButton(
                    buttonKey: const Key('provider_btn_upload_safe_isolation'),
                    label: '+ Upload Procedure',
                    onTap: () {
                      _pickDocument(
                        onSelected: (meta) => _safeIsolationAttachment = meta,
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadButton({
    required Key buttonKey,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: buttonKey,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0F766E),
          ),
        ),
      ),
    );
  }

  Widget _buildUploadedFileRow({
    required Key cardKey,
    required Key removeKey,
    required String name,
    required VoidCallback onRemove,
  }) {
    return Container(
      key: cardKey,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.description_outlined,
            color: Color(0xFF0F766E),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
          GestureDetector(
            key: removeKey,
            onTap: onRemove,
            child: const Icon(
              Icons.close_rounded,
              color: Color(0xFF64748B),
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  // ── SAFETY MANAGEMENT (Q31–Q34) ──
  Widget _buildSafetyManagementCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_safety_management'),
      title: 'Safety Management',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Q31. Reviewing Risk Assessments
          _buildQuestionTitle('Q31  Reviewing Risk Assessments'),
          const SizedBox(height: 4),
          _buildQuestionSubtitle(
            'Describe your process for regular reviews of risk assessments.',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_q31_review'),
            controller: _q31ReviewProcessController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText:
                  'e.g. Reviewed annually or following a change in regulations...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 18),

          // Q32. Control of Live Electrical Work
          _buildQuestionTitle('Q32  Control of Live Electrical Work'),
          const SizedBox(height: 4),
          _buildQuestionSubtitle(
            'What controls are in place for unavoidable live electrical work?',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_q32_live_work'),
            controller: _q32LiveWorkControlsController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: 'Detail your permit-to-work systems and equipment...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 18),

          // Q33. Training & Supervision
          _buildQuestionTitle('Q33  Training & Supervision'),
          const SizedBox(height: 4),
          _buildQuestionSubtitle(
            'How do you ensure employees are competent and supervised?',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_q33_training'),
            controller: _q33TrainingSupervisionController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText:
                  'Describe induction, toolbox talks, and supervision ratios...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 18),

          // Q34. First Aid & Emergencies
          _buildQuestionTitle('Q34  First Aid & Emergencies'),
          const SizedBox(height: 4),
          _buildQuestionSubtitle(
            'Describe your first aid provision and emergency procedures.',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_q34_first_aid'),
            controller: _q34FirstAidEmergencyController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: 'Arrangements for sites and vehicles...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ),
    );
  }

  // ── SECTION I: HEALTH & SAFETY SUPPORT (Q35) ──
  Widget _buildSectionICard() {
    final showAreas = _healthSafetySupportStatus != 'No';

    return VerificationSectionCard(
      cardKey: const Key('provider_card_hs_support'),
      title: 'Q35  Do you require any Health & Safety support?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSegmentedControl(
            options: const ['Yes', 'Discuss', 'No'],
            selected: _healthSafetySupportStatus,
            onChanged: (val) {
              setState(() => _healthSafetySupportStatus = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_support',
          ),
          if (showAreas) ...[
            const SizedBox(height: 16),
            Text(
              'AREAS OF INTEREST',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF64748B),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 10),
            ..._kSupportAreas.map((area) {
              final id = area['id']!;
              final title = area['title']!;
              final isChecked = _selectedSupportAreas.contains(id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildSupportAreaRow(
                  id: id,
                  title: title,
                  isChecked: isChecked,
                ),
              );
            }),
            if (_selectedSupportAreas.contains('other')) ...[
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('provider_input_other_support'),
                controller: _otherSupportController,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _inputDecoration(hintText: 'Please specify...'),
                onChanged: (_) => _triggerAutoSave(),
                validator: (val) {
                  if (_selectedSupportAreas.contains('other') &&
                      (val == null || val.trim().isEmpty)) {
                    return 'Please specify other support requirements';
                  }
                  return null;
                },
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSupportAreaRow({
    required String id,
    required String title,
    required bool isChecked,
  }) {
    return GestureDetector(
      key: Key('provider_support_item_$id'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          if (isChecked) {
            _selectedSupportAreas.remove(id);
          } else {
            _selectedSupportAreas.add(id);
          }
        });
        _triggerAutoSave();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isChecked ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          children: [
            Container(
              key: Key('provider_support_checkbox_$id'),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isChecked ? const Color(0xFF0F766E) : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isChecked
                      ? const Color(0xFF0F766E)
                      : const Color(0xFFCBD5E1),
                  width: 1.5,
                ),
              ),
              child: isChecked
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── FIXED BOTTOM ACTION BAR (Stacked matching screenshot 5) ──
  Widget _buildBottomActionBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFF1F5F9), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Save & Continue (Full-width teal button on top)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              key: const Key('provider_btn_save_continue'),
              onPressed: _handleSaveAndContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Save & Continue',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Save as Draft (Full-width outlined button below)
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              key: const Key('provider_btn_save_draft'),
              onPressed: _handleSaveAsDraft,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Save as Draft',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F766E),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── WIDGET HELPERS ──

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF0F172A),
      ),
    );
  }

  Widget _buildQuestionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF0F172A),
        height: 1.35,
      ),
    );
  }

  Widget _buildQuestionSubtitle(String subtitle) {
    return Text(
      subtitle,
      style: GoogleFonts.poppins(
        fontSize: 12,
        color: const Color(0xFF64748B),
      ),
    );
  }

  Widget _buildSegmentedControl({
    required List<String> options,
    required String selected,
    required ValueChanged<String> onChanged,
    required String prefixKey,
  }) {
    return Row(
      children: options.map((opt) {
        final isSelected = selected == opt;
        final slug = opt.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              key: Key('${prefixKey}_$slug'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(opt),
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0F766E) : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF0F766E)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  opt,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDashedUploadBox({
    required Key key,
    required String title,
    required String subtitle,
    required Map<String, dynamic>? attachment,
    required Key attachmentKey,
    required Key removeKey,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return Column(
      children: [
        GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFCBD5E1),
                width: 1.2,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F766E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_upload_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (attachment != null) ...[
          const SizedBox(height: 10),
          Container(
            key: attachmentKey,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF86EFAC)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.description_outlined,
                  color: Color(0xFF0F766E),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    attachment['name']?.toString() ?? 'Document.pdf',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                GestureDetector(
                  key: removeKey,
                  onTap: onRemove,
                  child: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF64748B),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  InputDecoration _inputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE11D48)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE11D48), width: 1.5),
      ),
    );
  }
}

