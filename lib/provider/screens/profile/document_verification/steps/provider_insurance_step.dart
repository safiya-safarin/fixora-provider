import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../../../../widgets/verification_progress_indicator.dart';
import '../../../../widgets/verification_section_card.dart';
import '../../../../widgets/verification_step_header.dart';
import 'provider_health_safety_step.dart';

/// Step 4 of the 8-step Provider Document Verification workflow: Insurance.
/// Features Section A (Public Liability), Section B (Employers' Liability),
/// Section C (Professional Indemnity), and Section D (Coverage Details).
/// Supports conditional fields, date pickers, document attachments, auto-save,
/// and fixed bottom action bar.
class ProviderInsuranceStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderInsuranceStep({
    super.key,
    this.initialDraft,
  });

  @override
  State<ProviderInsuranceStep> createState() => ProviderInsuranceStepState();
}

class ProviderInsuranceStepState extends State<ProviderInsuranceStep> {
  final _formKey = GlobalKey<FormState>();

  // ── SECTION A: PUBLIC LIABILITY (Q22) ──
  String _hasPublicLiability = 'Yes'; // 'Yes', 'No'
  late final TextEditingController _plInsurerController;
  late final TextEditingController _plPolicyNumberController;
  late final TextEditingController _plLimitController;
  late final TextEditingController _plExpiryController;
  late final TextEditingController _plActivitiesController;
  Map<String, dynamic>? _plAttachment;

  // ── SECTION B: EMPLOYERS' LIABILITY (Q23) ──
  String _employersLiabilityStatus = 'Yes'; // 'Yes', 'No', 'Exempt'
  late final TextEditingController _elInsurerController;
  late final TextEditingController _elLimitController;
  late final TextEditingController _elExpiryController;
  Map<String, dynamic>? _elAttachment;

  // ── SECTION C: PROFESSIONAL INDEMNITY (Q24) ──
  String _professionalIndemnityStatus = 'N/A'; // 'Yes', 'No', 'N/A'
  late final TextEditingController _piInsurerController;
  late final TextEditingController _piPolicyNumberController;
  late final TextEditingController _piLimitController;
  late final TextEditingController _piExpiryController;
  Map<String, dynamic>? _piAttachment;
  final String _piExplanation =
      'Services provided do not involve design-based consultancy or high-value reporting that requires PI cover according to our current client contracts.';

  // ── SECTION D: COVERAGE DETAILS (Q25) ──
  String _subcontractorCoverageStatus = 'Yes'; // 'Yes', 'No', 'Partially'
  late final TextEditingController _coverageRestrictionsController;
  Map<String, dynamic>? _coverageSupportingAttachment;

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
    _plInsurerController = TextEditingController();
    _plPolicyNumberController = TextEditingController();
    _plLimitController = TextEditingController();
    _plExpiryController = TextEditingController();
    _plActivitiesController = TextEditingController();

    _elInsurerController = TextEditingController();
    _elLimitController = TextEditingController();
    _elExpiryController = TextEditingController();

    _piInsurerController = TextEditingController();
    _piPolicyNumberController = TextEditingController();
    _piLimitController = TextEditingController();
    _piExpiryController = TextEditingController();

    _coverageRestrictionsController = TextEditingController();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();

    _plInsurerController.dispose();
    _plPolicyNumberController.dispose();
    _plLimitController.dispose();
    _plExpiryController.dispose();
    _plActivitiesController.dispose();

    _elInsurerController.dispose();
    _elLimitController.dispose();
    _elExpiryController.dispose();

    _piInsurerController.dispose();
    _piPolicyNumberController.dispose();
    _piLimitController.dispose();
    _piExpiryController.dispose();

