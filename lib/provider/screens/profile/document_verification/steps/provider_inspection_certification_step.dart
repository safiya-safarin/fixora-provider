import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../../../../widgets/verification_step_header.dart';
import 'provider_subcontractors_service_delivery_step.dart';

/// Category model for Q43 Examples of Certificates and Records.
class Q43Category {
  final String key;
  final String title;

  const Q43Category({required this.key, required this.title});
}

/// Step 7 of 8: Inspection, Testing & Certification in the Provider Documents & Verification workflow.
class ProviderInspectionCertificationStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderInspectionCertificationStep({super.key, this.initialDraft});

  @override
  State<ProviderInspectionCertificationStep> createState() =>
      ProviderInspectionCertificationStepState();
}

class ProviderInspectionCertificationStepState
    extends State<ProviderInspectionCertificationStep> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // Field keys for scroll-to-error
  final _q41Key = GlobalKey();
  final _q42Key = GlobalKey();
  final _q43Key = GlobalKey();
  final _q44Key = GlobalKey();
  final _q45Key = GlobalKey();
  final _q46Key = GlobalKey();
  final _q47Key = GlobalKey();

  // ── Q41: Inspection and Testing Equipment ──
  late final TextEditingController _equipmentDetailsController;
  bool _isEquipmentNotApplicable = false;
  String? _q41Error;

  // ── Q42: Equipment Accuracy, Condition and Calibration ──
  late final TextEditingController _calibrationProcessController;
  Map<String, dynamic>? _calibrationLogAttachment;
  bool _isCalibrationNotApplicable = false;
  String? _q42Error;

  // ── Q43: Examples of Certificates and Records ──
  static const List<Q43Category> _q43Categories = [
    Q43Category(
      key: 'electrical_installation_cert',
      title: 'Electrical Installation Cert.',
    ),
    Q43Category(
      key: 'minor_electrical_works',
      title: 'Minor Electrical Works',
    ),
    Q43Category(
      key: 'eicr_reports',
      title: 'EICR Reports',
    ),
    Q43Category(
      key: 'pat_testing_records',
      title: 'PAT Testing Records',
    ),
    Q43Category(
      key: 'emergency_lighting_certs',
      title: 'Emergency Lighting Certs',
    ),
    Q43Category(
      key: 'building_regs_compliance',
      title: 'Building Regs Compliance',
    ),
  ];

  final Map<String, Map<String, dynamic>?> _categoryAttachments = {};
  final Map<String, bool> _categoryNA = {};

  // ── Q44: Certificate and Report Approval ──
  late final TextEditingController _approvalResponsiblePersonController;
  late final TextEditingController _approvalJobTitleController;
  late final TextEditingController _approvalProcessExplanationController;
  bool _isApprovalNotApplicable = false;
  String? _q44NameError;
  String? _q44TitleError;

  // ── Q45: Dangerous Conditions and Urgent Remedial Work ──
  late final TextEditingController _dangerousConditionsController;
  bool _isDangerousConditionsNotApplicable = false;
  String? _q45Error;

  // ── Q46: Certificate and Report Issue Timescales ──
  String _standardTimescale = 'Within 14 working days';
  late final TextEditingController _timescaleDetailsController;
  bool _isTimescaleNotApplicable = false;
  String? _q46Error;

  static const List<String> _timescaleOptions = [
    'Within 24 hours',
    'Within 3 working days',
    'Within 5 working days',
    'Within 7 working days',
    'Within 14 working days',
    'Within 21 working days',
    'Within 28 working days',
  ];

  // ── Q47: Records Retention ──
  late final TextEditingController _recordsRetentionController;
  bool _isRecordsRetentionNotApplicable = false;
  String? _q47Error;

  // Central Draft & Auto-Save
  ProviderVerificationDraft? _currentDraft;
  Timer? _autoSaveDebounce;

  @override
  void initState() {
    super.initState();
    _equipmentDetailsController = TextEditingController();
    _calibrationProcessController = TextEditingController();
    _approvalResponsiblePersonController = TextEditingController();
    _approvalJobTitleController = TextEditingController();
    _approvalProcessExplanationController = TextEditingController();
    _dangerousConditionsController = TextEditingController();
    _timescaleDetailsController = TextEditingController();
    _recordsRetentionController = TextEditingController();

    _loadInitialDraft();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();
    _equipmentDetailsController.dispose();
    _calibrationProcessController.dispose();
    _approvalResponsiblePersonController.dispose();
    _approvalJobTitleController.dispose();
    _approvalProcessExplanationController.dispose();
    _dangerousConditionsController.dispose();
    _timescaleDetailsController.dispose();
    _recordsRetentionController.dispose();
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
        // Q41
        _equipmentDetailsController.text = draft!.inspectionEquipmentDetails;
        _isEquipmentNotApplicable = draft.isEquipmentNotApplicable;

        // Q42
        _calibrationProcessController.text = draft.calibrationProcess;
        _calibrationLogAttachment = draft.calibrationLogAttachment;
        _isCalibrationNotApplicable = draft.isCalibrationNotApplicable;

        // Q43
        _categoryAttachments['electrical_installation_cert'] =
            draft.electricalInstallationCertAttachment;
        _categoryNA['electrical_installation_cert'] =
            draft.isElectricalInstallationCertNA;

        _categoryAttachments['minor_electrical_works'] =
            draft.minorElectricalWorksAttachment;
        _categoryNA['minor_electrical_works'] =
            draft.isMinorElectricalWorksNA;

        _categoryAttachments['eicr_reports'] = draft.eicrReportsAttachment;
        _categoryNA['eicr_reports'] = draft.isEicrReportsNA;

        _categoryAttachments['pat_testing_records'] =
            draft.patTestingRecordsAttachment;
        _categoryNA['pat_testing_records'] =
            draft.isPatTestingRecordsNA;

        _categoryAttachments['emergency_lighting_certs'] =
            draft.emergencyLightingCertsAttachment;
        _categoryNA['emergency_lighting_certs'] =
            draft.isEmergencyLightingCertsNA;

        _categoryAttachments['building_regs_compliance'] =
            draft.buildingRegsComplianceAttachment;
        _categoryNA['building_regs_compliance'] =
            draft.isBuildingRegsComplianceNA;

        // Q44
        _approvalResponsiblePersonController.text =
            draft.approvalResponsiblePersonName;
        _approvalJobTitleController.text = draft.approvalJobTitle;
        _approvalProcessExplanationController.text =
            draft.approvalProcessExplanation;
        _isApprovalNotApplicable = draft.isApprovalNotApplicable;

        // Q45
        _dangerousConditionsController.text =
            draft.dangerousConditionsProcedure;
        _isDangerousConditionsNotApplicable =
            draft.isDangerousConditionsNotApplicable;

        // Q46
        _standardTimescale = draft.standardTimescale.isNotEmpty
            ? draft.standardTimescale
            : 'Within 14 working days';
        _timescaleDetailsController.text = draft.timescaleAdditionalDetails;
        _isTimescaleNotApplicable = draft.isTimescaleNotApplicable;

        // Q47
        _recordsRetentionController.text =
            draft.recordsRetentionExplanation;
        _isRecordsRetentionNotApplicable =
            draft.isRecordsRetentionNotApplicable;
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

  ProviderVerificationDraft _buildCurrentDraft({int step = 7}) {
    final base = _currentDraft ?? ProviderVerificationDraft.empty();

    return base.copyWith(
      inspectionEquipmentDetails: _equipmentDetailsController.text.trim(),
      isEquipmentNotApplicable: _isEquipmentNotApplicable,
      calibrationProcess: _calibrationProcessController.text.trim(),
      calibrationLogAttachment: _calibrationLogAttachment,
      isCalibrationNotApplicable: _isCalibrationNotApplicable,
      electricalInstallationCertAttachment:
          _categoryAttachments['electrical_installation_cert'],
      isElectricalInstallationCertNA:
          _categoryNA['electrical_installation_cert'] ?? false,
      minorElectricalWorksAttachment:
          _categoryAttachments['minor_electrical_works'],
      isMinorElectricalWorksNA:
          _categoryNA['minor_electrical_works'] ?? false,
      eicrReportsAttachment: _categoryAttachments['eicr_reports'],
      isEicrReportsNA: _categoryNA['eicr_reports'] ?? false,
      patTestingRecordsAttachment:
          _categoryAttachments['pat_testing_records'],
      isPatTestingRecordsNA:
          _categoryNA['pat_testing_records'] ?? false,
      emergencyLightingCertsAttachment:
          _categoryAttachments['emergency_lighting_certs'],
      isEmergencyLightingCertsNA:
          _categoryNA['emergency_lighting_certs'] ?? false,
      buildingRegsComplianceAttachment:
          _categoryAttachments['building_regs_compliance'],
      isBuildingRegsComplianceNA:
          _categoryNA['building_regs_compliance'] ?? false,
      approvalResponsiblePersonName:
          _approvalResponsiblePersonController.text.trim(),
      approvalJobTitle: _approvalJobTitleController.text.trim(),
      approvalProcessExplanation:
          _approvalProcessExplanationController.text.trim(),
      isApprovalNotApplicable: _isApprovalNotApplicable,
      dangerousConditionsProcedure:
          _dangerousConditionsController.text.trim(),
      isDangerousConditionsNotApplicable:
          _isDangerousConditionsNotApplicable,
      standardTimescale: _standardTimescale,
      timescaleAdditionalDetails: _timescaleDetailsController.text.trim(),
      isTimescaleNotApplicable: _isTimescaleNotApplicable,
      recordsRetentionExplanation:
          _recordsRetentionController.text.trim(),
      isRecordsRetentionNotApplicable: _isRecordsRetentionNotApplicable,
      currentStep: step,
      lastSaved: DateTime.now(),
    );
  }

  Future<void> _pickDocument({
    required Function(Map<String, dynamic>) onSelected,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'doc', 'jpg', 'jpeg', 'png'],
        withData: false,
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
                'Unsupported format. Please select PDF or JPG.',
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
      if (target == 'calibration') {
        _calibrationLogAttachment = metadata as Map<String, dynamic>?;
      } else if (target == 'category' && categoryId != null) {
        if (metadata == null) {
          _categoryAttachments.remove(categoryId);
        } else {
          _categoryAttachments[categoryId] = metadata as Map<String, dynamic>;
        }
      }
    });
    _triggerAutoSave();
  }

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

  Future<void> _handleSaveAndContinue() async {
    bool hasErrors = false;
    GlobalKey? firstErrorKey;

    setState(() {
      _q41Error = null;
      _q42Error = null;
      _q44NameError = null;
      _q44TitleError = null;
      _q45Error = null;
      _q46Error = null;
      _q47Error = null;

      // Q41 validation
      if (!_isEquipmentNotApplicable &&
          _equipmentDetailsController.text.trim().isEmpty) {
        _q41Error = 'Please list major testing equipment or select N/A.';
        hasErrors = true;
        firstErrorKey ??= _q41Key;
      }

      // Q42 validation
      if (!_isCalibrationNotApplicable &&
          _calibrationProcessController.text.trim().isEmpty) {
        _q42Error = 'Please describe calibration processes or select N/A.';
        hasErrors = true;
        firstErrorKey ??= _q42Key;
      }

      // Q44 validation
      if (!_isApprovalNotApplicable) {
        if (_approvalResponsiblePersonController.text.trim().isEmpty) {
          _q44NameError = 'Please enter responsible person name.';
          hasErrors = true;
          firstErrorKey ??= _q44Key;
        }
        if (_approvalJobTitleController.text.trim().isEmpty) {
          _q44TitleError = 'Please enter job title.';
          hasErrors = true;
          firstErrorKey ??= _q44Key;
        }
      }

      // Q45 validation
      if (!_isDangerousConditionsNotApplicable &&
          _dangerousConditionsController.text.trim().isEmpty) {
        _q45Error = 'Please describe danger procedure or select N/A.';
        hasErrors = true;
        firstErrorKey ??= _q45Key;
      }

      // Q46 validation
      if (!_isTimescaleNotApplicable && _standardTimescale.trim().isEmpty) {
        _q46Error = 'Please select a standard timescale or select N/A.';
        hasErrors = true;
        firstErrorKey ??= _q46Key;
      }

      // Q47 validation
      if (!_isRecordsRetentionNotApplicable &&
          _recordsRetentionController.text.trim().isEmpty) {
        _q47Error = 'Please explain records retention or select N/A.';
        hasErrors = true;
        firstErrorKey ??= _q47Key;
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
        builder: (_) =>
            ProviderSubcontractorsServiceDeliveryStep(initialDraft: draft),
      ),
    );
  }

  void _showTimescalePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Select Standard Timescale',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              ..._timescaleOptions.map((opt) {
                final isSelected = opt == _standardTimescale;
                return ListTile(
                  title: Text(
                    opt,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? const Color(0xFF0F766E)
                          : const Color(0xFF0F172A),
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF0F766E),
                          size: 20,
                        )
                      : null,
                  onTap: () {
                    setState(() {
                      _standardTimescale = opt;
                      _q46Error = null;
                    });
                    Navigator.of(ctx).pop();
                    _triggerAutoSave();
                  },
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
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
                      // Header with back arrow and STEP 7 OF 8 pill badge
                      VerificationStepHeader(
                        currentStep: 7,
                        totalSteps: 8,
                        title: 'Inspection, Testing & Certification',
                        subtitle:
                            'Provide details regarding your equipment calibration and certification procedures.',
                        showStepPill: true,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 20),

                      // ── Q41: Inspection and Testing Equipment ──
                      _buildQ41Section(),
                      const SizedBox(height: 20),

                      // ── Q42: Equipment Accuracy, Condition and Calibration ──
                      _buildQ42Section(),
                      const SizedBox(height: 20),

                      // ── Q43: Examples of Certificates and Records ──
                      _buildQ43Section(),
                      const SizedBox(height: 20),

                      // ── Q44: Certificate and Report Approval ──
                      _buildQ44Section(),
                      const SizedBox(height: 20),

                      // ── Q45: Dangerous Conditions and Urgent Remedial Work ──
                      _buildQ45Section(),
                      const SizedBox(height: 20),

                      // ── Q46: Certificate and Report Issue Timescales ──
                      _buildQ46Section(),
                      const SizedBox(height: 20),

                      // ── Q47: Records Retention ──
                      _buildQ47Section(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Bottom Action Area (Save & Continue + Save as Draft text button)
            _buildBottomActionArea(),
          ],
        ),
      ),
    );
  }

  // ── Q41 SECTION ──
  Widget _buildQ41Section() {
    return Column(
      key: _q41Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q41'),
        const SizedBox(height: 6),
        _buildQuestionTitle('Inspection and Testing Equipment'),
        const SizedBox(height: 4),
        _buildQuestionSubtitle(
          'List all major testing equipment used by your company for electrical installations.',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _q41Error != null
                  ? const Color(0xFFE11D48)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('provider_input_q41_equipment'),
                controller: _equipmentDetailsController,
                enabled: !_isEquipmentNotApplicable,
                minLines: 4,
                maxLines: 8,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: _isEquipmentNotApplicable
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'Enter equipment details...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: _isEquipmentNotApplicable
                      ? const Color(0xFFF1F5F9)
                      : Colors.white,
                  contentPadding: const EdgeInsets.all(12),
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
                    borderSide: const BorderSide(
                      color: Color(0xFF0F766E),
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (_) {
                  if (_q41Error != null) setState(() => _q41Error = null);
                  _triggerAutoSave();
                },
              ),
              if (_q41Error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _q41Error!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE11D48),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _buildCheckboxRow(
                key: const Key('provider_checkbox_q41_na'),
                value: _isEquipmentNotApplicable,
                label: 'N/A - No testing equipment held',
                onChanged: (val) {
                  setState(() {
                    _isEquipmentNotApplicable = val;
                    if (val) _q41Error = null;
                  });
                  _triggerAutoSave();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Q42 SECTION ──
  Widget _buildQ42Section() {
    return Column(
      key: _q42Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q42'),
        const SizedBox(height: 6),
        _buildQuestionTitle('Equipment Accuracy, Condition and Calibration'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _q42Error != null
                  ? const Color(0xFFE11D48)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('provider_input_q42_calibration'),
                controller: _calibrationProcessController,
                enabled: !_isCalibrationNotApplicable,
                minLines: 3,
                maxLines: 6,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: _isCalibrationNotApplicable
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'Describe your calibration processes...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  filled: true,
                  fillColor: _isCalibrationNotApplicable
                      ? const Color(0xFFF1F5F9)
                      : Colors.white,
                  contentPadding: const EdgeInsets.all(12),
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
                    borderSide: const BorderSide(
                      color: Color(0xFF0F766E),
                      width: 1.5,
                    ),
                  ),
                ),
                onChanged: (_) {
                  if (_q42Error != null) setState(() => _q42Error = null);
                  _triggerAutoSave();
                },
              ),
              if (_q42Error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _q42Error!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE11D48),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Upload Calibration Logs Box
              _buildUploadCalibrationLogsBox(),
              const SizedBox(height: 12),

              _buildCheckboxRow(
                key: const Key('provider_checkbox_q42_na'),
                value: _isCalibrationNotApplicable,
                label: 'N/A',
                onChanged: (val) {
                  setState(() {
                    _isCalibrationNotApplicable = val;
                    if (val) _q42Error = null;
                  });
                  _triggerAutoSave();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadCalibrationLogsBox() {
    if (_calibrationLogAttachment != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF86EFAC)),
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
                children: [
                  Text(
                    _calibrationLogAttachment!['name']?.toString() ??
                        'Calibration_Logs.pdf',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  if (_calibrationLogAttachment!['sizeInBytes'] != null)
                    Text(
                      _formatFileSize(
                        _calibrationLogAttachment!['sizeInBytes'] as int,
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                ],
              ),
            ),
            GestureDetector(
              key: const Key('provider_btn_remove_calibration_log'),
              onTap: () {
                setState(() => _calibrationLogAttachment = null);
                _triggerAutoSave();
              },
              child: const Icon(
                Icons.close_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      key: const Key('provider_upload_q42_calibration'),
      onTap: _isCalibrationNotApplicable
          ? null
          : () {
              _pickDocument(
                onSelected: (meta) => _calibrationLogAttachment = meta,
              );
            },
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: const Color(0xFFCBD5E1),
          strokeWidth: 1.0,
          radius: 12.0,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFCCFBEF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  color: Color(0xFF0F766E),
                  size: 24,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Upload Calibration Logs',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'PDF, JPG up to 10MB',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Q43 SECTION ──
  Widget _buildQ43Section() {
    return Column(
      key: _q43Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q43'),
        const SizedBox(height: 6),
        _buildQuestionTitle('Examples of Certificates and Records'),
        const SizedBox(height: 4),
        _buildQuestionSubtitle(
          'Please upload recent examples for each of the following categories.',
        ),
        const SizedBox(height: 12),
        ..._q43Categories.map((cat) => _buildQ43CategoryCard(cat)),
      ],
    );
  }

  Widget _buildQ43CategoryCard(Q43Category cat) {
    final attachment = _categoryAttachments[cat.key];
    final isNA = _categoryNA[cat.key] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat.title,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    _buildCheckboxRow(
                      key: Key('provider_q43_na_${cat.key}'),
                      value: isNA,
                      label: 'N/A',
                      onChanged: (val) {
                        setState(() {
                          _categoryNA[cat.key] = val;
                        });
                        _triggerAutoSave();
                      },
                    ),
                  ],
                ),
              ),
              GestureDetector(
                key: Key('provider_q43_upload_${cat.key}'),
                onTap: isNA
                    ? null
                    : () {
                        _pickDocument(
                          onSelected: (meta) {
                            setState(() {
                              _categoryAttachments[cat.key] = meta;
                            });
                          },
                        );
                      },
                child: Opacity(
                  opacity: isNA ? 0.35 : 1.0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE6F7F5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Color(0xFF0F766E),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (attachment != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                    size: 18,
                  ),
                  const SizedBox(width: 8),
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
                    key: Key('provider_q43_remove_${cat.key}'),
                    onTap: () {
                      setState(() {
                        _categoryAttachments.remove(cat.key);
                      });
                      _triggerAutoSave();
                    },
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
      ),
    );
  }

  // ── Q44 SECTION ──
  Widget _buildQ44Section() {
    return Column(
      key: _q44Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q44'),
        const SizedBox(height: 6),
        _buildQuestionTitle('Certificate and Report Approval'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: (_q44NameError != null || _q44TitleError != null)
                  ? const Color(0xFFE11D48)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel('Responsible Person Name'),
              const SizedBox(height: 6),
              TextField(
                key: const Key('provider_input_q44_name'),
                controller: _approvalResponsiblePersonController,
                enabled: !_isApprovalNotApplicable,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _fieldInputDecoration(hint: 'John Doe'),
                onChanged: (_) {
                  if (_q44NameError != null) {
                    setState(() => _q44NameError = null);
                  }
                  _triggerAutoSave();
                },
              ),
              if (_q44NameError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _q44NameError!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE11D48),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              _buildFieldLabel('Job Title'),
              const SizedBox(height: 6),
              TextField(
                key: const Key('provider_input_q44_job_title'),
                controller: _approvalJobTitleController,
                enabled: !_isApprovalNotApplicable,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _fieldInputDecoration(hint: 'Senior Engineer'),
                onChanged: (_) {
                  if (_q44TitleError != null) {
                    setState(() => _q44TitleError = null);
                  }
                  _triggerAutoSave();
                },
              ),
              if (_q44TitleError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _q44TitleError!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE11D48),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              _buildFieldLabel('Explanation of approval process'),
              const SizedBox(height: 6),
              TextField(
                key: const Key('provider_input_q44_process'),
                controller: _approvalProcessExplanationController,
                enabled: !_isApprovalNotApplicable,
                minLines: 3,
                maxLines: 6,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _fieldInputDecoration(
                  hint: 'Describe your approval process...',
                ),
                onChanged: (_) => _triggerAutoSave(),
              ),
              const SizedBox(height: 14),

              _buildCheckboxRow(
                key: const Key('provider_checkbox_q44_na'),
                value: _isApprovalNotApplicable,
                label: 'N/A',
                onChanged: (val) {
                  setState(() {
                    _isApprovalNotApplicable = val;
                    if (val) {
                      _q44NameError = null;
                      _q44TitleError = null;
                    }
                  });
                  _triggerAutoSave();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Q45 SECTION ──
  Widget _buildQ45Section() {
    return Column(
      key: _q45Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q45'),
        const SizedBox(height: 6),
        _buildQuestionTitle(
          'Dangerous Conditions and Urgent Remedial Work',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _q45Error != null
                  ? const Color(0xFFE11D48)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel('Procedure details'),
              const SizedBox(height: 6),
              TextField(
                key: const Key('provider_input_q45_procedure'),
                controller: _dangerousConditionsController,
                enabled: !_isDangerousConditionsNotApplicable,
                minLines: 4,
                maxLines: 8,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _fieldInputDecoration(
                  hint:
                      'Describe action taken when immediate danger is detected...',
                ),
                onChanged: (_) {
                  if (_q45Error != null) setState(() => _q45Error = null);
                  _triggerAutoSave();
                },
              ),
              if (_q45Error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _q45Error!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE11D48),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              _buildCheckboxRow(
                key: const Key('provider_checkbox_q45_na'),
                value: _isDangerousConditionsNotApplicable,
                label: 'N/A',
                onChanged: (val) {
                  setState(() {
                    _isDangerousConditionsNotApplicable = val;
                    if (val) _q45Error = null;
                  });
                  _triggerAutoSave();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Q46 SECTION ──
  Widget _buildQ46Section() {
    return Column(
      key: _q46Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q46'),
        const SizedBox(height: 6),
        _buildQuestionTitle('Certificate and Report Issue Timescales'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _q46Error != null
                  ? const Color(0xFFE11D48)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldLabel('Standard Timescale'),
              const SizedBox(height: 6),
              GestureDetector(
                key: const Key('provider_picker_q46_timescale'),
                onTap: _isTimescaleNotApplicable ? null : _showTimescalePicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _isTimescaleNotApplicable
                        ? const Color(0xFFF1F5F9)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _standardTimescale,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: _isTimescaleNotApplicable
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF0F172A),
                        ),
                      ),
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: Color(0xFF64748B),
                      ),
                    ],
                  ),
                ),
              ),
              if (_q46Error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _q46Error!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE11D48),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              _buildFieldLabel('Additional Details'),
              const SizedBox(height: 6),
              TextField(
                key: const Key('provider_input_q46_details'),
                controller: _timescaleDetailsController,
                enabled: !_isTimescaleNotApplicable,
                minLines: 3,
                maxLines: 6,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _fieldInputDecoration(
                  hint: 'Elaborate on specific service level agreements...',
                ),
                onChanged: (_) => _triggerAutoSave(),
              ),
              const SizedBox(height: 14),

              _buildCheckboxRow(
                key: const Key('provider_checkbox_q46_na'),
                value: _isTimescaleNotApplicable,
                label: 'N/A',
                onChanged: (val) {
                  setState(() {
                    _isTimescaleNotApplicable = val;
                    if (val) _q46Error = null;
                  });
                  _triggerAutoSave();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Q47 SECTION ──
  Widget _buildQ47Section() {
    return Column(
      key: _q47Key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q47'),
        const SizedBox(height: 6),
        _buildQuestionTitle('Records Retention'),
        const SizedBox(height: 4),
        _buildQuestionSubtitle(
          'Explain how and for how long records are securely stored.',
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _q47Error != null
                  ? const Color(0xFFE11D48)
                  : const Color(0xFFE2E8F0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const Key('provider_input_q47_retention'),
                controller: _recordsRetentionController,
                enabled: !_isRecordsRetentionNotApplicable,
                minLines: 4,
                maxLines: 8,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _fieldInputDecoration(
                  hint: 'e.g., Digital cloud storage for 6 years...',
                ),
                onChanged: (_) {
                  if (_q47Error != null) setState(() => _q47Error = null);
                  _triggerAutoSave();
                },
              ),
              if (_q47Error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _q47Error!,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFE11D48),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 14),

              _buildCheckboxRow(
                key: const Key('provider_checkbox_q47_na'),
                value: _isRecordsRetentionNotApplicable,
                label: 'N/A',
                onChanged: (val) {
                  setState(() {
                    _isRecordsRetentionNotApplicable = val;
                    if (val) _q47Error = null;
                  });
                  _triggerAutoSave();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── SHARED WIDGET HELPERS ──
  Widget _buildQuestionNumber(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF0F766E),
      ),
    );
  }

  Widget _buildQuestionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF0F172A),
        height: 1.3,
      ),
    );
  }

  Widget _buildQuestionSubtitle(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 12.5,
        color: const Color(0xFF64748B),
        height: 1.4,
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF334155),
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

  InputDecoration _fieldInputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: Colors.white,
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

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  // ── FIXED BOTTOM ACTION AREA ──
  Widget _buildBottomActionArea() {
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              key: const Key('provider_btn_save_continue'),
              onPressed: _handleSaveAndContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Save & Continue',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            key: const Key('provider_btn_save_draft'),
            onPressed: _handleSaveAsDraft,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Save as Draft',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom painter for dashed borders in upload boxes.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  static const double _gap = 4.0;
  static const double _dash = 6.0;

  _DashedBorderPainter({
    this.color = const Color(0xFFCBD5E1),
    this.strokeWidth = 1.0,
    this.radius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final length = (distance + _dash < metric.length)
            ? _dash
            : metric.length - distance;
        final extractPath = metric.extractPath(distance, distance + length);
        canvas.drawPath(extractPath, paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.radius != radius;
}
