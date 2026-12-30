import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../shared/utils/shared_preferences_helper.dart';
import '../../../widgets/provider_bottom_nav_widget.dart';
import 'provider_bank_account_details_screen.dart';
import 'provider_payout_history_screen.dart';

/// Provider Bank & Payout Settings Screen matching Screenshot 1.
/// Features Teal header banner, Payout Account card with masked details and Edit action,
/// Payout Summary card (£0.00 balance / pending / total),
/// Settings options (Default Account, Payout Notifications toggle, View Payout History),
/// Support footer, and Provider bottom navigation.
class ProviderBankPayoutScreen extends StatefulWidget {
  const ProviderBankPayoutScreen({super.key});

  @override
  State<ProviderBankPayoutScreen> createState() =>
      _ProviderBankPayoutScreenState();
}

class _ProviderBankPayoutScreenState extends State<ProviderBankPayoutScreen> {
  // Payout Account State (Defaults matching reference Screenshot 1)
  String _bankName = 'Barclays';
  String _accountHolderName = 'Versal Care Solutions';
  String _maskedAccountNumber = '**** **** 4882';
  String _sortCode = '30-45-67';
  bool _isVerified = true;

  // Settings State
  bool _payoutNotificationsEnabled = true;

  // Payout Balances (Backend pending -> default £0.00 as in Screenshot 1)
  final String _availableBalance = '£0.00';
  final String _pendingPayout = '£0.00';
  final String _totalPaidOut = '£0.00';

  @override
  void initState() {
    super.initState();
    _loadSavedBankDetails();
    _loadNotificationPreference();
  }

