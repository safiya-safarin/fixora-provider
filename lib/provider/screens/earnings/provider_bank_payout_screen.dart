import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_earnings_models.dart';
import 'provider_add_bank_account_screen.dart';
import 'provider_bank_accounts_screen.dart';
import '../../repositories/provider_earnings_repository.dart';

/// Screen 3 – Provider Bank & Payout Settings Screen
/// Displays Payout Overview, Preferred Account details with Edit action,
/// Multi-account support with Add Bank Account and Action Required cards,
/// Payout Preferences toggles, and security disclaimer.
class ProviderBankPayoutScreen extends StatefulWidget {
  final IProviderEarningsRepository? repository;
  final List<ProviderBankAccount>? preloadedAccounts;
  final ProviderPayoutPreferences? preloadedPreferences;
  final Future<FilePickerResult?> Function()? filePickerOverride;

  const ProviderBankPayoutScreen({
    super.key,
    this.repository,
    this.preloadedAccounts,
    this.preloadedPreferences,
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
  State<ProviderBankPayoutScreen> createState() =>
      _ProviderBankPayoutScreenState();
}

class _ProviderBankPayoutScreenState extends State<ProviderBankPayoutScreen> {
  late final IProviderEarningsRepository _repository;
  List<ProviderBankAccount> _accounts = [];
  ProviderPayoutPreferences _preferences = const ProviderPayoutPreferences();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderEarningsRepository();
    if (widget.preloadedAccounts != null) {
      _accounts = List.from(widget.preloadedAccounts!);
    }
    if (widget.preloadedPreferences != null) {
      _preferences = widget.preloadedPreferences!;
    }
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final accountsFuture = widget.preloadedAccounts != null
          ? Future.value(widget.preloadedAccounts!)
          : _repository.getBankAccounts();
      final prefsFuture = widget.preloadedPreferences != null
          ? Future.value(widget.preloadedPreferences!)
          : _repository.getPayoutPreferences();

      final results = await Future.wait([accountsFuture, prefsFuture]);

      if (mounted) {
        setState(() {
          _accounts = results[0] as List<ProviderBankAccount>;
          _preferences = results[1] as ProviderPayoutPreferences;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading bank & payout settings: $e');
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
                  ? 'Verification documents uploaded. Your account is now being reviewed.'
                  : 'Failed to upload verification documents.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: success
                ? ProviderBankPayoutScreen._tealColor
                : ProviderBankPayoutScreen._redColor,
          ),
        );
        await _loadData();
      }
    }
  }

  Future<void> _togglePayoutNotifs(bool val) async {
    final updated = _preferences.copyWith(payoutNotifications: val);
    setState(() => _preferences = updated);
    await _repository.updatePayoutPreferences(updated);
  }

