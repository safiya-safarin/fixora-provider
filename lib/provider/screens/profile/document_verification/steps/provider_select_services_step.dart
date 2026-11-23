import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../../../../widgets/verification_progress_indicator.dart';
import '../../../../widgets/verification_section_card.dart';
import '../../../../widgets/verification_step_header.dart';
import 'provider_technical_competence_step.dart';

/// Step 2 of the 8-step Provider Document Verification workflow: Select Services.
/// Features Electrical Services checkbox list, Other Provider Services 2-column icon grid,
/// Work Type single selection synchronized with Step 1, dynamic service detail cards,
/// dynamic services-count badge, auto-save draft persistence, and fixed bottom actions.
class ProviderSelectServicesStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderSelectServicesStep({
    super.key,
    this.initialDraft,
  });

  @override
  State<ProviderSelectServicesStep> createState() =>
      _ProviderSelectServicesStepState();
}

class _ProviderSelectServicesStepState
    extends State<ProviderSelectServicesStep> {
  final _formKey = GlobalKey<FormState>();

  // ── ELECTRICAL SERVICES ──
  final List<String> _electricalServiceOptions = const [
    'Electrical installations and rewiring',
    'Repairs and maintenance',
    'Electrical Installation Condition Reports (EICRs)',
    'Portable Appliance Testing (PAT)',
    'Emergency lighting installation and testing',
    'EV charging installations',
    'Other electrical services',
  ];

  final Set<String> _selectedElectricalServices = {};

  // ── OTHER PROVIDER SERVICES ──
  final List<Map<String, dynamic>> _otherServiceOptions = const [
    {'name': 'Plumbing', 'icon': Icons.plumbing_rounded},
    {'name': 'HVAC', 'icon': Icons.air_rounded},
    {'name': 'Cleaning', 'icon': Icons.cleaning_services_outlined},
    {'name': 'Landscaping', 'icon': Icons.park_outlined},
    {'name': 'Painting', 'icon': Icons.format_paint_outlined},
    {'name': 'Security', 'icon': Icons.shield_outlined},
  ];

  final Set<String> _selectedOtherServices = {};

  // ── WORK TYPE ──
  // 'Domestic', 'Commercial', 'Both'
  String _selectedWorkType = 'Both';

  // ── SERVICE DETAILS ──
  // Holds experience years & description controllers per service
  final Map<String, TextEditingController> _experienceControllers = {};
  final Map<String, TextEditingController> _descriptionControllers = {};

  // Base draft state to preserve Step 1 fields
  ProviderVerificationDraft? _currentDraft;
  Timer? _autoSaveDebounce;

  @override
  void initState() {
    super.initState();
    _loadInitialDraft();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();
    for (final c in _experienceControllers.values) {
      c.dispose();
    }
    for (final c in _descriptionControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _getExperienceController(String service, [String initialVal = '']) {
    return _experienceControllers.putIfAbsent(
      service,
      () => TextEditingController(text: initialVal),
    );
  }

  TextEditingController _getDescriptionController(String service, [String initialVal = '']) {
    return _descriptionControllers.putIfAbsent(
      service,
      () => TextEditingController(text: initialVal),
    );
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
        _selectedWorkType = draft!.workType.isNotEmpty ? draft.workType : 'Both';

        // Restore electrical services
        if (draft.selectedElectricalServices.isNotEmpty) {
          _selectedElectricalServices.addAll(draft.selectedElectricalServices);
        } else if (draft.selectedServices.isNotEmpty) {
          // Fallback from Step 1 selections if applicable
          for (final s in draft.selectedServices) {
            if (_electricalServiceOptions.contains(s)) {
              _selectedElectricalServices.add(s);
            }
          }
        }

        // Restore other services
        if (draft.selectedOtherServices.isNotEmpty) {
          _selectedOtherServices.addAll(draft.selectedOtherServices);
        } else if (draft.selectedServices.isNotEmpty) {
          for (final s in draft.selectedServices) {
            for (final opt in _otherServiceOptions) {
              if (opt['name'] == s) {
                _selectedOtherServices.add(s);
              }
            }
          }
        }

        // Restore experience & descriptions
        draft.serviceExperiences.forEach((service, val) {
          _getExperienceController(service, val.toString());
        });
        draft.serviceDescriptions.forEach((service, desc) {
          _getDescriptionController(service, desc);
        });
      });
    }
  }

  int get _totalSelectedServicesCount =>
      _selectedElectricalServices.length + _selectedOtherServices.length;

  ProviderVerificationDraft _buildCurrentDraft({int step = 2}) {
    final base = _currentDraft ?? ProviderVerificationDraft.empty();

    final experiences = <String, dynamic>{};
    for (final entry in _experienceControllers.entries) {
      final val = entry.value.text.trim();
      if (val.isNotEmpty) {
        experiences[entry.key] = int.tryParse(val) ?? val;
      }
    }

    final descriptions = <String, String>{};
    for (final entry in _descriptionControllers.entries) {
      final val = entry.value.text.trim();
      if (val.isNotEmpty) {
        descriptions[entry.key] = val;
      }
    }

    final allSelectedServices = {
      ..._selectedElectricalServices,
      ..._selectedOtherServices,
    }.toList();

    return base.copyWith(
      workType: _selectedWorkType,
      selectedElectricalServices: _selectedElectricalServices.toList(),
      selectedOtherServices: _selectedOtherServices.toList(),
      selectedServices: allSelectedServices,
      serviceExperiences: experiences,
      serviceDescriptions: descriptions,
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
    if (_totalSelectedServicesCount == 0) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select at least one service.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please check the information entered.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    // Persist draft with step 3
    final draft = _buildCurrentDraft(step: 3);
    _currentDraft = draft;
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderTechnicalCompetenceStep(initialDraft: draft),
      ),
    );
  }

  void _toggleElectricalService(String service) {
    setState(() {
      if (_selectedElectricalServices.contains(service)) {
        _selectedElectricalServices.remove(service);
      } else {
        _selectedElectricalServices.add(service);
      }
    });
    _triggerAutoSave();
  }

  void _toggleOtherService(String service) {
    setState(() {
      if (_selectedOtherServices.contains(service)) {
        _selectedOtherServices.remove(service);
      } else {
        _selectedOtherServices.add(service);
      }
    });
    _triggerAutoSave();
  }

  @override
  Widget build(BuildContext context) {
    final count = _totalSelectedServicesCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3), // Pale green from screenshots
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
                      // Header with back arrow and STEP 2 OF 8 pill badge
                      VerificationStepHeader(
                        currentStep: 2,
                        totalSteps: 8,
                        title: 'Select Services',
                        subtitle:
                            'Choose every service your company can provide.',
                        showStepPill: true,
                        showStepTextBelowTitle: false,
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 14),

                      // Progress Indicator (Step 2 of 8)
                      const VerificationProgressIndicator(
                        currentStep: 2,
                        totalSteps: 8,
                      ),
                      const SizedBox(height: 16),

                      // Summary Badge: "X services selected"
                      _buildSummaryBadge(count),
                      const SizedBox(height: 18),

                      // 1. Electrical Services Card
                      _buildElectricalServicesCard(),
                      const SizedBox(height: 18),

                      // 2. Other Provider Services Card
                      _buildOtherProviderServicesCard(),
                      const SizedBox(height: 18),

                      // 3. Work Type Selection Card
                      _buildWorkTypeCard(),
                      const SizedBox(height: 18),

                      // 4. Selected Service Details Cards (e.g. Repairs and maintenance)
                      ..._buildSelectedServiceDetailCards(),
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

  // ── SUMMARY BADGE ──
  Widget _buildSummaryBadge(int count) {
    final text = '$count ${count == 1 ? 'service' : 'services'} selected';

    return Container(
      key: const Key('provider_services_summary_badge'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FDF9), // Very pale mint / soft off-white
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFFF59E0B), // Signature amber/orange dot
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  // ── 1. ELECTRICAL SERVICES CARD ──
  Widget _buildElectricalServicesCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_electrical_services'),
      title: 'Electrical Services',
      child: Column(
        children: _electricalServiceOptions.map((service) {
          final isSelected = _selectedElectricalServices.contains(service);
          final slug = service.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              key: Key('provider_electrical_service_$slug'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _toggleElectricalService(service),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFEBF8F5) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF14B8A6)
                        : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        key: Key('provider_checkbox_electrical_$slug'),
                        value: isSelected,
                        activeColor: const Color(0xFF0F766E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (_) => _toggleElectricalService(service),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        service,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? const Color(0xFF0F766E)
                              : const Color(0xFF334155),
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── 2. OTHER PROVIDER SERVICES CARD ──
  Widget _buildOtherProviderServicesCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_other_services'),
      title: 'Other Provider Services',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tileWidth = (constraints.maxWidth - 12) / 2;

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _otherServiceOptions.map((opt) {
              final name = opt['name'] as String;
              final icon = opt['icon'] as IconData;
              final isSelected = _selectedOtherServices.contains(name);
              final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

              return GestureDetector(
                key: Key('provider_other_service_tile_$slug'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _toggleOtherService(name),
                child: Container(
                  width: tileWidth,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFEBF8F5) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF0F766E)
                          : const Color(0xFFE2E8F0),
                      width: isSelected ? 1.5 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: const Color(0xFF0F766E),
                        size: 26,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        name,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected
                              ? const Color(0xFF0F766E)
                              : const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  // ── 3. WORK TYPE CARD ──
  Widget _buildWorkTypeCard() {
    final options = const ['Domestic', 'Commercial', 'Both'];

    return Container(
      key: const Key('provider_card_work_type_step2'),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What type of work does your company undertake?',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: options.map((opt) {
              final isSelected = _selectedWorkType == opt;
              final slug = opt.toLowerCase();

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    key: Key('provider_work_type_$slug'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() => _selectedWorkType = opt);
                      _triggerAutoSave();
                    },
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF0F766E)
                            : Colors.white,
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
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── 4. SELECTED SERVICE DETAIL CARDS ──
  List<Widget> _buildSelectedServiceDetailCards() {
    // Show dedicated detail cards for selected services that require details
    // (e.g. Repairs and maintenance as showcased in reference screenshots)
    final detailServices = _selectedElectricalServices.where((s) {
      return s == 'Repairs and maintenance' ||
          s == 'Electrical installations and rewiring' ||
          _selectedElectricalServices.contains(s);
    }).toList();

    if (detailServices.isEmpty) return const [];

    return detailServices.map((service) {
      final slug = service.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
      final expCtrl = _getExperienceController(service);
      final descCtrl = _getDescriptionController(service);

      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Container(
          key: Key('provider_card_service_detail_$slug'),
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with layers/handyman icon and service title
              Row(
                children: [
                  const Icon(
                    Icons.layers_rounded,
                    color: Color(0xFF0F766E),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      service,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Years of experience
              Text(
                'Years of experience',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                key: Key('provider_input_experience_$slug'),
                controller: expCtrl,
                keyboardType: TextInputType.number,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. 5',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    borderSide:
                        const BorderSide(color: Color(0xFF0F766E), width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE11D48)),
                  ),
                ),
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
              const SizedBox(height: 14),

              // Brief description
              Text(
                'Brief description',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                key: Key('provider_input_description_$slug'),
                controller: descCtrl,
                maxLines: 4,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'Describe your specialization...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    borderSide:
                        const BorderSide(color: Color(0xFF0F766E), width: 1.5),
                  ),
                ),
                onChanged: (_) => _triggerAutoSave(),
              ),
            ],
          ),
        ),
      );
    }).toList();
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
}
