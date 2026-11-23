import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../shared/utils/shared_preferences_helper.dart';
import '../../widgets/provider_bottom_nav_widget.dart';

/// Provider Company Information Screen matching the 3 UI reference screenshots.
/// Features Basic Information, Contact Information, Business Address (with address toggle),
/// Save Changes & Cancel action buttons, security footer, and Provider bottom navigation.
class ProviderCompanyInformationScreen extends StatefulWidget {
  const ProviderCompanyInformationScreen({super.key});

  @override
  State<ProviderCompanyInformationScreen> createState() =>
      _ProviderCompanyInformationScreenState();
}

class _ProviderCompanyInformationScreenState
    extends State<ProviderCompanyInformationScreen> {
  final _formKey = GlobalKey<FormState>();

  // ── CONTROLLERS ──
  // Basic Information
  late final TextEditingController _registeredCompanyNameController;
  late final TextEditingController _tradingNameController;
  late final TextEditingController _registrationNumberController;
  late final TextEditingController _yearEstablishedController;

  // Contact Information
  late final TextEditingController _primaryContactNameController;
  late final TextEditingController _businessEmailController;
  late final TextEditingController _businessPhoneController;
  late final TextEditingController _websiteController;

  // Business Address
  late final TextEditingController _countryController;
  late final TextEditingController _addressLine1Controller;
  late final TextEditingController _addressLine2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postcodeController;

  // Separate Registered Address (when not same as trading)
  late final TextEditingController _regAddressLine1Controller;
  late final TextEditingController _regCityController;
  late final TextEditingController _regPostcodeController;
  late final TextEditingController _regCountryController;

  // ── STATE ──
  String _businessType = 'Limited Company';
  final List<String> _businessTypeOptions = [
    'Limited Company',
    'Sole Trader',
    'Partnership',
    'Other',
  ];

  bool _isSameAddress = true;
  bool _isLoading = false;
  bool _isDirty = false;

  String _versionString = 'Version 2.4.0 (Build 856)';

  @override
  void initState() {
    super.initState();
    _initControllers();
    _loadInitialData();
    _loadAppVersion();
  }

  void _initControllers() {
    // Defaults matching the design prototype
    _registeredCompanyNameController =
        TextEditingController(text: 'Versal Care Solutions');
    _tradingNameController = TextEditingController();
    _registrationNumberController = TextEditingController(text: '12345678');
    _yearEstablishedController = TextEditingController(text: '2018');

    _primaryContactNameController =
        TextEditingController(text: 'Alex Thompson');
    _businessEmailController =
        TextEditingController(text: 'contact@versalcare.com');
    _businessPhoneController =
        TextEditingController(text: '+44 20 7123 4567');
    _websiteController = TextEditingController(text: 'www.versalcare.com');

    _countryController = TextEditingController(text: 'United Kingdom');
    _addressLine1Controller = TextEditingController(text: '123 Business Way');
    _addressLine2Controller = TextEditingController();
    _cityController = TextEditingController(text: 'London');
    _stateController = TextEditingController(text: 'Greater London');
    _postcodeController = TextEditingController(text: 'W1B 2BC');

    _regAddressLine1Controller = TextEditingController();
    _regCityController = TextEditingController();
    _regPostcodeController = TextEditingController();
    _regCountryController = TextEditingController(text: 'United Kingdom');

    // Track changes for discard confirmation
    void markDirty() {
      if (!_isDirty && mounted) {
        setState(() => _isDirty = true);
      }
    }

    _registeredCompanyNameController.addListener(markDirty);
    _tradingNameController.addListener(markDirty);
    _registrationNumberController.addListener(markDirty);
    _yearEstablishedController.addListener(markDirty);
    _primaryContactNameController.addListener(markDirty);
    _businessEmailController.addListener(markDirty);
    _businessPhoneController.addListener(markDirty);
    _websiteController.addListener(markDirty);
    _countryController.addListener(markDirty);
    _addressLine1Controller.addListener(markDirty);
    _addressLine2Controller.addListener(markDirty);
    _cityController.addListener(markDirty);
    _stateController.addListener(markDirty);
    _postcodeController.addListener(markDirty);
    _regAddressLine1Controller.addListener(markDirty);
    _regCityController.addListener(markDirty);
    _regPostcodeController.addListener(markDirty);
    _regCountryController.addListener(markDirty);
  }

  Future<void> _loadInitialData() async {
    try {
      // 1. Check saved company info JSON first
      final savedInfo = await SharedPreferencesHelper.getProviderCompanyInfo();
      final userName = await SharedPreferencesHelper.getUserName();
      final userEmail = await SharedPreferencesHelper.getUserEmail();
      final contactPerson =
          await SharedPreferencesHelper.getProviderContactPerson();
      final phone = await SharedPreferencesHelper.getProviderPhone();

      if (mounted) {
        setState(() {
          if (savedInfo != null) {
            if (savedInfo['companyName'] is String &&
                (savedInfo['companyName'] as String).isNotEmpty) {
              _registeredCompanyNameController.text =
                  savedInfo['companyName'] as String;
            }
            if (savedInfo['tradingName'] is String) {
              _tradingNameController.text = savedInfo['tradingName'] as String;
            }
            if (savedInfo['registrationNumber'] is String) {
              _registrationNumberController.text =
                  savedInfo['registrationNumber'] as String;
            }
            if (savedInfo['businessType'] is String &&
                _businessTypeOptions.contains(savedInfo['businessType'])) {
              _businessType = savedInfo['businessType'] as String;
            }
            if (savedInfo['yearEstablished'] is String) {
              _yearEstablishedController.text =
                  savedInfo['yearEstablished'] as String;
            }
            if (savedInfo['contactName'] is String &&
                (savedInfo['contactName'] as String).isNotEmpty) {
              _primaryContactNameController.text =
                  savedInfo['contactName'] as String;
            }
            if (savedInfo['businessEmail'] is String &&
                (savedInfo['businessEmail'] as String).isNotEmpty) {
              _businessEmailController.text =
                  savedInfo['businessEmail'] as String;
            }
            if (savedInfo['businessPhone'] is String &&
                (savedInfo['businessPhone'] as String).isNotEmpty) {
              _businessPhoneController.text =
                  savedInfo['businessPhone'] as String;
            }
            if (savedInfo['website'] is String) {
              _websiteController.text = savedInfo['website'] as String;
            }
            if (savedInfo['country'] is String) {
              _countryController.text = savedInfo['country'] as String;
            }
            if (savedInfo['addressLine1'] is String) {
              _addressLine1Controller.text =
                  savedInfo['addressLine1'] as String;
            }
            if (savedInfo['addressLine2'] is String) {
              _addressLine2Controller.text =
                  savedInfo['addressLine2'] as String;
            }
            if (savedInfo['city'] is String) {
              _cityController.text = savedInfo['city'] as String;
            }
            if (savedInfo['state'] is String) {
              _stateController.text = savedInfo['state'] as String;
            }
            if (savedInfo['postcode'] is String) {
              _postcodeController.text = savedInfo['postcode'] as String;
            }
            if (savedInfo['isSameAddress'] is bool) {
              _isSameAddress = savedInfo['isSameAddress'] as bool;
            }
            if (savedInfo['regAddressLine1'] is String) {
              _regAddressLine1Controller.text =
                  savedInfo['regAddressLine1'] as String;
            }
            if (savedInfo['regCity'] is String) {
              _regCityController.text = savedInfo['regCity'] as String;
            }
            if (savedInfo['regPostcode'] is String) {
              _regPostcodeController.text =
                  savedInfo['regPostcode'] as String;
            }
            if (savedInfo['regCountry'] is String) {
              _regCountryController.text =
                  savedInfo['regCountry'] as String;
            }
          } else {
            // Check individual session fields
            if (userName != null && userName.trim().isNotEmpty) {
              _registeredCompanyNameController.text = userName.trim();
            }
            if (userEmail != null && userEmail.trim().isNotEmpty) {
              _businessEmailController.text = userEmail.trim();
            }
            if (contactPerson != null && contactPerson.trim().isNotEmpty) {
              _primaryContactNameController.text = contactPerson.trim();
            }
            if (phone != null && phone.trim().isNotEmpty) {
              _businessPhoneController.text = phone.trim();
            }
          }

          // Reset dirty flag after initial load
          _isDirty = false;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted && info.version.isNotEmpty) {
        setState(() {
          _versionString =
              'Version ${info.version} (Build ${info.buildNumber})';
        });
      }
    } catch (_) {
      // Keep reference fallback
    }
  }

  @override
  void dispose() {
    _registeredCompanyNameController.dispose();
    _tradingNameController.dispose();
    _registrationNumberController.dispose();
    _yearEstablishedController.dispose();
    _primaryContactNameController.dispose();
    _businessEmailController.dispose();
    _businessPhoneController.dispose();
    _websiteController.dispose();
    _countryController.dispose();
    _addressLine1Controller.dispose();
    _addressLine2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postcodeController.dispose();
    _regAddressLine1Controller.dispose();
    _regCityController.dispose();
    _regPostcodeController.dispose();
    _regCountryController.dispose();
    super.dispose();
  }

  Future<bool> _handlePopScope() async {
    if (!_isDirty) return true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Discard Changes?',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'You have unsaved changes. Are you sure you want to discard them and return to Profile?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Keep Editing',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF64748B),
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('provider_company_info_confirm_discard_button'),
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Discard',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    return discard ?? false;
  }

  Future<void> _handleSave() async {
    if (_isLoading) return;

    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in all required fields correctly.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final companyName = _registeredCompanyNameController.text.trim();
      final contactName = _primaryContactNameController.text.trim();
      final email = _businessEmailController.text.trim();
      final phone = _businessPhoneController.text.trim();

      // Assemble company information map
      final companyInfo = {
        'companyName': companyName,
        'tradingName': _tradingNameController.text.trim(),
        'registrationNumber': _registrationNumberController.text.trim(),
        'businessType': _businessType,
        'yearEstablished': _yearEstablishedController.text.trim(),
        'contactName': contactName,
        'businessEmail': email,
        'businessPhone': phone,
        'website': _websiteController.text.trim(),
        'country': _countryController.text.trim(),
        'addressLine1': _addressLine1Controller.text.trim(),
        'addressLine2': _addressLine2Controller.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'postcode': _postcodeController.text.trim(),
        'isSameAddress': _isSameAddress,
        'regAddressLine1': _regAddressLine1Controller.text.trim(),
        'regCity': _regCityController.text.trim(),
        'regPostcode': _regPostcodeController.text.trim(),
        'regCountry': _regCountryController.text.trim(),
      };

      // Persist in isolated Provider session storage
      await SharedPreferencesHelper.saveProviderCompanyInfo(companyInfo);
      if (companyName.isNotEmpty) {
        await SharedPreferencesHelper.saveUserName(companyName);
      }
      if (email.isNotEmpty) {
        await SharedPreferencesHelper.saveUserEmail(email);
      }
      if (contactName.isNotEmpty) {
        await SharedPreferencesHelper.saveProviderDemoSession(
          email: email,
          companyName: companyName,
          contactPerson: contactName,
          phone: phone,
        );
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isDirty = false;
      });

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Company information saved successfully.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFF0F766E),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      // Return to Provider Profile if can pop
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save changes. Please try again.',
            style: GoogleFonts.poppins(color: Colors.white),
          ),
          backgroundColor: const Color(0xFFE11D48),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _handlePopScope();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        key: const Key('provider_company_information_screen'),
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: _buildAppBar(),
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Basic Information Section
                _buildSectionHeader('BASIC INFORMATION'),
                const SizedBox(height: 10),
                _buildBasicInformationCard(),
                const SizedBox(height: 24),

                // 2. Contact Information Section
                _buildSectionHeader('CONTACT INFORMATION'),
                const SizedBox(height: 10),
                _buildContactInformationCard(),
                const SizedBox(height: 24),

                // 3. Business Address Section
                _buildSectionHeader('BUSINESS ADDRESS'),
                const SizedBox(height: 10),
                _buildBusinessAddressCard(),
                const SizedBox(height: 28),

                // 4. Action Buttons (Save Changes & Cancel)
                _buildActionButtons(),
                const SizedBox(height: 28),

                // 5. Managed By & Version Footer
                _buildFooter(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const ProviderBottomNavWidget(
          currentIndex: 3, // Profile tab is active
          useJobsAndMessages: true, // Home, Jobs, Messages, Profile
        ),
      ),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        key: const Key('provider_company_info_back_button'),
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: Color(0xFF0F766E),
          size: 24,
        ),
        onPressed: () async {
          final shouldPop = await _handlePopScope();
          if (shouldPop && mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
      title: Text(
        'Company Information',
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(
          height: 1,
          thickness: 1,
          color: Color(0xFFF1F5F9),
        ),
      ),
    );
  }

  // ── SECTION HEADER ──
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF64748B),
        letterSpacing: 0.8,
      ),
    );
  }

  // ── CARD CONTAINER ──
  Widget _buildCardContainer({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // ── BASIC INFORMATION CARD ──
  Widget _buildBasicInformationCard() {
    return _buildCardContainer(
      children: [
        // 1. Registered Company Name – Required
        _buildFormField(
          key: const Key('provider_input_company_name'),
          label: 'Registered Company Name',
          controller: _registeredCompanyNameController,
          isRequired: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Registered company name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        // 2. Trading Name (Optional)
        _buildFormField(
          key: const Key('provider_input_trading_name'),
          label: 'Trading Name (Optional)',
          hintText: 'Enter trading name',
          controller: _tradingNameController,
          isRequired: false,
        ),
        const SizedBox(height: 14),

        // 3. Company Registration Number – Required
        _buildFormField(
          key: const Key('provider_input_registration_number'),
          label: 'Company Registration Number',
          controller: _registrationNumberController,
          isRequired: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Company registration number is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        // 4. Business Type – Dropdown
        _buildBusinessTypeDropdown(),
        const SizedBox(height: 14),

        // 5. Year Established (Optional)
        _buildFormField(
          key: const Key('provider_input_year_established'),
          label: 'Year Established (Optional)',
          controller: _yearEstablishedController,
          isRequired: false,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value != null && value.trim().isNotEmpty) {
              final year = int.tryParse(value.trim());
              final currentYear = DateTime.now().year;
              if (year == null || year < 1800 || year > currentYear) {
                return 'Please enter a valid 4-digit year';
              }
            }
            return null;
          },
        ),
      ],
    );
  }

  // ── BUSINESS TYPE DROPDOWN ──
  Widget _buildBusinessTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Business Type',
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const Key('provider_dropdown_business_type'),
              value: _businessType,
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
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _businessType = newValue;
                    _isDirty = true;
                  });
                }
              },
              items: _businessTypeOptions
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // ── CONTACT INFORMATION CARD ──
  Widget _buildContactInformationCard() {
    return _buildCardContainer(
      children: [
        // 1. Primary Contact Name – Required
        _buildFormField(
          key: const Key('provider_input_contact_name'),
          label: 'Primary Contact Name',
          controller: _primaryContactNameController,
          isRequired: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Primary contact name is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        // 2. Business Email – Required
        _buildFormField(
          key: const Key('provider_input_business_email'),
          label: 'Business Email',
          controller: _businessEmailController,
          isRequired: true,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(
            Icons.mail_rounded,
            color: Color(0xFF0F766E),
            size: 18,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Business email is required';
            }
            final emailRegex =
                RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
            if (!emailRegex.hasMatch(value.trim())) {
              return 'Please enter a valid email address';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        // 3. Business Phone Number – Required
        _buildFormField(
          key: const Key('provider_input_business_phone'),
          label: 'Business Phone Number',
          controller: _businessPhoneController,
          isRequired: true,
          keyboardType: TextInputType.phone,
          prefixIcon: const Icon(
            Icons.phone_rounded,
            color: Color(0xFF0F766E),
            size: 18,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Business phone number is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        // 4. Website (Optional)
        _buildFormField(
          key: const Key('provider_input_website'),
          label: 'Website (Optional)',
          controller: _websiteController,
          isRequired: false,
          keyboardType: TextInputType.url,
          validator: (value) {
            if (value != null && value.trim().isNotEmpty) {
              final v = value.trim();
              if (!v.contains('.') || v.length < 4) {
                return 'Please enter a valid website (e.g. www.example.com)';
              }
            }
            return null;
          },
        ),
      ],
    );
  }

  // ── BUSINESS ADDRESS CARD ──
  Widget _buildBusinessAddressCard() {
    return _buildCardContainer(
      children: [
        // 1. Country – Required
        _buildFormField(
          key: const Key('provider_input_country'),
          label: 'Country',
          controller: _countryController,
          isRequired: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Country is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        // 2. Address Line 1 – Required
        _buildFormField(
          key: const Key('provider_input_address_1'),
          label: 'Address Line 1',
          controller: _addressLine1Controller,
          isRequired: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Address Line 1 is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),

        // 3. Address Line 2 (Optional)
        _buildFormField(
          key: const Key('provider_input_address_2'),
          label: 'Address Line 2 (Optional)',
          controller: _addressLine2Controller,
          isRequired: false,
        ),
        const SizedBox(height: 14),

        // 4 & 5. City / Town and County / State – Side by side matching screenshot
        Row(
          children: [
            Expanded(
              child: _buildFormField(
                key: const Key('provider_input_city'),
                label: 'City / Town',
                controller: _cityController,
                isRequired: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'City / Town is required';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildFormField(
                key: const Key('provider_input_state'),
                label: 'County / State',
                controller: _stateController,
                isRequired: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'County / State is required';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 6. Postcode – Required
        _buildFormField(
          key: const Key('provider_input_postcode'),
          label: 'Postcode',
          controller: _postcodeController,
          isRequired: true,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Postcode is required';
            }
            return null;
          },
        ),
        const SizedBox(height: 18),

        // 7. Address Toggle Switch
        Row(
          children: [
            Expanded(
              child: Text(
                'Registered Address is the same as Trading Address',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ),
            Switch(
              key: const Key('provider_switch_same_address'),
              value: _isSameAddress,
              activeColor: const Color(0xFF0F766E),
              activeTrackColor: const Color(0xFF0F766E).withValues(alpha: 0.3),
              onChanged: (bool value) {
                setState(() {
                  _isSameAddress = value;
                  _isDirty = true;
                });
              },
            ),
          ],
        ),

        // If registered address is different, show extra registered address fields
        if (!_isSameAddress) ...[
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 14),
          Text(
            'Registered Address Details',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F766E),
            ),
          ),
          const SizedBox(height: 10),
          _buildFormField(
            key: const Key('provider_input_reg_address_1'),
            label: 'Registered Address Line 1',
            controller: _regAddressLine1Controller,
            isRequired: true,
            validator: (value) {
              if (!_isSameAddress && (value == null || value.trim().isEmpty)) {
                return 'Registered address is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildFormField(
                  key: const Key('provider_input_reg_city'),
                  label: 'City / Town',
                  controller: _regCityController,
                  isRequired: true,
                  validator: (value) {
                    if (!_isSameAddress &&
                        (value == null || value.trim().isEmpty)) {
                      return 'City is required';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFormField(
                  key: const Key('provider_input_reg_postcode'),
                  label: 'Postcode',
                  controller: _regPostcodeController,
                  isRequired: true,
                  validator: (value) {
                    if (!_isSameAddress &&
                        (value == null || value.trim().isEmpty)) {
                      return 'Postcode is required';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFormField(
            key: const Key('provider_input_reg_country'),
            label: 'Country',
            controller: _regCountryController,
            isRequired: false,
          ),
        ],
      ],
    );
  }

  // ── FORM FIELD HELPER ──
  Widget _buildFormField({
    Key? key,
    required String label,
    required TextEditingController controller,
    String? hintText,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? prefixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: key,
          controller: controller,
          keyboardType: keyboardType,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0F172A),
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            prefixIcon: prefixIcon,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFE11D48), width: 1.5),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }

  // ── ACTION BUTTONS ──
  Widget _buildActionButtons() {
    return Column(
      children: [
        // 1. Save Changes Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('provider_btn_save_changes'),
            onPressed: _isLoading ? null : _handleSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Save Changes',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. Cancel Button
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            key: const Key('provider_btn_cancel'),
            onPressed: () async {
              final shouldPop = await _handlePopScope();
              if (shouldPop && mounted) {
                Navigator.of(context).pop();
              }
            },
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── FOOTER ──
  Widget _buildFooter() {
    return Center(
      child: Column(
        key: const Key('provider_company_info_footer'),
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF94A3B8),
              size: 26,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Securely managed by Versal Axis',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _versionString,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}