  Future<void> _toggleReceiptNotifs(bool val) async {
    final updated =
        _preferences.copyWith(paymentReceiptNotifications: val);
    setState(() => _preferences = updated);
    await _repository.updatePayoutPreferences(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderBankPayoutScreen._backgroundColor,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  ProviderBankPayoutScreen._tealColor,
                ),
              ),
            )
          : RefreshIndicator(
              color: ProviderBankPayoutScreen._tealColor,
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Payout Overview Card
                    _buildPayoutOverviewCard(),
                    const SizedBox(height: 18),

                    // Add Bank Account Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('provider_btn_add_bank_account'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ProviderAddBankAccountScreen(
                                repository: _repository,
                              ),
                            ),
                          ).then((_) => _loadData());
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
                          backgroundColor: ProviderBankPayoutScreen._tealColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Bank Accounts Section
                    Text(
                      'Bank Accounts',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ProviderBankPayoutScreen._darkNavy,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // List of Bank Accounts (Primary & Verification Required)
                    if (_accounts.isEmpty)
                      _buildNoAccountsNotice()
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
                          return _buildVerifiedAccountCard(acc);
                        },
                      ),

                    const SizedBox(height: 24),

                    // Payout Preferences Section
                    _buildPayoutPreferencesSection(),
                    const SizedBox(height: 24),

                    // Security Footer
                    _buildSecurityNotice(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 1,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        key: const Key('provider_bank_payout_btn_back'),
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: ProviderBankPayoutScreen._darkNavy, size: 20),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'Bank & Payout Settings',
        style: GoogleFonts.poppins(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: ProviderBankPayoutScreen._darkNavy,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('provider_bank_payout_btn_more'),
          icon: const Icon(Icons.more_vert,
              color: ProviderBankPayoutScreen._darkNavy),
          onPressed: () {},
        ),
      ],
    );
  }

  // ── PAYOUT OVERVIEW CARD ──
  Widget _buildPayoutOverviewCard() {
    return Container(
      key: const Key('provider_card_payout_overview'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProviderBankPayoutScreen._borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Preferred Payout Method Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Preferred payout method',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: ProviderBankPayoutScreen._bodyGrey,
                ),
              ),
              Row(
                children: [
                  GestureDetector(
                    key: const Key('provider_btn_manage_payout_method'),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProviderBankAccountsScreen(
                            repository: _repository,
                          ),
                        ),
                      ).then((_) => _loadData());
                    },
                    child: Text(
                      'Manage',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ProviderBankPayoutScreen._tealColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _preferences.preferredPayoutMethod,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ProviderBankPayoutScreen._darkNavy,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(color: ProviderBankPayoutScreen._borderColor, height: 1),
          const SizedBox(height: 12),

          // Payout Schedule Status Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Payout schedule status',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: ProviderBankPayoutScreen._bodyGrey,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                      _preferences.payoutScheduleStatus,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(color: ProviderBankPayoutScreen._borderColor, height: 1),
          const SizedBox(height: 12),

          // Next Payout Date
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.calendar_today_rounded,
                    color: Color(0xFF0284C7), size: 16),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Next payout',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: ProviderBankPayoutScreen._bodyGrey,
                    ),
                  ),
                  Text(
                    'Scheduled for ${_preferences.nextPayoutDate ?? 'Nov 15, 2023'}',
                    key: const Key('provider_text_next_payout_date'),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ProviderBankPayoutScreen._darkNavy,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── VERIFIED ACCOUNT CARD ──
  Widget _buildVerifiedAccountCard(ProviderBankAccount acc) {
    return Container(
      key: Key('provider_bank_card_${acc.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProviderBankPayoutScreen._borderColor),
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
                    color: ProviderBankPayoutScreen._tealColor, size: 20),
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
                              color: ProviderBankPayoutScreen._darkNavy,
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
                                color: ProviderBankPayoutScreen._bodyGrey,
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
                        color: ProviderBankPayoutScreen._bodyGrey,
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
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      acc.maskedAccountNumber,
                      key: Key('provider_text_masked_acc_${acc.id}'),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderBankPayoutScreen._darkNavy,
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
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      acc.ifscOrRouting,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderBankPayoutScreen._darkNavy,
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
            child: OutlinedButton.icon(
              key: Key('provider_btn_edit_bank_${acc.id}'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProviderAddBankAccountScreen(
                      repository: _repository,
                      existingAccount: acc,
                    ),
                  ),
                ).then((_) => _loadData());
              },
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: Text(
                'Edit Bank Details',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: ProviderBankPayoutScreen._tealColor,
                side: const BorderSide(
                    color: ProviderBankPayoutScreen._tealColor, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── ACTION REQUIRED / VERIFICATION FAILED CARD ──
  Widget _buildActionRequiredCard(ProviderBankAccount acc) {
    return Container(
      key: Key('provider_card_action_required_${acc.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ProviderBankPayoutScreen._redBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ProviderBankPayoutScreen._redBorder),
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
                    color: ProviderBankPayoutScreen._redColor, size: 20),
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
                        color: ProviderBankPayoutScreen._darkNavy,
                      ),
                    ),
                    Text(
                      acc.subtitle ?? 'Primary Salary Account',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: ProviderBankPayoutScreen._bodyGrey,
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
                    color: ProviderBankPayoutScreen._redColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Error banner
          Row(
            children: [
              const Icon(Icons.info_outline_rounded,
                  color: ProviderBankPayoutScreen._redColor, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  acc.verificationFailureReason ??
                      'Verification failed - please re-upload ID',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: ProviderBankPayoutScreen._redColor,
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
                        color: ProviderBankPayoutScreen._darkNavy,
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
                        color: ProviderBankPayoutScreen._darkNavy,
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
              key: Key('provider_btn_upload_docs_${acc.id}'),
              onPressed: () => _handleUploadDocuments(acc.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: ProviderBankPayoutScreen._redColor,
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

  Widget _buildNoAccountsNotice() {
    return Container(
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderBankPayoutScreen._borderColor),
      ),
      child: Column(
        children: [
          const Icon(Icons.account_balance_outlined,
              size: 40, color: Color(0xFF94A3B8)),
          const SizedBox(height: 8),
          Text(
            'No bank accounts added yet',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: ProviderBankPayoutScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Add your bank account to receive project payouts.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: ProviderBankPayoutScreen._bodyGrey,
            ),
          ),
        ],
      ),
    );
  }

  // ── PAYOUT PREFERENCES ──
  Widget _buildPayoutPreferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payout Preferences',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: ProviderBankPayoutScreen._darkNavy,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ProviderBankPayoutScreen._borderColor),
          ),
          child: Column(
            children: [
              // Notification Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F7F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.notifications_outlined,
                            size: 18,
                            color: ProviderBankPayoutScreen._tealColor),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Payout notifications',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ProviderBankPayoutScreen._darkNavy,
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    key: const Key('provider_switch_payout_notifs'),
                    value: _preferences.payoutNotifications,
                    activeColor: ProviderBankPayoutScreen._tealColor,
                    onChanged: _togglePayoutNotifs,
                  ),
                ],
              ),
              Divider(color: ProviderBankPayoutScreen._borderColor, height: 1),
              // Payment Receipt Notifications
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.receipt_outlined,
                            size: 18, color: Color(0xFF0284C7)),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Payment receipt notifications',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: ProviderBankPayoutScreen._darkNavy,
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    key: const Key('provider_switch_receipt_notifs'),
                    value: _preferences.paymentReceiptNotifications,
                    activeColor: ProviderBankPayoutScreen._tealColor,
                    onChanged: _toggleReceiptNotifs,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── SECURITY NOTICE ──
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