    _coverageRestrictionsController.dispose();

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
        _hasPublicLiability = draft!.hasPublicLiability.isNotEmpty
            ? draft.hasPublicLiability
            : 'Yes';
        _plInsurerController.text = draft.publicLiabilityInsurer.isNotEmpty
            ? draft.publicLiabilityInsurer
            : 'Aviva Insurance Ltd';
        _plPolicyNumberController.text = draft.publicLiabilityPolicyNumber.isNotEmpty
            ? draft.publicLiabilityPolicyNumber
            : 'PL-99283-01';
        _plLimitController.text = draft.publicLiabilityLimit.isNotEmpty
            ? draft.publicLiabilityLimit
            : '5,000,000';
        _plExpiryController.text = draft.publicLiabilityExpiry.isNotEmpty
            ? draft.publicLiabilityExpiry
            : '12/05/2025';
        _plActivitiesController.text = draft.publicLiabilityActivitiesCovered.isNotEmpty
            ? draft.publicLiabilityActivitiesCovered
            : 'None applicable to standard commercial activities.';
        _plAttachment = draft.publicLiabilityAttachment ??
            {
              'name': 'Public_Liability_Cert_2024.pdf',
              'sizeInBytes': 1024 * 1024 * 2,
              'path': '/mock/Public_Liability_Cert_2024.pdf',
            };

        _employersLiabilityStatus = draft.employersLiabilityStatus.isNotEmpty
            ? draft.employersLiabilityStatus
            : 'Yes';
        _elInsurerController.text = draft.employersLiabilityInsurer;
        _elLimitController.text = draft.employersLiabilityLimit;
        _elExpiryController.text = draft.employersLiabilityExpiry;
        _elAttachment = draft.employersLiabilityAttachment;

        _professionalIndemnityStatus = draft.professionalIndemnityStatus.isNotEmpty
            ? draft.professionalIndemnityStatus
            : 'N/A';
        _piInsurerController.text = draft.professionalIndemnityInsurer;
        _piPolicyNumberController.text = draft.professionalIndemnityPolicyNumber;
        _piLimitController.text = draft.professionalIndemnityLimit;
        _piExpiryController.text = draft.professionalIndemnityExpiry;
        _piAttachment = draft.professionalIndemnityAttachment;