  Future<void> _loadSavedBankDetails() async {
    try {
      final savedDetails =
          await SharedPreferencesHelper.getProviderBankDetails();
      if (savedDetails != null && mounted) {
        setState(() {
          if (savedDetails['bankName'] is String) {
            _bankName = savedDetails['bankName'] as String;
          }
          if (savedDetails['accountHolderName'] is String) {
            _accountHolderName = savedDetails['accountHolderName'] as String;
          }
          if (savedDetails['maskedAccountNumber'] is String) {
            _maskedAccountNumber =
                savedDetails['maskedAccountNumber'] as String;
          }
          if (savedDetails['sortCode'] is String) {
            _sortCode = savedDetails['sortCode'] as String;
          }
          if (savedDetails['isVerified'] is bool) {
            _isVerified = savedDetails['isVerified'] as bool;
          }
        });
      } else {
        // Load company name if present
        final companyName = await SharedPreferencesHelper.getUserName();
        if (companyName != null && companyName.trim().isNotEmpty && mounted) {
          setState(() {
            _accountHolderName = companyName.trim();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _loadNotificationPreference() async {
    try {
      final enabled =
          await SharedPreferencesHelper.getProviderPayoutNotifications();
      if (mounted) {
        setState(() => _payoutNotificationsEnabled = enabled);
      }
    } catch (_) {}
  }

  Future<void> _togglePayoutNotifications(bool val) async {
    setState(() => _payoutNotificationsEnabled = val);
    await SharedPreferencesHelper.saveProviderPayoutNotifications(val);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Teal Header Banner
          _buildTealHeader(),

          // Scrollable Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Payout Account Card
                  _buildPayoutAccountCard(),
                  const SizedBox(height: 18),

                  // 2. Payout Summary Card
                  _buildPayoutSummaryCard(),
                  const SizedBox(height: 18),

                  // 3. Settings Options
                  _buildSettingsOptions(),
                  const SizedBox(height: 24),

                  // 4. Having trouble with payouts? Footer
                  _buildFooter(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 4, // Profile tab is active
      ),
    );
  }

  // ── TEAL HEADER BANNER ──
  Widget _buildTealHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 16,
        right: 16,
        bottom: 24,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0F766E),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        children: [
          // Circular Back Button
          GestureDetector(
            key: const Key('provider_bank_payout_back_button'),
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Title
          Text(
            'Bank & Payout Settings',
            key: const Key('provider_bank_payout_title'),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ── 1. PAYOUT ACCOUNT CARD ──
  Widget _buildPayoutAccountCard() {
    return Container(
      key: const Key('provider_card_payout_account'),
      padding: const EdgeInsets.all(18),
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
          // Section Title & Subtitle
          Text(
            'Payout Account',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Your verified bank account for receiving payouts.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),

          // Inner Bank Info Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                // Bank Icon Box
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F7F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: Color(0xFF0F766E),
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Bank Name & Account Holder Name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _bankName,
                        key: const Key('provider_bank_name_display'),
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _accountHolderName,
                        key: const Key('provider_account_holder_display'),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),

                // Status Badge (VERIFIED)
                Container(
                  key: const Key('provider_bank_verified_badge'),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isVerified
                        ? const Color(0xFFECFDF5)
                        : const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _isVerified ? 'VERIFIED' : 'PENDING',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: _isVerified
                          ? const Color(0xFF059669)
                          : const Color(0xFFD97706),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Account Number Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Account Number',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                _maskedAccountNumber,
                key: const Key('provider_masked_account_number'),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Sort Code Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sort Code',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                _sortCode,
                key: const Key('provider_sort_code_display'),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Edit Bank Details Action
          Center(
            child: TextButton(
              key: const Key('provider_btn_edit_bank_details'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProviderBankAccountDetailsScreen(),
                  ),
                ).then((_) => _loadSavedBankDetails());
              },
              child: Text(
                'Edit Bank Details',
                style: GoogleFonts.poppins(
                  fontSize: 14,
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

  // ── 2. PAYOUT SUMMARY CARD ──
  Widget _buildPayoutSummaryCard() {
    return Container(
      key: const Key('provider_card_payout_summary'),
      padding: const EdgeInsets.all(18),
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
          // Available Balance
          Text(
            'Available Balance',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _availableBalance,
            key: const Key('provider_available_balance'),
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 18),

          const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),

          // Pending Payout & Total Paid Out Row
          Row(
            children: [
              // Pending Payout
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PENDING PAYOUT',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _pendingPayout,
                      key: const Key('provider_pending_payout'),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),

              // Total Paid Out
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL PAID OUT',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _totalPaidOut,
                      key: const Key('provider_total_paid_out'),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 3. SETTINGS OPTIONS ──
  Widget _buildSettingsOptions() {
    return Column(
      children: [
        // Option 1: Default Payout Account
        _buildSettingsTile(
          key: const Key('provider_option_default_account'),
          icon: Icons.account_balance_outlined,
          iconBgColor: const Color(0xFFEFF6FF),
          iconColor: const Color(0xFF2563EB),
          title: 'Default Payout Account',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF94A3B8),
            size: 22,
          ),
          onTap: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '$_bankName is currently configured as your primary payout account.',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                ),
                backgroundColor: const Color(0xFF0F766E),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),

        // Option 2: Payout Notifications
        _buildSettingsTile(
          key: const Key('provider_option_payout_notifications'),
          icon: Icons.notifications_active_outlined,
          iconBgColor: const Color(0xFFFAF5FF),
          iconColor: const Color(0xFF9333EA),
          title: 'Payout Notifications',
          trailing: Switch(
            key: const Key('provider_switch_payout_notifications'),
            value: _payoutNotificationsEnabled,
            activeColor: const Color(0xFF0F766E),
            activeTrackColor: const Color(0xFF0F766E).withValues(alpha: 0.3),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFCBD5E1),
            onChanged: _togglePayoutNotifications,
          ),
          onTap: () =>
              _togglePayoutNotifications(!_payoutNotificationsEnabled),
        ),
        const SizedBox(height: 10),

        // Option 3: View Payout History
        _buildSettingsTile(
          key: const Key('provider_option_view_payout_history'),
          icon: Icons.receipt_long_outlined,
          iconBgColor: const Color(0xFFFFF7ED),
          iconColor: const Color(0xFFEA580C),
          title: 'View Payout History',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF94A3B8),
            size: 22,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProviderPayoutHistoryScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSettingsTile({
    required Key key,
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required Widget trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  // ── 4. FOOTER ──
  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Text(
            'Having trouble with payouts?',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          GestureDetector(
            key: const Key('provider_btn_contact_support_footer'),
            onTap: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'MasonBees Provider Support is available at support@masonbees.co.uk or +44 20 7123 4567.',
                    style:
                        GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                  ),
                  backgroundColor: const Color(0xFF0F766E),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            child: Text(
              'Contact Support Center',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

