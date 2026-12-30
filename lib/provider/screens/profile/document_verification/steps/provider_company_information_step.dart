import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../shared/utils/shared_preferences_helper.dart';
import '../../../../models/provider_verification_draft.dart';
import '../../../../utils/provider_verification_progress_calculator.dart';
import '../../../../widgets/verification_progress_indicator.dart';
import '../../../../widgets/verification_section_card.dart';
import '../../../../widgets/verification_step_header.dart';
import 'provider_select_services_step.dart';

/// Step 1 of the 8-step Provider Document Verification workflow: Company Information.
/// Features Company Details, Main Contact, Geographical Coverage with chips,
/// Work Type single selection, Services Provided multiple checkboxes,
/// auto-save draft persistence, and fixed bottom actions.
class ProviderCompanyInformationStep extends StatefulWidget {
  final ProviderVerificationDraft? initialDraft;

  const ProviderCompanyInformationStep({
    super.key,
    this.initialDraft,
  });

  @override
  State<ProviderCompanyInformationStep> createState() =>
      _ProviderCompanyInformationStepState();
}

class _ProviderCompanyInformationStepState
    extends State<ProviderCompanyInformationStep> {
  final _formKey = GlobalKey<FormState>();

  // ── CONTROLLERS ──
  // Company Details
  late final TextEditingController _companyNameController;
  late final TextEditingController _addressLine1Controller;
  late final TextEditingController _addressLine2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _countyController;
  late final TextEditingController _postcodeController;
  late final TextEditingController _regNumberController;
  String _selectedCountry = 'England';
  bool _isRegNotApplicable = false;

  // Main Contact
  late final TextEditingController _contactNameController;
  late final TextEditingController _contactTitleController;
  late final TextEditingController _contactPhoneController;
  late final TextEditingController _contactEmailController;

  // Geographical Coverage
  late final TextEditingController _coverageSearchController;
  late final TextEditingController _otherAreaController;
  List<String> _selectedRegions = ['Greater London', 'Manchester'];
  bool _hasOtherArea = false;

  // Work Type
  String _selectedWorkType = 'Both'; // 'Domestic', 'Commercial', 'Both'

  // Services Provided
  final Set<String> _selectedServices = {
    'Electrical installations and rewiring',
    'Repairs and maintenance',
  };
  bool _hasOtherService = false;
  late final TextEditingController _otherServiceController;

  Timer? _autoSaveDebounce;

  final List<String> _countryOptions = const [
    'England',
    'Scotland',
    'Wales',
    'Northern Ireland',
    'United Kingdom',
  ];

  final List<String> _predefinedServices = const [
    'Electrical installations and rewiring',
    'Repairs and maintenance',
    'EICRs',
    'Portable Appliance Testing (PAT)',
    'Emergency lighting',
    'EV charging installations',
    'Plumbing',
    'HVAC and AC',
    'Commercial Cleaning',
  ];

  @override
  void initState() {
    super.initState();

    _companyNameController = TextEditingController();
    _addressLine1Controller = TextEditingController();
    _addressLine2Controller = TextEditingController();
    _cityController = TextEditingController();
    _countyController = TextEditingController();
    _postcodeController = TextEditingController();
    _regNumberController = TextEditingController();

    _contactNameController = TextEditingController();
    _contactTitleController = TextEditingController();
    _contactPhoneController = TextEditingController();
    _contactEmailController = TextEditingController();

    _coverageSearchController = TextEditingController();
    _otherAreaController = TextEditingController();
    _otherServiceController = TextEditingController();

    _loadInitialDraft();
  }

  @override
  void dispose() {
    _autoSaveDebounce?.cancel();

    _companyNameController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _countyController.dispose();
    _postcodeController.dispose();
    _regNumberController.dispose();

    _contactNameController.dispose();
    _contactTitleController.dispose();
    _contactPhoneController.dispose();
    _contactEmailController.dispose();

    _coverageSearchController.dispose();
    _otherAreaController.dispose();
    _otherServiceController.dispose();

    super.dispose();
  }

  Future<void> _loadInitialDraft() async {
    if (widget.initialDraft != null &&
        !ProviderVerificationProgressCalculator.isDraftEmpty(widget.initialDraft)) {
      _applyDraft(widget.initialDraft!);
      return;
    }

    try {
      final savedDraftMap =
          await SharedPreferencesHelper.getProviderVerificationDraft();
      if (savedDraftMap != null && savedDraftMap.isNotEmpty) {
        final draft = ProviderVerificationDraft.fromJson(savedDraftMap);
        _applyDraft(draft);
        return;
      }

      // Prepopulate from existing company information if available
      final existingCompany =
          await SharedPreferencesHelper.getProviderCompanyInfo();
      final userName = await SharedPreferencesHelper.getUserName();
      final userEmail = await SharedPreferencesHelper.getUserEmail();
      final contact =
          await SharedPreferencesHelper.getProviderContactPerson();
      final phone = await SharedPreferencesHelper.getProviderPhone();

      if (mounted) {
        setState(() {
          _companyNameController.text = existingCompany?['companyName'] ??
              userName ??
              'Versal Care Solutions';
          _addressLine1Controller.text =
              existingCompany?['addressLine1'] ?? '123 Business Way';
          _addressLine2Controller.text =
              existingCompany?['addressLine2'] ?? '';
          _cityController.text = existingCompany?['city'] ?? 'London';
          _countyController.text =
              existingCompany?['county'] ?? 'Greater London';
          _postcodeController.text = existingCompany?['postcode'] ?? 'EC1A 1BB';
          _selectedCountry = existingCompany?['country'] ?? 'England';
          _regNumberController.text =
              existingCompany?['companyRegNumber'] ?? '12345678';

          _contactNameController.text =
              existingCompany?['primaryContactName'] ??
                  contact ??
                  'Alex Thompson';
          _contactTitleController.text = 'Director';
          _contactPhoneController.text =
              existingCompany?['phone'] ?? phone ?? '+44 20 7123 4567';
          _contactEmailController.text =
              existingCompany?['email'] ?? userEmail ?? 'contact@versalcare.com';
        });
      }
    } catch (_) {}
  }

  void _applyDraft(ProviderVerificationDraft draft) {
    if (!mounted) return;
    setState(() {
      _companyNameController.text = draft.companyName;
      _addressLine1Controller.text = draft.addressLine1;
      _addressLine2Controller.text = draft.addressLine2;
      _cityController.text = draft.city;
      _countyController.text = draft.county;
      _postcodeController.text = draft.postcode;
      _selectedCountry = draft.country.isNotEmpty ? draft.country : 'England';
      _regNumberController.text = draft.registrationNumber;
      _isRegNotApplicable = draft.isRegistrationNotApplicable;

      _contactNameController.text = draft.contactFullName;
      _contactTitleController.text = draft.contactJobTitle;
      _contactPhoneController.text = draft.contactPhone;
      _contactEmailController.text = draft.contactEmail;

      if (draft.selectedRegions.isNotEmpty) {
        _selectedRegions = List.from(draft.selectedRegions);
      }
      _hasOtherArea = draft.hasOtherArea;
      _otherAreaController.text = draft.otherArea;

      _selectedWorkType = draft.workType.isNotEmpty ? draft.workType : 'Both';

      if (draft.selectedServices.isNotEmpty) {
        _selectedServices.clear();
        _selectedServices.addAll(draft.selectedServices);
      }
      _hasOtherService = draft.hasOtherService;
      _otherServiceController.text = draft.otherService;
    });
  }

  ProviderVerificationDraft _buildCurrentDraft() {
    return ProviderVerificationDraft(
      companyName: _companyNameController.text.trim(),
      addressLine1: _addressLine1Controller.text.trim(),
      addressLine2: _addressLine2Controller.text.trim(),
      city: _cityController.text.trim(),
      county: _countyController.text.trim(),
      postcode: _postcodeController.text.trim(),
      country: _selectedCountry,
      registrationNumber: _isRegNotApplicable
          ? ''
          : _regNumberController.text.trim(),
      isRegistrationNotApplicable: _isRegNotApplicable,
      contactFullName: _contactNameController.text.trim(),
      contactJobTitle: _contactTitleController.text.trim(),
      contactPhone: _contactPhoneController.text.trim(),
      contactEmail: _contactEmailController.text.trim(),
      selectedRegions: List.unmodifiable(_selectedRegions),
      hasOtherArea: _hasOtherArea,
      otherArea: _otherAreaController.text.trim(),
      workType: _selectedWorkType,
      selectedServices: List.unmodifiable(_selectedServices.toList()),
      hasOtherService: _hasOtherService,
      otherService: _otherServiceController.text.trim(),
      currentStep: 1,
      isCompleted: false,
      lastSaved: DateTime.now(),
    );
  }

  void _triggerAutoSave() {
    _autoSaveDebounce?.cancel();
    _autoSaveDebounce = Timer(const Duration(milliseconds: 600), () async {
      final draft = _buildCurrentDraft();
      await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());
    });
  }

  Future<void> _handleSaveAsDraft() async {
    final draft = _buildCurrentDraft();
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

    // Persist current draft
    final draft = _buildCurrentDraft();
    await SharedPreferencesHelper.saveProviderVerificationDraft(draft.toJson());

    if (!mounted) return;
    // Navigate to Step 2: Select Services
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderSelectServicesStep(initialDraft: draft),
      ),
    );
  }

  void _addCoverageRegion(String region) {
    final trimmed = region.trim();
    if (trimmed.isEmpty) return;

    if (!_selectedRegions.contains(trimmed)) {
      setState(() {
        _selectedRegions.add(trimmed);
        _coverageSearchController.clear();
      });
      _triggerAutoSave();
    }
  }

  void _removeCoverageRegion(String region) {
    setState(() {
      _selectedRegions.remove(region);
    });
    _triggerAutoSave();
  }

  @override
  Widget build(BuildContext context) {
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
                      // Header (Back button, Title, Step 1 of 8, Subtitle)
                      VerificationStepHeader(
                        currentStep: 1,
                        totalSteps: 8,
                        title: 'Company Information',
                        subtitle:
                            'Enter your registered company and main contact details.',
                        onBack: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 16),

                      // Horizontal Progress Indicator
                      const VerificationProgressIndicator(
                        currentStep: 1,
                        totalSteps: 8,
                      ),
                      const SizedBox(height: 20),

                      // 1. Company Details Card
                      _buildCompanyDetailsCard(),
                      const SizedBox(height: 18),

                      // 2. Main Contact Card
                      _buildMainContactCard(),
                      const SizedBox(height: 18),

                      // 3. Geographical Coverage Card
                      _buildGeographicalCoverageCard(),
                      const SizedBox(height: 18),

                      // 4. Work Type Card
                      _buildWorkTypeCard(),
                      const SizedBox(height: 18),

                      // 5. Services Provided Card
                      _buildServicesProvidedCard(),
                      const SizedBox(height: 18),

                      // 6. Please note Info Card
                      _buildPleaseNoteCard(),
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

  // ── 1. COMPANY DETAILS CARD ──
  Widget _buildCompanyDetailsCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_company_details'),
      title: 'Company Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Company / trading name *
          _buildFieldLabel('Company/trading name *'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_company_name'),
            controller: _companyNameController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'e.g. MasonBees Solutions Ltd'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Company name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Registered business address
          _buildFieldLabel('Registered business address'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_address_line1'),
            controller: _addressLine1Controller,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Address line 1'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Address line 1 is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),

          TextFormField(
            key: const Key('provider_input_address_line2'),
            controller: _addressLine2Controller,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Address line 2 (Optional)'),
            onChanged: (_) => _triggerAutoSave(),
          ),
          const SizedBox(height: 10),

          // Town/city & County/region Row
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('provider_input_city'),
                  controller: _cityController,
                  style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                  decoration: _inputDecoration(hintText: 'Town/city'),
                  onChanged: (_) => _triggerAutoSave(),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Town/city is required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  key: const Key('provider_input_county'),
                  controller: _countyController,
                  style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                  decoration: _inputDecoration(hintText: 'County/region'),
                  onChanged: (_) => _triggerAutoSave(),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'County/region is required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Postcode & Country Row
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: const Key('provider_input_postcode'),
                  controller: _postcodeController,
                  style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
                  decoration: _inputDecoration(hintText: 'Postcode'),
                  onChanged: (_) => _triggerAutoSave(),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Postcode is required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      key: const Key('provider_dropdown_country'),
                      value: _selectedCountry,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF64748B),
                        size: 22,
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF0F172A),
                      ),
                      onChanged: (String? val) {
                        if (val != null) {
                          setState(() => _selectedCountry = val);
                          _triggerAutoSave();
                        }
                      },
                      items: _countryOptions
                          .map<DropdownMenuItem<String>>((String c) {
                        return DropdownMenuItem<String>(
                          value: c,
                          child: Text(c),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Company registration number
          _buildFieldLabel('Company registration number'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_reg_number'),
            controller: _regNumberController,
            enabled: !_isRegNotApplicable,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: _isRegNotApplicable
                  ? const Color(0xFF94A3B8)
                  : const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(
              hintText: '8-digit number',
              fillColor: _isRegNotApplicable ? const Color(0xFFF1F5F9) : Colors.white,
            ),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (_isRegNotApplicable) return null;
              if (val == null || val.trim().isEmpty) {
                return 'Company registration number is required';
              }
              if (val.trim().length < 6) {
                return 'Please enter a valid registration number';
              }
              return null;
            },
          ),
          const SizedBox(height: 8),

          // Not applicable checkbox
          GestureDetector(
            key: const Key('provider_checkbox_reg_not_applicable'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                _isRegNotApplicable = !_isRegNotApplicable;
                if (_isRegNotApplicable) {
                  _regNumberController.clear();
                }
              });
              _triggerAutoSave();
            },
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _isRegNotApplicable,
                    activeColor: const Color(0xFF0F766E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _isRegNotApplicable = val ?? false;
                        if (_isRegNotApplicable) {
                          _regNumberController.clear();
                        }
                      });
                      _triggerAutoSave();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Not applicable',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. MAIN CONTACT CARD ──
  Widget _buildMainContactCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_main_contact'),
      title: 'Main Contact',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Full name
          _buildFieldLabel('Full name'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_contact_name'),
            controller: _contactNameController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Full name'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Full name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Position/job title
          _buildFieldLabel('Position/job title'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_contact_title'),
            controller: _contactTitleController,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Position/job title'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Position/job title is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Business telephone
          _buildFieldLabel('Business telephone'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_contact_phone'),
            controller: _contactPhoneController,
            keyboardType: TextInputType.phone,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Business telephone'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Business telephone is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // Business email
          _buildFieldLabel('Business email'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_contact_email'),
            controller: _contactEmailController,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
            decoration: _inputDecoration(hintText: 'Business email'),
            onChanged: (_) => _triggerAutoSave(),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Business email is required';
              }
              final emailRegex =
                  RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
              if (!emailRegex.hasMatch(val.trim())) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  // ── 3. GEOGRAPHICAL COVERAGE CARD ──
  Widget _buildGeographicalCoverageCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_geographical_coverage'),
      title: 'Geographical Coverage',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search box
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TextField(
              key: const Key('provider_input_coverage_search'),
              controller: _coverageSearchController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: 'Search UK regions, cities...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF94A3B8),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF94A3B8),
                  size: 20,
                ),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              onSubmitted: (query) => _addCoverageRegion(query),
            ),
          ),
          const SizedBox(height: 12),

          // Selected region chips
          Wrap(
            key: const Key('provider_coverage_chips'),
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._selectedRegions.map((region) {
                return Container(
                  key: Key('provider_chip_$region'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        region,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        key: Key('provider_remove_region_$region'),
                        onTap: () => _removeCoverageRegion(region),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // + Add region button
              GestureDetector(
                key: const Key('provider_btn_add_region'),
                onTap: () {
                  if (_coverageSearchController.text.trim().isNotEmpty) {
                    _addCoverageRegion(_coverageSearchController.text.trim());
                  } else {
                    _showAddRegionDialog();
                  }
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF0F766E),
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Text(
                    '+ Add region',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F766E),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Other area checkbox
          GestureDetector(
            key: const Key('provider_checkbox_other_area'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _hasOtherArea = !_hasOtherArea);
              _triggerAutoSave();
            },
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _hasOtherArea,
                    activeColor: const Color(0xFF0F766E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) {
                      setState(() => _hasOtherArea = val ?? false);
                      _triggerAutoSave();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Other area',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),

          // Other area text field when active
          if (_hasOtherArea) ...[
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('provider_input_other_area'),
              controller: _otherAreaController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration:
                  _inputDecoration(hintText: 'Specify other coverage area'),
              onChanged: (_) => _triggerAutoSave(),
            ),
          ],
        ],
      ),
    );
  }

  void _showAddRegionDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Add Coverage Region',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: _inputDecoration(hintText: 'e.g. Birmingham, Leeds'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: const Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                _addCoverageRegion(text);
              }
              Navigator.of(ctx).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Add',
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. WORK TYPE CARD ──
  Widget _buildWorkTypeCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_work_type'),
      title: 'Work Type',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Do you undertake domestic work, commercial work or both?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),

          _buildWorkTypeRadioOption('Domestic', key: const Key('provider_radio_work_domestic')),
          const SizedBox(height: 10),
          _buildWorkTypeRadioOption('Commercial', key: const Key('provider_radio_work_commercial')),
          const SizedBox(height: 10),
          _buildWorkTypeRadioOption('Both', key: const Key('provider_radio_work_both')),
        ],
      ),
    );
  }

  Widget _buildWorkTypeRadioOption(String type, {required Key key}) {
    final isSelected = _selectedWorkType == type;

    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() => _selectedWorkType = type);
        _triggerAutoSave();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF0F766E) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              type,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF0F766E)
                    : const Color(0xFF0F172A),
              ),
            ),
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
          ],
        ),
      ),
    );
  }

  // ── 5. SERVICES PROVIDED CARD ──
  Widget _buildServicesProvidedCard() {
    return VerificationSectionCard(
      cardKey: const Key('provider_card_services_provided'),
      title: 'Services Provided',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._predefinedServices.map((service) {
            final isChecked = _selectedServices.contains(service);
            final keySlug = service.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                key: Key('provider_service_$keySlug'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    if (isChecked) {
                      _selectedServices.remove(service);
                    } else {
                      _selectedServices.add(service);
                    }
                  });
                  _triggerAutoSave();
                },
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: Checkbox(
                        value: isChecked,
                        activeColor: const Color(0xFF0F766E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedServices.add(service);
                            } else {
                              _selectedServices.remove(service);
                            }
                          });
                          _triggerAutoSave();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        service,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: isChecked ? FontWeight.w600 : FontWeight.w400,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const Divider(height: 20, thickness: 1, color: Color(0xFFF1F5F9)),

          // Other option
          GestureDetector(
            key: const Key('provider_service_other'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() => _hasOtherService = !_hasOtherService);
              _triggerAutoSave();
            },
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: _hasOtherService,
                    activeColor: const Color(0xFF0F766E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    onChanged: (val) {
                      setState(() => _hasOtherService = val ?? false);
                      _triggerAutoSave();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Other',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),

          if (_hasOtherService) ...[
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('provider_input_other_service'),
              controller: _otherServiceController,
              style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
              decoration: _inputDecoration(hintText: 'Please specify'),
              onChanged: (_) => _triggerAutoSave(),
              validator: (val) {
                if (_hasOtherService && (val == null || val.trim().isEmpty)) {
                  return 'Please specify other service';
                }
                return null;
              },
            ),
          ],
        ],
      ),
    );
  }

  // ── 6. PLEASE NOTE INFO CARD ──
  Widget _buildPleaseNoteCard() {
    return Container(
      key: const Key('provider_card_auto_save_note'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F7F5), // Light mint green
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bookmark_border_rounded,
              color: Color(0xFF0F766E),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Please note',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Your progress will be saved automatically as you complete each section.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
              ],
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

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF334155),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Color fillColor = Colors.white,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: fillColor,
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
