import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_earnings_models.dart';
import 'provider_add_bank_account_screen.dart';
import '../../repositories/provider_earnings_repository.dart';

/// Screen 4 – Provider Bank Accounts Management Screen
/// Specifically manages multiple bank accounts, preferred payout designations,
/// action-required verification resolution, document uploads, and account editing.
class ProviderBankAccountsScreen extends StatefulWidget {
  final IProviderEarningsRepository? repository;
  final List<ProviderBankAccount>? preloadedAccounts;
  final Future<FilePickerResult?> Function()? filePickerOverride;

  const ProviderBankAccountsScreen({
    super.key,
    this.repository,
    this.preloadedAccounts,
    this.filePickerOverride,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF64748B);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _redColor = Color(0xFFDC2626);
  static const Color _redBg = Color(0xFFFEF2F2);
  static const Color _redBorder = Color(0xFFFECACA);

  @override
  State<ProviderBankAccountsScreen> createState() =>
      _ProviderBankAccountsScreenState();
}

class _ProviderBankAccountsScreenState
    extends State<ProviderBankAccountsScreen> {
  late final IProviderEarningsRepository _repository;
  List<ProviderBankAccount> _accounts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderEarningsRepository();
    if (widget.preloadedAccounts != null) {
      _accounts = List.from(widget.preloadedAccounts!);
      _isLoading = false;
    } else {
      _loadAccounts();
    }
  }

