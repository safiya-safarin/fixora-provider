import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../../../../widgets/verification_progress_indicator.dart';
import '../../../../widgets/verification_section_card.dart';
import '../../../../widgets/verification_step_header.dart';
import 'provider_insurance_step.dart';

/// Step 3 of the 8-step Provider Document Verification workflow:
/// Technical Competence & Registration.
/// Features Section A (Q9-Q16) and Section B (Q17-Q21) with conditional attachments,
/// single & multi-selection controls, auto-save debounced draft persistence,
/// and fixed bottom actions.
class ProviderTechnicalCompetenceStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderTechnicalCompetenceStep({
    super.key,
    this.initialDraft,
  });

  @override
  State<ProviderTechnicalCompetenceStep> createState() =>
      ProviderTechnicalCompetenceStepState();
}

class ProviderTechnicalCompetenceStepState
    extends State<ProviderTechnicalCompetenceStep> {
  final _formKey = GlobalKey<FormState>();

  // ── SECTION A: TECHNICAL COMPETENCE CONTROLLERS & STATE ──
  // Q9. Person responsible for technical standards
  late final TextEditingController _techStandardsNameController;
  late final TextEditingController _techStandardsPositionController;
  late final TextEditingController _techStandardsExpController;

  // Q10. Core qualifications upload
  Map<String, dynamic>? _coreQualificationsAttachment;

  // Q11. How do you ensure BS 7671 knowledge is maintained?
  late final TextEditingController _bs7671Controller;

  // Q12. Formal inspection & testing qualifications (Yes / No / N/A)
  String _testingQualificationsStatus = 'Yes';
  Map<String, dynamic>? _testingQualificationAttachment;

  // Q13. Scope of testing undertaken
  String _scopeOfTesting = 'Both (Initial & Periodic)';
  final List<String> _scopeOptions = const [
    'Both (Initial & Periodic)',
    'Initial Verification',
    'Periodic Inspection',
    'N/A',
  ];

  // Q14. Practical electrical experience
  late final TextEditingController _practicalExpController;

  // Q15. Does company employ apprentices? (Yes / No)
  String _employApprenticesStatus = 'Yes';
  late final TextEditingController _apprenticeSupervisionController;

  // Q16. Valid ECS cards? (Yes / No / N/A)
  String _ecsCardsStatus = 'Yes';

  // ── SECTION B: REGISTRATION CONTROLLERS & STATE ──
  // Q17. Registered Competent Person Scheme
  String _competentPersonScheme = 'NICEIC';
  final List<String> _schemeOptions = const [
    'NICEIC',
    'NAPIT',
    'Other',
    'None',
    'N/A',
  ];
  late final TextEditingController _otherSchemeNameController;
  late final TextEditingController _schemeCategoryController;
  late final TextEditingController _schemeRegNumController;
  Map<String, dynamic>? _schemeCertificateAttachment;

  // Q18. Registered work categories (Commercial, Domestic, Industrial)
  final Set<String> _registeredWorkCategories = {'Commercial'};
  final List<String> _workCategoryOptions = const [
    'Commercial',
    'Domestic',
    'Industrial',
  ];

  // Q19. Nominated Qualified Supervisor
  late final TextEditingController _supervisorNameController;
  late final TextEditingController _supervisorPositionController;

  // Q20. Process for notifying Building Regulations (e.g. Part P)
  late final TextEditingController _buildingRegsController;

  // Q21. Signatory & Quality Control
  late final TextEditingController _signatoryNameController;
  late final TextEditingController _signatoryPositionController;
  late final TextEditingController _signatoryQcController;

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
    _techStandardsNameController = TextEditingController();
    _techStandardsPositionController = TextEditingController();
    _techStandardsExpController = TextEditingController();

    _bs7671Controller = TextEditingController();
    _practicalExpController = TextEditingController();
    _apprenticeSupervisionController = TextEditingController();

    _otherSchemeNameController = TextEditingController();
    _schemeCategoryController = TextEditingController();
    _schemeRegNumController = TextEditingController();

    _supervisorNameController = TextEditingController();
    _supervisorPositionController = TextEditingController();
    _buildingRegsController = TextEditingController();

    _signatoryNameController = TextEditingController();
    _signatoryPositionController = TextEditingController();
    _signatoryQcController = TextEditingController();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();

    _techStandardsNameController.dispose();
    _techStandardsPositionController.dispose();
    _techStandardsExpController.dispose();

    _bs7671Controller.dispose();
    _practicalExpController.dispose();
    _apprenticeSupervisionController.dispose();

    _otherSchemeNameController.dispose();
    _schemeCategoryController.dispose();
    _schemeRegNumController.dispose();

    _supervisorNameController.dispose();
    _supervisorPositionController.dispose();
    _buildingRegsController.dispose();

    _signatoryNameController.dispose();
    _signatoryPositionController.dispose();
    _signatoryQcController.dispose();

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
        _techStandardsNameController.text = draft!.technicalStandardsName.isNotEmpty
            ? draft.technicalStandardsName
            : (draft.contactFullName.isNotEmpty ? draft.contactFullName : '');
        _techStandardsPositionController.text =
            draft.technicalStandardsPosition.isNotEmpty
                ? draft.technicalStandardsPosition
                : (draft.contactJobTitle.isNotEmpty ? draft.contactJobTitle : '');
        _techStandardsExpController.text = draft.technicalStandardsExperienceYears;

        _coreQualificationsAttachment = draft.coreQualificationsAttachment;
        _bs7671Controller.text = draft.bs7671Process;

        _testingQualificationsStatus = draft.testingQualificationsStatus;
        _testingQualificationAttachment = draft.testingQualificationAttachment;
        _scopeOfTesting = draft.scopeOfTesting;
        _practicalExpController.text = draft.practicalElectricalExperience;

        _employApprenticesStatus = draft.employApprenticesStatus;
        _apprenticeSupervisionController.text = draft.apprenticeSupervision;
        _ecsCardsStatus = draft.ecsCardsStatus;

        _competentPersonScheme = draft.competentPersonScheme;
        _otherSchemeNameController.text = draft.otherSchemeName;
        _schemeCategoryController.text = draft.schemeCategory;
        _schemeRegNumController.text = draft.schemeRegistrationNumber;
        _schemeCertificateAttachment = draft.schemeCertificateAttachment;

        if (draft.registeredWorkCategories.isNotEmpty) {
          _registeredWorkCategories.clear();
          _registeredWorkCategories.addAll(draft.registeredWorkCategories);
        }

        _supervisorNameController.text = draft.supervisorFullName;
        _supervisorPositionController.text = draft.supervisorPosition;
        _buildingRegsController.text = draft.buildingRegsNotificationProcess;

        _signatoryNameController.text = draft.signatoryName;
        _signatoryPositionController.text = draft.signatoryPosition;
        _signatoryQcController.text = draft.signatoryQualityControlProcess;
      });
    }
  }

  ProviderVerificationDraft _buildCurrentDraft({int step = 3}) {
    final base = _currentDraft ?? ProviderVerificationDraft.empty();

    return base.copyWith(
      technicalStandardsName: _techStandardsNameController.text.trim(),
      technicalStandardsPosition: _techStandardsPositionController.text.trim(),
      technicalStandardsExperienceYears:
          _techStandardsExpController.text.trim(),
      coreQualificationsAttachment: _coreQualificationsAttachment,
      bs7671Process: _bs7671Controller.text.trim(),
      testingQualificationsStatus: _testingQualificationsStatus,
      testingQualificationAttachment: _testingQualificationAttachment,
      scopeOfTesting: _scopeOfTesting,
      practicalElectricalExperience: _practicalExpController.text.trim(),
      employApprenticesStatus: _employApprenticesStatus,
      apprenticeSupervision: _apprenticeSupervisionController.text.trim(),
      ecsCardsStatus: _ecsCardsStatus,
      competentPersonScheme: _competentPersonScheme,
      otherSchemeName: _otherSchemeNameController.text.trim(),
      schemeCategory: _schemeCategoryController.text.trim(),
      schemeRegistrationNumber: _schemeRegNumController.text.trim(),
      schemeCertificateAttachment: _schemeCertificateAttachment,
      registeredWorkCategories: _registeredWorkCategories.toList(),
      supervisorFullName: _supervisorNameController.text.trim(),
      supervisorPosition: _supervisorPositionController.text.trim(),
      buildingRegsNotificationProcess: _buildingRegsController.text.trim(),
      signatoryName: _signatoryNameController.text.trim(),
      signatoryPosition: _signatoryPositionController.text.trim(),
      signatoryQualityControlProcess: _signatoryQcController.text.trim(),
      currentStep: step,
      lastSaved: DateTime.now(),
    );
  }

  void _triggerAutoSave() {
    _autoSaveDebounce?.cancel();
    _autoSaveDebounce = Timer(const Duration(milliseconds: 600), () async {
      final draft = _buildCurrentDraft();
      _currentDraft = draft;
      await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());
    });
  }

  // File Picker Helper
  Future<void> _pickDocument({
    required Function(Map<String, dynamic> metadata) onSelected,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Size validation: max 10MB (10 * 1024 * 1024 bytes)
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
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
          return;
        }

        final ext = file.extension?.toLowerCase() ?? '';
        if (!['pdf', 'jpg', 'jpeg', 'png'].contains(ext)) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unsupported format. Please select PDF, JPG or PNG.',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              ),
              backgroundColor: const Color(0xFFE11D48),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
    } catch (_) {
      // In non-supported or test platform environments, fail gracefully
    }
  }

  // Testing helper allowing programmatic injection of test files
  void setAttachmentForTesting({
    required String target,
    required Map<String, dynamic>? metadata,
  }) {
    setState(() {
      if (target == 'core') {
        _coreQualificationsAttachment = metadata;
      } else if (target == 'testing') {
        _testingQualificationAttachment = metadata;
      } else if (target == 'scheme') {
        _schemeCertificateAttachment = metadata;
      }
    });
    _triggerAutoSave();
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final draft = _buildCurrentDraft(step: 4);
    _currentDraft = draft;
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderInsuranceStep(initialDraft: draft),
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with back arrow and STEP 3 OF 8 pill badge
                      VerificationStepHeader(
                        currentStep: 3,
                        totalSteps: 8,
                        title: 'Technical Competence & Registration',
                        subtitle:
                            "Tell us about your team's qualifications, experience and relevant registrations.",
                        showStepPill: true,
                        showStepTextBelowTitle: false,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 14),

                      // Progress Indicator (Step 3 of 8)
                      const VerificationProgressIndicator(
                        currentStep: 3,
                        totalSteps: 8,
                      ),
                      const SizedBox(height: 20),

                      // ── SECTION A: TECHNICAL COMPETENCE ──
                      _buildSectionACard(),
                      const SizedBox(height: 20),

                      // ── SECTION B: REGISTRATION ──
                      _buildSectionBCard(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Bottom Action Bar
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  // ── SECTION A: TECHNICAL COMPETENCE CARD ──
  Widget _buildSectionACard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_section_a'),
      title: 'Section A: Technical Competence',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Q9. Person responsible for technical standards
          _buildQuestionTitle('Q9. Person responsible for technical standards'),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_tech_standards_name'),
            controller: _techStandardsNameController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Full Name'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Responsible person full name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('provider_input_tech_standards_position'),
            controller: _techStandardsPositionController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Position'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Position is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('provider_input_tech_standards_exp'),
            controller: _techStandardsExpController,
            keyboardType: TextInputType.number,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Years of Experience'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val != null && val.trim().isNotEmpty) {
                final num = int.tryParse(val.trim());
                if (num == null || num < 0) {
                  return 'Please enter a valid number of years';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          // Q10. Core qualifications upload
          _buildQuestionTitle('Q10. Core qualifications upload'),
          const SizedBox(height: 8),
          _buildCoreQualificationsUploadBox(),
          const SizedBox(height: 20),

          // Q11. How do you ensure BS 7671 knowledge is maintained?
          _buildQuestionTitle(
            'Q11. How do you ensure BS 7671 knowledge is maintained?',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_bs7671'),
            controller: _bs7671Controller,
            maxLines: 4,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(
              hintText: 'Describe your process for tracking amendments and CPD...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 20),

          // Q12. Formal inspection and testing qualifications
          _buildQuestionTitle(
            'Q12. Do relevant staff hold formal inspection and testing qualifications (e.g. City & Guilds 2391)?',
          ),
          const SizedBox(height: 10),
          _buildSegmentedControl3(
            options: const ['Yes', 'No', 'N/A'],
            selected: _testingQualificationsStatus,
            onChanged: (val) {
              setState(() => _testingQualificationsStatus = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_testing_quals',
          ),
          if (_testingQualificationsStatus == 'Yes') ...[
            const SizedBox(height: 12),
            _buildTestingQualificationAttachmentBox(),
          ],
          const SizedBox(height: 20),

          // Q13. Scope of testing undertaken
          _buildQuestionTitle('Q13. Scope of testing undertaken'),
          const SizedBox(height: 4),
          Text(
            'What is your scope of inspection and testing?',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          _buildScopeOfTestingRadioCards(),
          const SizedBox(height: 20),

          // Q14. Brief summary of practical electrical experience
          _buildQuestionTitle(
            'Q14. Brief summary of practical electrical experience',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_practical_experience'),
            controller: _practicalExpController,
            maxLines: 4,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(
              hintText:
                  'Outline previous roles, sectors worked in,\nand types of systems handled...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 20),

          // Q15. Does the company employ apprentices?
          _buildQuestionTitle('Q15. Does the company employ apprentices?'),
          const SizedBox(height: 10),
          _buildSegmentedControl2(
            options: const ['Yes', 'No'],
            selected: _employApprenticesStatus,
            onChanged: (val) {
              setState(() => _employApprenticesStatus = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_apprentices',
          ),
          if (_employApprenticesStatus == 'Yes') ...[
            const SizedBox(height: 16),
            Text(
              'SUPERVISION ARRANGEMENTS',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF475569),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('provider_input_apprentice_supervision'),
              controller: _apprenticeSupervisionController,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(
                hintText: 'How are apprentices supervised on-site?',
              ),
              onChanged: (_) => _triggerAutoSave(),
            ),
          ],
          const SizedBox(height: 20),

          // Q16. Do staff hold valid ECS cards?
          _buildQuestionTitle('Q16. Do staff hold valid ECS cards?'),
          const SizedBox(height: 10),
          _buildSegmentedControl3(
            options: const ['Yes', 'No', 'N/A'],
            selected: _ecsCardsStatus,
            onChanged: (val) {
              setState(() => _ecsCardsStatus = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_ecs',
          ),
        ],
      ),
    );
  }

  // ── SECTION B: REGISTRATION CARD ──
  Widget _buildSectionBCard() {
    final requiresSchemeDetails =
        _competentPersonScheme != 'None' && _competentPersonScheme != 'N/A';

    return VerificationSectionCard(
      cardKey: const Key('provider_card_section_b'),
      title: 'Section B: Registration',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Q17. Registered Competent Person Scheme
          _buildQuestionTitle('Q17. Registered Competent Person Scheme'),
          const SizedBox(height: 10),
          _buildSchemePills(),
          if (_competentPersonScheme == 'Other') ...[
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('provider_input_other_scheme_name'),
              controller: _otherSchemeNameController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Enter Scheme Name'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (_competentPersonScheme == 'Other' &&
                    (val == null || val.trim().isEmpty)) {
                  return 'Please specify the scheme name';
                }
                return null;
              },
            ),
          ],
          if (requiresSchemeDetails) ...[
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('provider_input_scheme_category'),
              controller: _schemeCategoryController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Scheme Category'),
              onChanged: (_) => _triggerAutoSave(),
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('provider_input_scheme_reg_number'),
              controller: _schemeRegNumController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Registration Number'),
              onChanged: (_) => _triggerAutoSave(),
            ),
            const SizedBox(height: 12),
            _buildSchemeCertificateBox(),
          ],
          const SizedBox(height: 20),

          // Q18. Registered work categories
          _buildQuestionTitle('Q18. Registered work categories'),
          const SizedBox(height: 10),
          _buildWorkCategoryChips(),
          const SizedBox(height: 20),

          // Q19. Nominated Qualified Supervisor
          _buildQuestionTitle('Q19. Nominated Qualified Supervisor'),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_supervisor_name'),
            controller: _supervisorNameController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(
              hintText: 'Full Name',
              prefixIcon: const Icon(
                Icons.assignment_ind_outlined,
                color: Color(0xFF0F766E),
                size: 20,
              ),
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('provider_input_supervisor_position'),
            controller: _supervisorPositionController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Position/Role'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 20),

          // Q20. Process for notifying work under Building Regulations (e.g. Part P)
          _buildQuestionTitle(
            'Q20. Process for notifying work under Building Regulations (e.g. Part P)',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_building_regs'),
            controller: _buildingRegsController,
            maxLines: 4,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(
              hintText: 'Describe your notification process for domestic work...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 20),

          // Q21. Individual(s) responsible for signing and issuing certificates/reports
          _buildQuestionTitle(
            'Q21. Individual(s) responsible for signing and issuing certificates/reports',
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_signatory_name'),
            controller: _signatoryNameController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Name'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('provider_input_signatory_position'),
            controller: _signatoryPositionController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Position'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 10),
          TextFormField(
            key: const Key('provider_input_signatory_qc'),
            controller: _signatoryQcController,
            maxLines: 4,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(
              hintText:
                  'Briefly describe the quality control process before certificates are issued.',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ),
    );
  }

  // ── WIDGET BUILDERS ──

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

  // Q10: Dashed Upload Box
  Widget _buildCoreQualificationsUploadBox() {
    final attachment = _coreQualificationsAttachment;

    if (attachment != null) {
      return Container(
        key: const Key('provider_upload_core_qualifications'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFEBF8F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF0F766E), width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.description_outlined,
              color: Color(0xFF0F766E),
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    attachment['name']?.toString() ?? 'Qualification Document',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    _formatFileSize((attachment['sizeInBytes'] as int?) ?? 0),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('provider_btn_remove_core_attachment'),
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: Color(0xFF64748B),
              ),
              onPressed: () {
                setState(() => _coreQualificationsAttachment = null);
                _triggerAutoSave();
              },
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      key: const Key('provider_upload_core_qualifications'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _pickDocument(
          onSelected: (meta) => _coreQualificationsAttachment = meta,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFCBD5E1),
            style: BorderStyle.solid,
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
            const SizedBox(height: 10),
            Text(
              'Click to upload or drag and drop',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'PDF, JPG or PNG (max 10MB)',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Q12: Qualification Certificate Attachment Box
  Widget _buildTestingQualificationAttachmentBox() {
    final attachment = _testingQualificationAttachment;

    return GestureDetector(
      key: const Key('provider_upload_testing_quals_cert'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _pickDocument(
          onSelected: (meta) => _testingQualificationAttachment = meta,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: attachment != null
                ? const Color(0xFF0F766E)
                : const Color(0xFFE2E8F0),
            width: attachment != null ? 1.2 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                attachment != null
                    ? (attachment['name']?.toString() ?? 'Certificate Uploaded')
                    : 'Upload 2391 Certificate',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: attachment != null
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: attachment != null
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF94A3B8),
                ),
              ),
            ),
            if (attachment != null)
              GestureDetector(
                key: const Key('provider_btn_remove_testing_attachment'),
                onTap: () {
                  setState(() => _testingQualificationAttachment = null);
                  _triggerAutoSave();
                },
                child: const Icon(
                  Icons.close_rounded,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
              )
            else
              const Icon(
                Icons.attach_file_rounded,
                color: Color(0xFF0F766E),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  // Q13: Scope of Testing Radio Cards
  Widget _buildScopeOfTestingRadioCards() {
    return Column(
      children: _scopeOptions.map((opt) {
        final isSelected = _scopeOfTesting == opt;
        final slug = opt.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GestureDetector(
            key: Key('provider_scope_testing_$slug'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _scopeOfTesting = opt);
              _triggerAutoSave();
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF0F766E)
                      : const Color(0xFFE2E8F0),
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF0F766E)
                            : const Color(0xFFCBD5E1),
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF0F766E),
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      opt,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 3-Option Segmented Control (Yes, No, N/A)
  Widget _buildSegmentedControl3({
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

  // 2-Option Segmented Control (Yes, No)
  Widget _buildSegmentedControl2({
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

  // Q17: Scheme Pills
  Widget _buildSchemePills() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _schemeOptions.map((opt) {
        final isSelected = _competentPersonScheme == opt;
        final slug = opt.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

        return GestureDetector(
          key: Key('provider_scheme_$slug'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() => _competentPersonScheme = opt);
            _triggerAutoSave();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF0F766E) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF0F766E)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Text(
              opt,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : const Color(0xFF334155),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Q17: Certificate Upload Box with SELECT FILE button
  Widget _buildSchemeCertificateBox() {
    final attachment = _schemeCertificateAttachment;

    return Container(
      key: const Key('provider_upload_scheme_cert'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              attachment != null
                  ? (attachment['name']?.toString() ?? 'Certificate Selected')
                  : 'Upload current certificate',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight:
                    attachment != null ? FontWeight.w600 : FontWeight.w400,
                color: attachment != null
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (attachment != null)
            GestureDetector(
              key: const Key('provider_btn_remove_scheme_cert'),
              onTap: () {
                setState(() => _schemeCertificateAttachment = null);
                _triggerAutoSave();
              },
              child: const Icon(
                Icons.close_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
            )
          else
            ElevatedButton(
              key: const Key('provider_btn_select_scheme_cert'),
              onPressed: () {
                _pickDocument(
                  onSelected: (meta) => _schemeCertificateAttachment = meta,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'SELECT FILE',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Q18: Registered Work Category Chips
  Widget _buildWorkCategoryChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _workCategoryOptions.map((cat) {
        final isSelected = _registeredWorkCategories.contains(cat);
        final slug = cat.toLowerCase();

        return GestureDetector(
          key: Key('provider_chip_reg_$slug'),
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              if (isSelected) {
                _registeredWorkCategories.remove(cat);
              } else {
                _registeredWorkCategories.add(cat);
              }
            });
            _triggerAutoSave();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFDCFCE7) : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF0F766E)
                    : const Color(0xFFE2E8F0),
                width: isSelected ? 1.2 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  cat,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF0F766E)
                        : const Color(0xFF64748B),
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: Color(0xFF0F766E),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── FIXED BOTTOM ACTION BAR ──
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
      child: Row(
        children: [
          // Save as Draft
          Expanded(
            child: SizedBox(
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
          ),
          const SizedBox(width: 12),

          // Save & Continue
          Expanded(
            child: SizedBox(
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
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      prefixIcon: prefixIcon,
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