        _subcontractorCoverageStatus = draft.subcontractorCoverageStatus.isNotEmpty
            ? draft.subcontractorCoverageStatus
            : 'Yes';
        _coverageRestrictionsController.text =
            draft.coverageRestrictions.isNotEmpty
                ? draft.coverageRestrictions
                : 'All bona-fide subcontractors are required to maintain their own insurance at levels matching our primary policies. Labour-only subcontractors are covered under standard policy conditions.';
        _coverageSupportingAttachment = draft.coverageSupportingAttachment;
      });
    }
  }

  ProviderVerificationDraft _buildCurrentDraft({int step = 4}) {
    final base = _currentDraft ?? ProviderVerificationDraft.empty();

    return base.copyWith(
      hasPublicLiability: _hasPublicLiability,
      publicLiabilityInsurer: _plInsurerController.text.trim(),
      publicLiabilityPolicyNumber: _plPolicyNumberController.text.trim(),
      publicLiabilityLimit: _plLimitController.text.trim(),
      publicLiabilityExpiry: _plExpiryController.text.trim(),
      publicLiabilityActivitiesCovered: _plActivitiesController.text.trim(),
      publicLiabilityAttachment: _plAttachment,
      employersLiabilityStatus: _employersLiabilityStatus,
      employersLiabilityInsurer: _elInsurerController.text.trim(),
      employersLiabilityLimit: _elLimitController.text.trim(),
      employersLiabilityExpiry: _elExpiryController.text.trim(),
      employersLiabilityAttachment: _elAttachment,
      professionalIndemnityStatus: _professionalIndemnityStatus,
      professionalIndemnityInsurer: _piInsurerController.text.trim(),
      professionalIndemnityPolicyNumber:
          _piPolicyNumberController.text.trim(),
      professionalIndemnityLimit: _piLimitController.text.trim(),
      professionalIndemnityExpiry: _piExpiryController.text.trim(),
      professionalIndemnityAttachment: _piAttachment,
      professionalIndemnityExplanation: _piExplanation,
      subcontractorCoverageStatus: _subcontractorCoverageStatus,
      coverageRestrictions: _coverageRestrictionsController.text.trim(),
      coverageSupportingAttachment: _coverageSupportingAttachment,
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
    } catch (_) {}
  }

  // Programmatic testing hook
  void setAttachmentForTesting({
    required String target,
    required Map<String, dynamic>? metadata,
  }) {
    setState(() {
      if (target == 'pl') {
        _plAttachment = metadata;
      } else if (target == 'el') {
        _elAttachment = metadata;
      } else if (target == 'pi') {
        _piAttachment = metadata;
      } else if (target == 'coverage') {
        _coverageSupportingAttachment = metadata;
      }
    });
    _triggerAutoSave();
  }

  // Date Picker Helper
  Future<void> _selectExpiryDate(TextEditingController controller) async {
    DateTime initialDate = DateTime.now().add(const Duration(days: 365));

    // Try parsing current text if available
    final parts = controller.text.trim().split('/');
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        initialDate = DateTime(year, month, day);
      }
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0F766E),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final dayStr = picked.day.toString().padLeft(2, '0');
      final monthStr = picked.month.toString().padLeft(2, '0');
      final formatted = '$dayStr/$monthStr/${picked.year}';
      setState(() {
        controller.text = formatted;
      });
      _triggerAutoSave();
    }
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

    final draft = _buildCurrentDraft(step: 5);
    _currentDraft = draft;
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderHealthSafetyStep(initialDraft: draft),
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
                      // Header with back arrow and STEP 4 OF 8 pill badge
                      VerificationStepHeader(
                        currentStep: 4,
                        totalSteps: 8,
                        title: 'Insurance',
                        subtitle:
                            'Provide your current insurance details and supporting documents.',
                        showStepPill: true,
                        showStepTextBelowTitle: false,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 14),

                      // Progress Indicator (Step 4 of 8)
                      const VerificationProgressIndicator(
                        currentStep: 4,
                        totalSteps: 8,
                      ),
                      const SizedBox(height: 20),

                      // ── SECTION A: PUBLIC LIABILITY ──
                      _buildPublicLiabilityCard(),
                      const SizedBox(height: 20),

                      // ── SECTION B: EMPLOYERS' LIABILITY ──
                      _buildEmployersLiabilityCard(),
                      const SizedBox(height: 20),

                      // ── SECTION C: PROFESSIONAL INDEMNITY ──
                      _buildProfessionalIndemnityCard(),
                      const SizedBox(height: 20),

                      // ── SECTION D: COVERAGE DETAILS ──
                      _buildCoverageDetailsCard(),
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

  // ── SECTION A: PUBLIC LIABILITY CARD ──
  Widget _buildPublicLiabilityCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_public_liability'),
      title: 'Public Liability',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuestionTitle('Q22. Do you hold public liability insurance?'),
          const SizedBox(height: 10),
          _buildSegmentedControl(
            options: const ['Yes', 'No'],
            selected: _hasPublicLiability,
            onChanged: (val) {
              setState(() => _hasPublicLiability = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_pl',
          ),
          if (_hasPublicLiability == 'Yes') ...[
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('provider_input_pl_insurer'),
              controller: _plInsurerController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Aviva Insurance Ltd'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (_hasPublicLiability == 'Yes' &&
                    (val == null || val.trim().isEmpty)) {
                  return 'Insurer name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('provider_input_pl_policy_number'),
              controller: _plPolicyNumberController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'PL-99283-01'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (_hasPublicLiability == 'Yes' &&
                    (val == null || val.trim().isEmpty)) {
                  return 'Policy number is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('provider_input_pl_limit'),
                    controller: _plLimitController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                    decoration: _inputDecoration(
                      hintText: '5,000,000',
                      prefixText: '£ ',
                    ),
                    onChanged: (_) => _triggerAutoSave(),
                    validator: (val) {
                      if (_hasPublicLiability == 'Yes') {
                        if (val == null || val.trim().isEmpty) {
                          return 'Limit is required';
                        }
                        final clean = val.replaceAll(',', '').trim();
                        final num = int.tryParse(clean);
                        if (num == null || num <= 0) {
                          return 'Enter valid amount';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectExpiryDate(_plExpiryController),
                    child: AbsorbPointer(
                      child: TextFormField(
                        key: const Key('provider_input_pl_expiry'),
                        controller: _plExpiryController,
                        style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                        decoration: _inputDecoration(
                          hintText: '12/05/2025',
                          suffixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        validator: (val) {
                          if (_hasPublicLiability == 'Yes') {
                            if (val == null || val.trim().isEmpty) {
                              return 'Expiry required';
                            }
                            if (!_isValidDateFormat(val.trim())) {
                              return 'Use DD/MM/YYYY';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('provider_input_pl_activities'),
              controller: _plActivitiesController,
              maxLines: 3,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(
                hintText: 'None applicable to standard commercial activities.',
              ),
              onChanged: (_) => _triggerAutoSave(),
            ),
            const SizedBox(height: 12),
            _buildDashedUploadBox(
              key: const Key('provider_upload_pl_cert'),
              attachment: _plAttachment,
              onTap: () {
                _pickDocument(onSelected: (meta) => _plAttachment = meta);
              },
              onRemove: () {
                setState(() => _plAttachment = null);
                _triggerAutoSave();
              },
            ),
          ],
        ],
      ),
    );
  }

  // ── SECTION B: EMPLOYERS' LIABILITY CARD ──
  Widget _buildEmployersLiabilityCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_employers_liability'),
      title: "Employers' Liability",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuestionTitle(
            "Q23. Do you hold employers' liability insurance, where required?",
          ),
          const SizedBox(height: 10),
          _buildSegmentedControl(
            options: const ['Yes', 'No', 'Exempt'],
            selected: _employersLiabilityStatus,
            onChanged: (val) {
              setState(() => _employersLiabilityStatus = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_el',
          ),
          if (_employersLiabilityStatus == 'Yes') ...[
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('provider_input_el_insurer'),
              controller: _elInsurerController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Insurer name'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (_employersLiabilityStatus == 'Yes' &&
                    (val == null || val.trim().isEmpty)) {
                  return 'Insurer name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('provider_input_el_limit'),
                    controller: _elLimitController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                    decoration: _inputDecoration(
                      hintText: 'Limit',
                      prefixText: '£ ',
                    ),
                    onChanged: (_) => _triggerAutoSave(),
                    validator: (val) {
                      if (_employersLiabilityStatus == 'Yes') {
                        if (val == null || val.trim().isEmpty) {
                          return 'Limit is required';
                        }
                        final clean = val.replaceAll(',', '').trim();
                        final num = int.tryParse(clean);
                        if (num == null || num <= 0) {
                          return 'Enter valid amount';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectExpiryDate(_elExpiryController),
                    child: AbsorbPointer(
                      child: TextFormField(
                        key: const Key('provider_input_el_expiry'),
                        controller: _elExpiryController,
                        style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                        decoration: _inputDecoration(
                          hintText: 'Expiry',
                          suffixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        validator: (val) {
                          if (_employersLiabilityStatus == 'Yes') {
                            if (val == null || val.trim().isEmpty) {
                              return 'Expiry required';
                            }
                            if (!_isValidDateFormat(val.trim())) {
                              return 'Use DD/MM/YYYY';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildAttachmentInputBox(
              key: const Key('provider_upload_el_cert'),
              label: 'Upload EL Certificate',
              attachment: _elAttachment,
              onTap: () {
                _pickDocument(onSelected: (meta) => _elAttachment = meta);
              },
              onRemove: () {
                setState(() => _elAttachment = null);
                _triggerAutoSave();
              },
            ),
          ],
        ],
      ),
    );
  }

  // ── SECTION C: PROFESSIONAL INDEMNITY CARD ──
  Widget _buildProfessionalIndemnityCard() {
    final isYes = _professionalIndemnityStatus == 'Yes';

    return VerificationSectionCard(
      cardKey: const Key('provider_card_professional_indemnity'),
      title: 'Professional Indemnity',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuestionTitle(
            'Q24. Do you hold professional indemnity insurance?',
          ),
          const SizedBox(height: 10),
          _buildSegmentedControl(
            options: const ['Yes', 'No', 'N/A'],
            selected: _professionalIndemnityStatus,
            onChanged: (val) {
              setState(() => _professionalIndemnityStatus = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_pi',
          ),
          const SizedBox(height: 14),
          if (isYes) ...[
            TextFormField(
              key: const Key('provider_input_pi_insurer'),
              controller: _piInsurerController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Insurer name'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (isYes && (val == null || val.trim().isEmpty)) {
                  return 'Insurer name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              key: const Key('provider_input_pi_policy_number'),
              controller: _piPolicyNumberController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Policy Number'),
              onChanged: (_) => _triggerAutoSave(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('provider_input_pi_limit'),
                    controller: _piLimitController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                    decoration: _inputDecoration(
                      hintText: 'Limit',
                      prefixText: '£ ',
                    ),
                    onChanged: (_) => _triggerAutoSave(),
                    validator: (val) {
                      if (isYes) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Limit is required';
                        }
                        final clean = val.replaceAll(',', '').trim();
                        final num = int.tryParse(clean);
                        if (num == null || num <= 0) {
                          return 'Enter valid amount';
                        }
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectExpiryDate(_piExpiryController),
                    child: AbsorbPointer(
                      child: TextFormField(
                        key: const Key('provider_input_pi_expiry'),
                        controller: _piExpiryController,
                        style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                        decoration: _inputDecoration(
                          hintText: 'Expiry',
                          suffixIcon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        validator: (val) {
                          if (isYes) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Expiry required';
                            }
                            if (!_isValidDateFormat(val.trim())) {
                              return 'Use DD/MM/YYYY';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildAttachmentInputBox(
              key: const Key('provider_upload_pi_cert'),
              label: 'Upload PI Certificate',
              attachment: _piAttachment,
              onTap: () {
                _pickDocument(onSelected: (meta) => _piAttachment = meta);
              },
              onRemove: () {
                setState(() => _piAttachment = null);
                _triggerAutoSave();
              },
            ),
          ] else ...[
            // Neutral info card shown when No or N/A
            Container(
              key: const Key('provider_card_pi_explanation'),
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                _piExplanation,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF475569),
                  height: 1.45,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── SECTION D: COVERAGE DETAILS CARD ──
  Widget _buildCoverageDetailsCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_coverage_details'),
      title: 'Coverage Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildQuestionTitle(
            'Q25. Does your insurance cover all activities including subcontractors?',
          ),
          const SizedBox(height: 10),
          _buildSegmentedControl(
            options: const ['Yes', 'No', 'Partially'],
            selected: _subcontractorCoverageStatus,
            onChanged: (val) {
              setState(() => _subcontractorCoverageStatus = val);
              _triggerAutoSave();
            },
            prefixKey: 'provider_subcontractor',
          ),
          const SizedBox(height: 16),
          Text(
            'RESTRICTIONS & LIMITATIONS',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF475569),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('provider_input_coverage_restrictions'),
            controller: _coverageRestrictionsController,
            maxLines: 4,
            style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(
              hintText:
                  'All bona-fide subcontractors are required to maintain their own insurance at levels matching our primary policies...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 14),
          _buildOptionalSupportingDocsBox(),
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

  // Dashed Upload Box + Attached File Card (Public Liability style)
  Widget _buildDashedUploadBox({
    required Key key,
    required Map<String, dynamic>? attachment,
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
                  'Click to upload or drag and drop',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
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
            key: const Key('provider_card_pl_attached_file'),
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
                    attachment['name']?.toString() ?? 'Certificate.pdf',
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
                  key: const Key('provider_btn_remove_pl_cert'),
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

  // Paperclip Attachment Input Box (Employers' Liability / PI style)
  Widget _buildAttachmentInputBox({
    required Key key,
    required String label,
    required Map<String, dynamic>? attachment,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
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
                    : label,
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
                onTap: onRemove,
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

  // Optional Supporting Documents Box with SELECT FILE button
  Widget _buildOptionalSupportingDocsBox() {
    final attachment = _coverageSupportingAttachment;

    return Container(
      key: const Key('provider_upload_supporting_docs'),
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
                  ? (attachment['name']?.toString() ?? 'Document Selected')
                  : 'Supporting documents (optional)',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 12,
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
              key: const Key('provider_btn_remove_supporting_doc'),
              onTap: () {
                setState(() => _coverageSupportingAttachment = null);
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
              key: const Key('provider_btn_select_supporting_docs'),
              onPressed: () {
                _pickDocument(
                  onSelected: (meta) => _coverageSupportingAttachment = meta,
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

  bool _isValidDateFormat(String text) {
    final parts = text.split('/');
    if (parts.length != 3) return false;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d == null || m == null || y == null) return false;
    if (d < 1 || d > 31) return false;
    if (m < 1 || m > 12) return false;
    if (y < 2000 || y > 2100) return false;
    return true;
  }

  InputDecoration _inputDecoration({
    required String hintText,
    String? prefixText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      prefixText: prefixText,
      prefixStyle: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF0F172A),
      ),
      suffixIcon: suffixIcon,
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