  Future<void> _loadAccounts() async {
    setState(() => _isLoading = true);
    try {
      final accounts = await _repository.getBankAccounts();
      if (mounted) {
        setState(() {
          _accounts = accounts;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading bank accounts: $e');
      if (mounted) {
        setState(() {
          _accounts = [
            ProviderBankAccount.primaryAccount,
            ProviderBankAccount.actionRequiredAccount,
          ];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleDeleteAccount(ProviderBankAccount acc) async {
    final repo = _repository;
    if (repo is IProviderBankAccountControls) {
      final success = await repo.deleteBankAccount(acc.id);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Bank account removed.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: ProviderBankAccountsScreen._tealColor,
          ),
        );
        await _loadAccounts();
      }
    }
  }

  Future<void> _handleSetPreferred(String accountId) async {
    final success = await _repository.setPreferredBankAccount(accountId);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Preferred payout account updated.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: ProviderBankAccountsScreen._tealColor,
        ),
      );
      await _loadAccounts();
    }
  }

  Future<void> _handleUploadDocuments(String accountId) async {
    String? chosenFile;
    if (widget.filePickerOverride != null) {
      final res = await widget.filePickerOverride!();
      if (res != null && res.files.isNotEmpty) {
        chosenFile = res.files.first.path ?? res.files.first.name;
      }
    } else {
      try {
        final res = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        );
        if (res != null && res.files.isNotEmpty) {
          chosenFile = res.files.first.path ?? res.files.first.name;
        }
      } catch (e) {
        chosenFile = 'bank_id_proof_${DateTime.now().millisecondsSinceEpoch}.pdf';
      }
    }

    if (chosenFile != null && chosenFile.isNotEmpty) {
      final success = await _repository.uploadVerificationDocument(
          accountId, chosenFile);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Verification documents uploaded. Your account is being reviewed.'
                  : 'Failed to upload verification documents.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: success
                ? ProviderBankAccountsScreen._tealColor
                : ProviderBankAccountsScreen._redColor,
          ),
        );
        await _loadAccounts();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderBankAccountsScreen._backgroundColor,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  ProviderBankAccountsScreen._tealColor,
                ),
              ),
            )
          : RefreshIndicator(
              color: ProviderBankAccountsScreen._tealColor,
              onRefresh: _loadAccounts,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Add Bank Account Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('provider_btn_accounts_add_bank'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProviderAddBankAccountScreen(
                                repository: _repository,
                              ),
                            ),
                          ).then((_) => _loadAccounts());
                        },
                        icon: const Icon(Icons.add, size: 20),
                        label: Text(
                          'Add Bank Account',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ProviderBankAccountsScreen._tealColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Header
                    Text(
                      'Connected Bank Accounts',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ProviderBankAccountsScreen._darkNavy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_accounts.isEmpty)
                      _buildEmptyState()
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _accounts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (ctx, index) {
                          final acc = _accounts[index];
                          if (acc.verificationStatus == 'action_required' ||
                              acc.verificationStatus == 'failed') {
                            return _buildActionRequiredCard(acc);
                          }
                          return _buildAccountCard(acc);
                        },
                      ),

                    const SizedBox(height: 28),
                    _buildSecurityNotice(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 3,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        key: const Key('provider_accounts_btn_back'),
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: ProviderBankAccountsScreen._darkNavy, size: 20),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'Bank Accounts',
        style: GoogleFonts.poppins(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: ProviderBankAccountsScreen._darkNavy,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('provider_accounts_btn_more'),
          icon: const Icon(Icons.more_vert,
              color: ProviderBankAccountsScreen._darkNavy),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildAccountCard(ProviderBankAccount acc) {
    return Container(
      key: Key('provider_account_item_${acc.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: acc.isPreferred
              ? ProviderBankAccountsScreen._tealColor
              : ProviderBankAccountsScreen._borderColor,
          width: acc.isPreferred ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F7F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.account_balance_rounded,
                    color: ProviderBankAccountsScreen._tealColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            acc.bankName,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: ProviderBankAccountsScreen._darkNavy,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (acc.isPreferred) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'CURRENT',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: ProviderBankAccountsScreen._bodyGrey,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      acc.accountHolderName,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: ProviderBankAccountsScreen._bodyGrey,
                      ),
                    ),
                  ],
                ),
              ),
              if (acc.isVerified)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check, size: 12, color: Color(0xFF16A34A)),
                      const SizedBox(width: 3),
                      Text(
                        'VERIFIED',
                        style: GoogleFonts.poppins(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACCOUNT NUMBER',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      acc.maskedAccountNumber,
                      key: Key('provider_accounts_text_masked_${acc.id}'),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderBankAccountsScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'IFSC/ROUTING',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      acc.ifscOrRouting,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderBankAccountsScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: Key('provider_accounts_btn_edit_${acc.id}'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProviderAddBankAccountScreen(
                          repository: _repository,
                          existingAccount: acc,
                        ),
                      ),
                    ).then((_) => _loadAccounts());
                  },
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(
                    'Edit Details',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ProviderBankAccountsScreen._tealColor,
                    side: const BorderSide(
                        color: ProviderBankAccountsScreen._tealColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              if (!acc.isPreferred && acc.isVerified) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    key: Key('provider_accounts_btn_set_preferred_${acc.id}'),
                    onPressed: () => _handleSetPreferred(acc.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ProviderBankAccountsScreen._tealColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: Text(
                      'Make Preferred',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
              if (!acc.isPreferred) ...[
                const SizedBox(width: 8),
                IconButton(
                  key: Key('provider_accounts_btn_delete_${acc.id}'),
                  onPressed: () => _handleDeleteAccount(acc),
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: ProviderBankAccountsScreen._redColor,
                    size: 20,
                  ),
                  tooltip: 'Remove bank account',
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionRequiredCard(ProviderBankAccount acc) {
    return Container(
      key: Key('provider_accounts_card_action_req_${acc.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ProviderBankAccountsScreen._redBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProviderBankAccountsScreen._redBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.account_balance_rounded,
                    color: ProviderBankAccountsScreen._redColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      acc.bankName,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: ProviderBankAccountsScreen._darkNavy,
                      ),
                    ),
                    Text(
                      acc.subtitle ?? 'Primary Salary Account',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: ProviderBankAccountsScreen._bodyGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'ACTION REQUIRED',
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: ProviderBankAccountsScreen._redColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: ProviderBankAccountsScreen._redColor, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  acc.verificationFailureReason ??
                      'Verification failed - please re-upload ID',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: ProviderBankAccountsScreen._redColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACCOUNT NUMBER',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      acc.maskedAccountNumber,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderBankAccountsScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'IFSC/ROUTING',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      acc.ifscOrRouting,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderBankAccountsScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              key: Key('provider_accounts_btn_upload_${acc.id}'),
              onPressed: () => _handleUploadDocuments(acc.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: ProviderBankAccountsScreen._redColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Upload Documents',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderBankAccountsScreen._borderColor),
      ),
      child: Column(
        children: [
          const Icon(Icons.account_balance_outlined,
              size: 40, color: Color(0xFF94A3B8)),
          const SizedBox(height: 8),
          Text(
            'No bank accounts configured',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ProviderBankAccountsScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add an account to receive project payout earnings.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: ProviderBankAccountsScreen._bodyGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityNotice() {
    return Center(
      child: Column(
        children: [
          Icon(Icons.receipt_long_rounded,
              size: 26, color: Colors.grey.shade400),
          const SizedBox(height: 6),
          Text(
            'Security managed by Versal Axis',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
