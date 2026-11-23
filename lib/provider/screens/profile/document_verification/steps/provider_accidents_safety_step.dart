import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../../../../widgets/verification_progress_indicator.dart';
import '../../../../widgets/verification_step_header.dart';
import 'provider_inspection_certification_step.dart';

/// Step 6 of the 8-step Provider Document Verification workflow:
/// Accidents & Safety Record.
/// Features Q36 (Accident/injury records with dynamic incident cards),
/// Q37 (RIDDOR reports), Q38 (Enforcement actions),
/// Q39 (Ongoing investigations), and Q40 (Near misses & lessons learned).
class ProviderAccidentsSafetyStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderAccidentsSafetyStep({
    super.key,
    this.initialDraft,
  });

  @override
  State<ProviderAccidentsSafetyStep> createState() =>
      ProviderAccidentsSafetyStepState();
}

/// State class exposed for widget testing
class ProviderAccidentsSafetyStepState
    extends State<ProviderAccidentsSafetyStep> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // ── Q36: ACCIDENTS & INJURIES ──
  String _hasAccidentsReported = 'Yes'; // 'Yes', 'No'
  final List<SafetyIncidentRecord> _incidents = [];
  final Map<String, TextEditingController> _dateControllers = {};
  final Map<String, TextEditingController> _detailsControllers = {};
  final Map<String, TextEditingController> _correctiveControllers = {};

  // ── Q37: RIDDOR REPORTS ──
  String _hasRiddorReports = 'No'; // 'Yes', 'No'
  late final TextEditingController _riddorDetailsController;

  // ── Q38: ENFORCEMENT ACTIONS ──
  String _hasEnforcementActions = 'No'; // 'Yes', 'No'
  late final TextEditingController _enforcementDetailsController;

  // ── Q39: ONGOING INVESTIGATIONS ──
  String _hasOngoingInvestigations = 'No'; // 'Yes', 'No'
  late final TextEditingController _investigationDetailsController;

  // ── Q40: NEAR MISSES & LESSONS LEARNED ──
  late final TextEditingController _nearMissesController;

  // Central Draft & Auto-Save
  ProviderVerificationDraft? _currentDraft;
  Timer? _autoSaveDebounce;

  @override
  void initState() {
    super.initState();
    _riddorDetailsController = TextEditingController();
    _enforcementDetailsController = TextEditingController();
    _investigationDetailsController = TextEditingController();
    _nearMissesController = TextEditingController();

    _loadInitialDraft();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();
    _scrollController.dispose();

    _riddorDetailsController.dispose();
    _enforcementDetailsController.dispose();
    _investigationDetailsController.dispose();
    _nearMissesController.dispose();

    for (final c in _dateControllers.values) {
      c.dispose();
    }
    for (final c in _detailsControllers.values) {
      c.dispose();
    }
    for (final c in _correctiveControllers.values) {
      c.dispose();
    }

    super.dispose();
  }

  void _syncIncidentControllers() {
    for (final inc in _incidents) {
      if (!_dateControllers.containsKey(inc.id)) {
        _dateControllers[inc.id] = TextEditingController(text: inc.date);
      }
      if (!_detailsControllers.containsKey(inc.id)) {
        _detailsControllers[inc.id] = TextEditingController(text: inc.details);
      }
      if (!_correctiveControllers.containsKey(inc.id)) {
        _correctiveControllers[inc.id] =
            TextEditingController(text: inc.correctiveActions);
      }
    }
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
        _hasAccidentsReported = draft!.hasAccidentsReported.isNotEmpty
            ? draft.hasAccidentsReported
            : 'Yes';

        _incidents.clear();
        if (draft.incidents.isNotEmpty) {
          _incidents.addAll(draft.incidents);
        } else if (_hasAccidentsReported == 'Yes') {
          // Pre-populate reference screenshot 1 example
          _incidents.add(
            const SafetyIncidentRecord(
              id: 'incident_initial_1',
              date: '11/14/2023',
              details:
                  'Minor slip and fall in the warehouse area resulting in a sprained ankle.',
              correctiveActions:
                  'Installed non-slip mats and updated floor cleaning schedule.',
            ),
          );
        }

        _syncIncidentControllers();

        _hasRiddorReports = draft.hasRiddorReports.isNotEmpty
            ? draft.hasRiddorReports
            : 'No';
        _riddorDetailsController.text = draft.riddorDetails;

        _hasEnforcementActions = draft.hasEnforcementActions.isNotEmpty
            ? draft.hasEnforcementActions
            : 'No';
        _enforcementDetailsController.text = draft.enforcementDetails;

        _hasOngoingInvestigations = draft.hasOngoingInvestigations.isNotEmpty
            ? draft.hasOngoingInvestigations
            : 'No';
        _investigationDetailsController.text = draft.investigationDetails;

        _nearMissesController.text = draft.nearMissesLessonsLearned;
      });
    }
  }

  ProviderVerificationDraft _buildCurrentDraft({int step = 6}) {
    final base = _currentDraft ?? ProviderVerificationDraft.empty();

    final updatedIncidents = _incidents.map((inc) {
      final date = _dateControllers[inc.id]?.text.trim() ?? inc.date;
      final details = _detailsControllers[inc.id]?.text.trim() ?? inc.details;
      final corr =
          _correctiveControllers[inc.id]?.text.trim() ?? inc.correctiveActions;
      return inc.copyWith(
        date: date,
        details: details,
        correctiveActions: corr,
      );
    }).toList();

    return base.copyWith(
      hasAccidentsReported: _hasAccidentsReported,
      incidents: updatedIncidents,
      hasRiddorReports: _hasRiddorReports,
      riddorDetails: _riddorDetailsController.text.trim(),
      hasEnforcementActions: _hasEnforcementActions,
      enforcementDetails: _enforcementDetailsController.text.trim(),
      hasOngoingInvestigations: _hasOngoingInvestigations,
      investigationDetails: _investigationDetailsController.text.trim(),
      nearMissesLessonsLearned: _nearMissesController.text.trim(),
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

  void _addIncident() {
    final id = 'incident_${DateTime.now().millisecondsSinceEpoch}';
    final newIncident = SafetyIncidentRecord(id: id);
    setState(() {
      _incidents.add(newIncident);
      _dateControllers[id] = TextEditingController();
      _detailsControllers[id] = TextEditingController();
      _correctiveControllers[id] = TextEditingController();
    });
    _triggerAutoSave();
  }

  void _removeIncident(int index) {
    if (index >= 0 && index < _incidents.length) {
      final removed = _incidents[index];
      setState(() {
        _incidents.removeAt(index);
        _dateControllers.remove(removed.id)?.dispose();
        _detailsControllers.remove(removed.id)?.dispose();
        _correctiveControllers.remove(removed.id)?.dispose();
      });
      _triggerAutoSave();
    }
  }

  Future<void> _selectIncidentDate(TextEditingController controller) async {
    DateTime initialDate = DateTime.now();
    final parts = controller.text.trim().split('/');
    if (parts.length == 3) {
      final p1 = int.tryParse(parts[0]);
      final p2 = int.tryParse(parts[1]);
      final p3 = int.tryParse(parts[2]);
      if (p1 != null && p2 != null && p3 != null) {
        if (p1 > 12) {
          // DD/MM/YYYY
          initialDate = DateTime(p3, p2, p1);
        } else {
          // MM/DD/YYYY
          initialDate = DateTime(p3, p1, p2);
        }
      }
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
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
      final monthStr = picked.month.toString().padLeft(2, '0');
      final dayStr = picked.day.toString().padLeft(2, '0');
      final formatted = '$monthStr/$dayStr/${picked.year}';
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
      // Scroll to the first error
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );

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

    final draft = _buildCurrentDraft(step: 7);
    _currentDraft = draft;
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderInspectionCertificationStep(initialDraft: draft),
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
                      // Header with back arrow and STEP 6 OF 8 pill badge
                      VerificationStepHeader(
                        currentStep: 6,
                        totalSteps: 8,
                        title: 'Accidents & Safety Record',
                        subtitle:
                            "Tell us about your company's accident history, reporting and safety improvements.",
                        showStepPill: true,
                        showStepTextBelowTitle: false,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 14),

                      // Progress Indicator (Step 6 of 8)
                      const VerificationProgressIndicator(
                        currentStep: 6,
                        totalSteps: 8,
                      ),
                      const SizedBox(height: 20),

                      // ── Q36: ACCIDENTS & INJURIES ──
                      _buildQ36Section(),
                      const SizedBox(height: 20),

                      // ── Q37: RIDDOR REPORTS ──
                      _buildQ37Section(),
                      const SizedBox(height: 20),

                      // ── Q38: ENFORCEMENT ACTIONS ──
                      _buildQ38Section(),
                      const SizedBox(height: 20),

                      // ── Q39: ONGOING INVESTIGATIONS ──
                      _buildQ39Section(),
                      const SizedBox(height: 20),

                      // ── Q40: NEAR MISSES & LESSONS LEARNED ──
                      _buildQ40Section(),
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

  // ── Q36 SECTION ──
  Widget _buildQ36Section() {
    final isYes = _hasAccidentsReported == 'Yes';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q36'),
        const SizedBox(height: 6),
        _buildQuestionTitle(
          'Have there been any accidents, injuries, or occupational ill health reported in the last 3 years?',
        ),
        const SizedBox(height: 12),
        _buildYesNoControl(
          selected: _hasAccidentsReported,
          onChanged: (val) {
            setState(() {
              _hasAccidentsReported = val;
              if (val == 'Yes' && _incidents.isEmpty) {
                _addIncident();
              }
            });
            _triggerAutoSave();
          },
          prefixKey: 'provider_q36',
        ),
        if (isYes) ...[
          const SizedBox(height: 14),
          ..._incidents.asMap().entries.map((entry) {
            final index = entry.key;
            final incident = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildIncidentCard(index, incident),
            );
          }),
          const SizedBox(height: 4),

          // Info Note
          Row(
            children: [
              const Icon(
                Icons.info_rounded,
                size: 15,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Do not include personally identifying information.',
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: const Color(0xFF64748B),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Add Another Incident Button
          GestureDetector(
            key: const Key('provider_btn_add_incident'),
            behavior: HitTestBehavior.opaque,
            onTap: _addIncident,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF86EFAC),
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_rounded,
                    size: 18,
                    color: Color(0xFF0F766E),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Add another incident',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F766E),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIncidentCard(int index, SafetyIncidentRecord incident) {
    final dateCtrl = _dateControllers[incident.id] ??
        TextEditingController(text: incident.date);
    final detailsCtrl = _detailsControllers[incident.id] ??
        TextEditingController(text: incident.details);
    final corrCtrl = _correctiveControllers[incident.id] ??
        TextEditingController(text: incident.correctiveActions);

    return Container(
      key: Key('provider_card_incident_$index'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: INCIDENT #N + Delete Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'INCIDENT #${index + 1}',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                  letterSpacing: 0.5,
                ),
              ),
              GestureDetector(
                key: Key('provider_btn_delete_incident_$index'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _removeIncident(index),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFEF4444),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // DATE
          _buildFieldLabel('DATE'),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => _selectIncidentDate(dateCtrl),
            child: AbsorbPointer(
              child: TextFormField(
                key: Key('provider_input_incident_date_$index'),
                controller: dateCtrl,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF0F172A),
                ),
                decoration: _inputDecoration(
                  hintText: '11/14/2023',
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                ),
                validator: (val) {
                  if (_hasAccidentsReported == 'Yes' &&
                      (val == null || val.trim().isEmpty)) {
                    return 'Date is required';
                  }
                  return null;
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // DETAILS
          _buildFieldLabel('DETAILS'),
          const SizedBox(height: 6),
          TextFormField(
            key: Key('provider_input_incident_details_$index'),
            controller: detailsCtrl,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: 'Describe the incident...',
            ),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (_hasAccidentsReported == 'Yes' &&
                  (val == null || val.trim().isEmpty)) {
                return 'Incident details are required';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // CORRECTIVE ACTIONS
          _buildFieldLabel('CORRECTIVE ACTIONS'),
          const SizedBox(height: 6),
          TextFormField(
            key: Key('provider_input_incident_corrective_$index'),
            controller: corrCtrl,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: 'Describe corrective actions taken...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ),
    );
  }

  // ── Q37 SECTION ──
  Widget _buildQ37Section() {
    final isYes = _hasRiddorReports == 'Yes';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q37'),
        const SizedBox(height: 6),
        _buildQuestionTitle(
          'Has your company submitted any RIDDOR reports in the last 3 years?',
        ),
        const SizedBox(height: 12),
        _buildYesNoControl(
          selected: _hasRiddorReports,
          onChanged: (val) {
            setState(() => _hasRiddorReports = val);
            _triggerAutoSave();
          },
          prefixKey: 'provider_q37',
        ),
        if (isYes) ...[
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('provider_input_riddor_details'),
            controller: _riddorDetailsController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: 'Provide RIDDOR reference and summary...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ],
    );
  }

  // ── Q38 SECTION ──
  Widget _buildQ38Section() {
    final isYes = _hasEnforcementActions == 'Yes';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q38'),
        const SizedBox(height: 6),
        _buildQuestionTitle(
          'Has your company faced any Health & Safety enforcement actions (e.g., Improvement Notices)?',
        ),
        const SizedBox(height: 12),
        _buildYesNoControl(
          selected: _hasEnforcementActions,
          onChanged: (val) {
            setState(() => _hasEnforcementActions = val);
            _triggerAutoSave();
          },
          prefixKey: 'provider_q38',
        ),
        if (isYes) ...[
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('provider_input_enforcement_details'),
            controller: _enforcementDetailsController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: 'Describe the notice, authority and resolution...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ],
    );
  }

  // ── Q39 SECTION ──
  Widget _buildQ39Section() {
    final isYes = _hasOngoingInvestigations == 'Yes';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q39'),
        const SizedBox(height: 6),
        _buildQuestionTitle(
          'Are there any ongoing Health & Safety investigations involving your company?',
        ),
        const SizedBox(height: 12),
        _buildYesNoControl(
          selected: _hasOngoingInvestigations,
          onChanged: (val) {
            setState(() => _hasOngoingInvestigations = val);
            _triggerAutoSave();
          },
          prefixKey: 'provider_q39',
        ),
        if (isYes) ...[
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('provider_input_investigation_details'),
            controller: _investigationDetailsController,
            maxLines: 3,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: 'Describe the scope and current status...',
            ),
            onChanged: (_) => _triggerAutoSave(),
          ),
        ],
      ],
    );
  }

  // ── Q40 SECTION ──
  Widget _buildQ40Section() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildQuestionNumber('Q40'),
        const SizedBox(height: 6),
        Text(
          'Near Misses and Lessons Learned',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Describe how near misses are recorded, investigated, reviewed and communicated across the organization.',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: const Color(0xFF64748B),
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          key: const Key('provider_input_q40_near_misses'),
          controller: _nearMissesController,
          minLines: 4,
          maxLines: 6,
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF0F172A),
          ),
          decoration: _inputDecoration(
            hintText: 'Enter details here...',
          ),
          onChanged: (_) => _triggerAutoSave(),
        ),
      ],
    );
  }

  // ── BOTTOM ACTION AREA ──
  Widget _buildBottomActionArea() {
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
          // Save & Continue (Full-width teal button)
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
          const SizedBox(height: 12),

          // Save as Draft (Centered text button matching screenshot 2)
          GestureDetector(
            key: const Key('provider_btn_save_draft'),
            behavior: HitTestBehavior.opaque,
            onTap: _handleSaveAsDraft,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Save as Draft',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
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

  Widget _buildQuestionNumber(String q) {
    return Text(
      q,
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
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF0F172A),
        height: 1.35,
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF64748B),
        letterSpacing: 0.5,
      ),
    );
  }

  /// Two-option segmented control matching the green checkmark pattern from reference screenshots
  Widget _buildYesNoControl({
    required String selected,
    required ValueChanged<String> onChanged,
    required String prefixKey,
  }) {
    final options = ['Yes', 'No'];

    return Row(
      children: options.map((opt) {
        final isSelected = selected == opt;
        final slug = opt.toLowerCase();

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              key: Key('${prefixKey}_$slug'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(opt),
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFECFDF5) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF0F766E)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isSelected) ...[
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: Color(0xFF0F766E),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      opt,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF0F766E)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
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

