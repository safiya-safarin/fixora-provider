import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../../models/provider_earnings_models.dart';
import '../../repositories/provider_earnings_repository.dart';

/// Screen 5 – Provider Add/Edit Bank Account Screen
/// Features Account Holder, Country selector, Bank Name, Account Type selector (Savings / Current),
/// masked Account Number with visibility toggle, Confirm Account Number with equality check,
/// country-specific IFSC Code and Sort Code inputs with format validation,
/// encryption disclaimer, Save and Cancel actions.
class ProviderAddBankAccountScreen extends StatefulWidget {
  final IProviderEarningsRepository? repository;
  final ProviderBankAccount? existingAccount;

  const ProviderAddBankAccountScreen({
    super.key,
    this.repository,
    this.existingAccount,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF64748B);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFF4F5F6);

  @override
  State<ProviderAddBankAccountScreen> createState() =>
      _ProviderAddBankAccountScreenState();
}

class _ProviderAddBankAccountScreenState
    extends State<ProviderAddBankAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late final IProviderEarningsRepository _repository;

  late final TextEditingController _accountHolderController;
  late final TextEditingController _bankNameController;
  late final TextEditingController _accountNumberController;
  late final TextEditingController _confirmAccountNumberController;
  late final TextEditingController _ifscController;
  late final TextEditingController _sortCodeController;

  String _selectedCountry = 'India';
  String _selectedAccountType = 'Savings';
  bool _obscureAccountNumber = true;
  bool _obscureConfirmAccountNumber = true;
  bool _isLoading = false;

  final List<String> _countryOptions = const [
    'India',
    'United Kingdom',
    'United States',
    'United Arab Emirates',
  ];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderEarningsRepository();

    final acc = widget.existingAccount;
    _accountHolderController =
        TextEditingController(text: acc?.accountHolderName ?? '');
    _bankNameController = TextEditingController(text: acc?.bankName ?? '');
    _accountNumberController = TextEditingController();
    _confirmAccountNumberController = TextEditingController();
    _ifscController = TextEditingController(
        text: acc?.country == 'India' ? (acc?.ifscOrRouting ?? '') : '');
    _sortCodeController = TextEditingController(text: acc?.sortCode ?? '');

    if (acc != null) {
      if (_countryOptions.contains(acc.country)) {
        _selectedCountry = acc.country;
      }
      _selectedAccountType = acc.accountType;
    } else {
      _loadDefaultAccountHolder();
    }
  }

  @override
  void dispose() {
    _accountHolderController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _confirmAccountNumberController.dispose();
    _ifscController.dispose();
    _sortCodeController.dispose();
    super.dispose();
  }

  Future<void> _loadDefaultAccountHolder() async {
    try {
      final name = await SharedPreferencesHelper.getUserName();
      if (name != null && name.trim().isNotEmpty && mounted) {
        setState(() {
          if (_accountHolderController.text.isEmpty) {
            _accountHolderController.text = name.trim();
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _handleSaveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    // Verify Provider authentication
    final prefs = await SharedPreferences.getInstance();
    final accountType = prefs.getString('account_type');
    if (accountType != null &&
        accountType.isNotEmpty &&
        accountType.toLowerCase() != 'provider') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unauthorized: Only Providers can manage bank payout accounts.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final accountData = <String, dynamic>{
        'accountHolderName': _accountHolderController.text.trim(),
        'country': _selectedCountry,
        'bankName': _bankNameController.text.trim(),
        'accountType': _selectedAccountType,
        'accountNumber': _accountNumberController.text.trim(),
        'ifscCode': _ifscController.text.trim(),
        'sortCode': _sortCodeController.text.trim(),
      };

      if (widget.existingAccount != null) {
        await _repository.updateBankAccount(
            widget.existingAccount!.id, accountData);
      } else {
        await _repository.addBankAccount(accountData);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingAccount != null
                  ? 'Bank account updated successfully.'
                  : 'Bank account added successfully.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: ProviderAddBankAccountScreen._tealColor,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      debugPrint('Error saving bank account: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to save bank account. Please check your details.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingAccount != null;

    return Scaffold(
      backgroundColor: ProviderAddBankAccountScreen._backgroundColor,
      appBar: _buildAppBar(isEditing),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Single white rounded container wrapping all form fields
              Container(
                key: const Key('provider_bank_form_container'),
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Account Holder / Company Name
                    _buildFieldLabel('Account Holder / Company Name'),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('provider_input_account_holder'),
                      controller: _accountHolderController,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: ProviderAddBankAccountScreen._darkNavy,
                      ),
                      decoration: _buildInputDecoration(
                        hintText: 'Enter name',
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter account holder or company name.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 2. Country Dropdown
                    _buildFieldLabel('Country'),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: ProviderAddBankAccountScreen._borderColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          key: const Key('provider_dropdown_country'),
                          value: _selectedCountry,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded,
                              color: ProviderAddBankAccountScreen._bodyGrey),
                          items: _countryOptions.map((country) {
                            return DropdownMenuItem<String>(
                              value: country,
                              child: Text(
                                country,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: ProviderAddBankAccountScreen._darkNavy,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedCountry = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Bank Name
                    _buildFieldLabel('Bank Name'),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('provider_input_bank_name'),
                      controller: _bankNameController,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: ProviderAddBankAccountScreen._darkNavy,
                      ),
                      decoration: _buildInputDecoration(
                        hintText: 'e.g. Standard Chartered',
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter the bank name.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 4. Account Type Selector (Savings / Current)
                    _buildFieldLabel('Account Type'),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildAccountTypePill(
                              'Savings',
                              const Key('provider_pill_savings'),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: _buildAccountTypePill(
                              'Current',
                              const Key('provider_pill_current'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. Account Number (Obscured with toggle)
                    _buildFieldLabel('Account Number'),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('provider_input_account_number'),
                      controller: _accountNumberController,
                      obscureText: _obscureAccountNumber,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: ProviderAddBankAccountScreen._darkNavy,
                      ),
                      decoration: _buildInputDecoration(
                        hintText: '••••••••••••',
                        suffixIcon: IconButton(
                          key: const Key('provider_btn_toggle_acc_visibility'),
                          icon: Icon(
                            _obscureAccountNumber
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: ProviderAddBankAccountScreen._bodyGrey,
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
                          return 'Please enter the bank account number.';
                        }
                        if (val.trim().length < 6) {
                          return 'Account number must be at least 6 digits.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 6. Confirm Account Number
                    _buildFieldLabel('Confirm Account Number'),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('provider_input_confirm_account_number'),
                      controller: _confirmAccountNumberController,
                      obscureText: _obscureConfirmAccountNumber,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: ProviderAddBankAccountScreen._darkNavy,
                      ),
                      decoration: _buildInputDecoration(
                        hintText: 'Re-enter account number',
                        suffixIcon: IconButton(
                          key: const Key('provider_btn_toggle_confirm_visibility'),
                          icon: Icon(
                            _obscureConfirmAccountNumber
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: ProviderAddBankAccountScreen._bodyGrey,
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
                          return 'Please confirm the bank account number.';
                        }
                        if (val.trim() != _accountNumberController.text.trim()) {
                          return 'Account numbers do not match.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 7. IFSC Code
                    _buildFieldLabel('IFSC Code'),
                    const SizedBox(height: 4),
                    TextFormField(
                      key: const Key('provider_input_ifsc_code'),
                      controller: _ifscController,
                      textCapitalization: TextCapitalization.characters,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: ProviderAddBankAccountScreen._darkNavy,
                      ),
                      decoration: _buildInputDecoration(
                        hintText: 'e.g. SCBL0001234',
                      ),
                      validator: (val) {
                        if (_selectedCountry == 'India') {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter the 11-digit IFSC code.';
                          }
                          if (val.trim().length != 11) {
                            return 'IFSC code must be exactly 11 characters.';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter the 11-digit IFSC code for your branch.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 8. Sort Code
                    _buildFieldLabel('Sort Code'),
                    const SizedBox(height: 4),
                    TextFormField(
                      key: const Key('provider_input_sort_code'),
                      controller: _sortCodeController,
                      keyboardType: TextInputType.text,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: ProviderAddBankAccountScreen._darkNavy,
                      ),
                      decoration: _buildInputDecoration(
                        hintText: 'XX-XX-XX',
                      ),
                      validator: (val) {
                        if (_selectedCountry == 'United Kingdom') {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter the 6-digit sort code.';
                          }
                          final cleaned = val.replaceAll('-', '').trim();
                          if (cleaned.length != 6) {
                            return 'Sort code must be 6 digits (e.g. 30-45-67).';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter the 6-digit sort code for your UK branch.',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Security notice
              Center(
                child: Column(
                  children: [
                    Icon(Icons.receipt_long_rounded,
                        size: 26, color: Colors.grey.shade400),
                    const SizedBox(height: 6),
                    Text(
                      'Your banking data is encrypted and\nsecurity managed by Versal Axis',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Save Account Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('provider_btn_save_bank_account'),
                  onPressed: _isLoading ? null : _handleSaveAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ProviderAddBankAccountScreen._tealColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          'Save Account',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 10),

              // Cancel Button
              Center(
                child: TextButton(
                  key: const Key('provider_btn_cancel_bank_account'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: ProviderAddBankAccountScreen._bodyGrey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isEditing) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        key: const Key('provider_add_bank_btn_back'),
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: ProviderAddBankAccountScreen._tealColor, size: 18),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        isEditing ? 'Edit Bank Details' : 'Add Bank Account',
        style: GoogleFonts.poppins(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: ProviderAddBankAccountScreen._darkNavy,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('provider_add_bank_btn_more'),
          icon: const Icon(Icons.more_vert,
              color: ProviderAddBankAccountScreen._darkNavy),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: ProviderAddBankAccountScreen._darkNavy,
      ),
    );
  }

  Widget _buildAccountTypePill(String type, Key key) {
    final isSelected = _selectedAccountType == type;

    return GestureDetector(
      key: key,
      onTap: () => setState(() => _selectedAccountType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          type,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? ProviderAddBankAccountScreen._tealColor
                : ProviderAddBankAccountScreen._bodyGrey,
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: ProviderAddBankAccountScreen._borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: ProviderAddBankAccountScreen._borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
            color: ProviderAddBankAccountScreen._tealColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
      ),
    );
  }
}

