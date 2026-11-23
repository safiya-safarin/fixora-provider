import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/utils/shared_preferences_helper.dart';

/// Provider Bank Account Details Screen matching Screenshot 2.
/// Allows entering/updating provider bank account details with required validations,
/// secure masked input with visibility toggles, account type radio buttons,
/// security notice card, Save and Cancel with dirty check.
class ProviderBankAccountDetailsScreen extends StatefulWidget {
  const ProviderBankAccountDetailsScreen({super.key});

  @override
  State<ProviderBankAccountDetailsScreen> createState() =>
      _ProviderBankAccountDetailsScreenState();
}

class _ProviderBankAccountDetailsScreenState
    extends State<ProviderBankAccountDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _accountHolderController;
  late final TextEditingController _accountNumberController;
  late final TextEditingController _confirmAccountNumberController;
  late final TextEditingController _sortCodeController;

  String _selectedBank = 'Select your bank';
  final List<String> _bankOptions = [
    'Select your bank',
    'Barclays',
    'HSBC UK',
    'Lloyds Bank',
    'NatWest',
    'Santander UK',
    'Royal Bank of Scotland',
    'Standard Chartered',
    'Monzo Bank',
    'Revolut',
    'Starling Bank',
    'Other UK Bank',
  ];

  String _accountType = 'Business'; // 'Business' or 'Personal'

  bool _obscureAccountNumber = true;
  bool _obscureConfirmAccountNumber = true;
  bool _isLoading = false;
  bool _isDirty = false;

  @override
  void initState() {
    super.initState();
    _initControllers();
    _loadInitialData();
  }

  void _initControllers() {
    _accountHolderController = TextEditingController();
    _accountNumberController = TextEditingController();
    _confirmAccountNumberController = TextEditingController();
    _sortCodeController = TextEditingController();

    void markDirty() {
      if (!_isDirty && mounted) {
        setState(() => _isDirty = true);
      }
    }

    _accountHolderController.addListener(markDirty);
    _accountNumberController.addListener(markDirty);
    _confirmAccountNumberController.addListener(markDirty);
    _sortCodeController.addListener(markDirty);
  }

  Future<void> _loadInitialData() async {
    try {
      final savedDetails = await SharedPreferencesHelper.getProviderBankDetails();
      if (savedDetails != null && mounted) {
        setState(() {
          if (savedDetails['accountHolderName'] is String) {
            _accountHolderController.text =
                savedDetails['accountHolderName'] as String;
          }
          if (savedDetails['bankName'] is String &&
              _bankOptions.contains(savedDetails['bankName'])) {
            _selectedBank = savedDetails['bankName'] as String;
          }
          if (savedDetails['sortCode'] is String) {
            _sortCodeController.text = savedDetails['sortCode'] as String;
          }
          if (savedDetails['accountType'] is String) {
            _accountType = savedDetails['accountType'] as String;
          }
          _isDirty = false;
        });
      } else {
        // Preload company name as default account holder name if available
        final companyName = await SharedPreferencesHelper.getUserName();
        if (companyName != null && companyName.trim().isNotEmpty && mounted) {
          setState(() {
            _accountHolderController.text = companyName.trim();
            _isDirty = false;
          });
        }
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _confirmAccountNumberController.dispose();
    _sortCodeController.dispose();
    super.dispose();
  }

  Future<bool> _handlePopScope() async {
    if (!_isDirty) return true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Discard Changes?',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'You have unsaved changes. Are you sure you want to discard them and return to Bank & Payout Settings?',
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
            key: const Key('provider_bank_details_confirm_discard_button'),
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

    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) {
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

    if (_selectedBank == 'Select your bank') {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select your bank from the list.',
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

    final accNum = _accountNumberController.text.trim();
    final confirmAccNum = _confirmAccountNumberController.text.trim();

    if (accNum != confirmAccNum) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Account numbers do not match. Please verify.',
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
      // Security: never store full plaintext account number in storage.
      // Extract last 4 digits for masked display (e.g. **** **** 4882).
      final last4 =
          accNum.length >= 4 ? accNum.substring(accNum.length - 4) : accNum;
      final masked = '**** **** $last4';

      final bankData = {
        'accountHolderName': _accountHolderController.text.trim(),
        'bankName': _selectedBank,
        'maskedAccountNumber': masked,
        'sortCode': _sortCodeController.text.trim(),
        'accountType': _accountType,
        'isVerified': true,
      };

      await SharedPreferencesHelper.saveProviderBankDetails(bankData);

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isDirty = false;
      });

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Bank details saved locally. Backend API integration is pending.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFF0F766E),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save bank details. Please try again.',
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
                // Description Text
                Text(
                  'Add your company bank account to receive payouts for completed projects.',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),

                // Main Form Card
                _buildFormCard(),
                const SizedBox(height: 18),

                // Security Information Card
                _buildSecurityNoticeCard(),
                const SizedBox(height: 24),

                // Save & Cancel Buttons
                _buildActionButtons(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        key: const Key('provider_bank_details_back_button'),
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
        'Bank Account Details',
        key: const Key('provider_bank_details_title'),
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

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Account Holder Name
          _buildFieldLabel('Account Holder Name'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_account_holder_name'),
            controller: _accountHolderController,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(hintText: 'e.g. Acme Services Ltd'),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Account holder name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),

          // 2. Bank Name Dropdown
          _buildFieldLabel('Bank Name'),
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
                key: const Key('provider_dropdown_bank_name'),
                value: _selectedBank,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF64748B),
                  size: 22,
                ),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: _selectedBank == 'Select your bank'
                      ? const Color(0xFF94A3B8)
                      : const Color(0xFF0F172A),
                ),
                onChanged: (String? val) {
                  if (val != null) {
                    setState(() {
                      _selectedBank = val;
                      _isDirty = true;
                    });
                  }
                },
                items: _bankOptions.map<DropdownMenuItem<String>>((String b) {
                  return DropdownMenuItem<String>(
                    value: b,
                    child: Text(b),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // 3. Account Number
          _buildFieldLabel('Account Number'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_account_number'),
            controller: _accountNumberController,
            obscureText: _obscureAccountNumber,
            keyboardType: TextInputType.number,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0F172A),
              letterSpacing: _obscureAccountNumber ? 2.0 : 0.5,
            ),
            decoration: _inputDecoration(
              hintText: '••••••••',
              suffixIcon: IconButton(
                key: const Key('provider_toggle_account_number_visibility'),
                icon: Icon(
                  _obscureAccountNumber
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF94A3B8),
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _obscureAccountNumber = !_obscureAccountNumber;
                  });
                },
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Account number is required';
              }
              if (val.trim().length < 6 || val.trim().length > 12) {
                return 'Enter a valid bank account number (6-12 digits)';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),

          // 4. Confirm Account Number
          _buildFieldLabel('Confirm Account Number'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_confirm_account_number'),
            controller: _confirmAccountNumberController,
            obscureText: _obscureConfirmAccountNumber,
            keyboardType: TextInputType.number,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0F172A),
              letterSpacing: _obscureConfirmAccountNumber ? 2.0 : 0.5,
            ),
            decoration: _inputDecoration(
              hintText: '••••••••',
              suffixIcon: IconButton(
                key: const Key(
                    'provider_toggle_confirm_account_number_visibility'),
                icon: Icon(
                  _obscureConfirmAccountNumber
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFF94A3B8),
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _obscureConfirmAccountNumber =
                        !_obscureConfirmAccountNumber;
                  });
                },
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please confirm your account number';
              }
              if (val.trim() != _accountNumberController.text.trim()) {
                return 'Account numbers do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),

          // 5. Sort Code
          _buildFieldLabel('Sort Code'),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('provider_input_sort_code'),
            controller: _sortCodeController,
            keyboardType: TextInputType.number,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0F172A),
            ),
            decoration: _inputDecoration(hintText: 'XX-XX-XX'),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Sort code is required';
              }
              if (val.trim().length < 6) {
                return 'Enter a valid 6-digit sort code';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),

          // 6. Account Type (Business / Personal)
          _buildFieldLabel('Account Type'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildAccountTypeOption(
                  key: const Key('provider_account_type_business'),
                  title: 'Business',
                  isSelected: _accountType == 'Business',
                  onTap: () {
                    setState(() {
                      _accountType = 'Business';
                      _isDirty = true;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAccountTypeOption(
                  key: const Key('provider_account_type_personal'),
                  title: 'Personal',
                  isSelected: _accountType == 'Personal',
                  onTap: () {
                    setState(() {
                      _accountType = 'Personal';
                      _isDirty = true;
                    });
                  },
                ),
              ),
            ],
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

  Widget _buildAccountTypeOption({
    required Key key,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0F766E)
                : const Color(0xFFE2E8F0),
            width: isSelected ? 1.8 : 1.0,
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
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 9,
                        height: 9,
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
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityNoticeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            color: Color(0xFF059669),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your bank details are securely stored and used only for provider payouts. We use 256-bit encryption to protect your data.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF065F46),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Save Bank Details
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            key: const Key('provider_btn_save_bank_details'),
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
                    'Save Bank Details',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),

        // Cancel
        SizedBox(
          width: double.infinity,
          height: 52,
          child: OutlinedButton(
            key: const Key('provider_btn_cancel_bank_details'),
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

