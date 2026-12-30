import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../home/provider_home_screen.dart';
import '../payments/provider_payment_status_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_earnings_models.dart';
import 'provider_bank_payout_screen.dart';
import 'provider_payment_history_screen.dart';
import '../../repositories/provider_earnings_repository.dart';

/// Screen 1 – Provider Earnings Overview
/// Displays Teal Earnings Summary Card, 4 Financial Metric Cards,
/// Historical Earnings Chart with period filter, Recent Earnings stream,
/// Bank & Payout Settings navigation, and Provider bottom navigation.
class ProviderEarningsScreen extends StatefulWidget {
  final IProviderEarningsRepository? repository;
  final ProviderEarningsSummary? preloadedSummary;

  const ProviderEarningsScreen({
    super.key,
    this.repository,
    this.preloadedSummary,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _tealDark = Color(0xFF115E59);
  static const Color _lightMint = Color(0xFFE6F7F5);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF64748B);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFF8FAFC);

  @override
  State<ProviderEarningsScreen> createState() => _ProviderEarningsScreenState();
}

class _ProviderEarningsScreenState extends State<ProviderEarningsScreen> {
  late final IProviderEarningsRepository _repository;
  ProviderEarningsSummary? _summary;
  List<ProviderEarningsChartPoint> _chartPoints = [];
  List<ProviderEarningTransaction> _recentEarnings = [];
  String _selectedChartPeriod = 'Last 6 Months';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderEarningsRepository();
    _summary = widget.preloadedSummary;
    _verifyProviderAndLoad();
  }

  Future<void> _verifyProviderAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    final accountType = prefs.getString('account_type');

    if (accountType != null &&
        accountType.isNotEmpty &&
        accountType.toLowerCase() != 'provider') {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unauthorized: Only Providers can access the Earnings module.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
      return;
    }

    await _loadEarningsData();
  }

  Future<void> _loadEarningsData() async {
    setState(() => _isLoading = true);
    try {
      final summaryFuture = _summary != null
          ? Future.value(_summary)
          : _repository.getEarningsSummary();
      final chartFuture =
          _repository.getEarningsChart(period: _selectedChartPeriod);
      final recentFuture = _repository.getRecentEarnings(limit: 5);

      final results = await Future.wait([
        summaryFuture,
        chartFuture,
        recentFuture,
      ]);

      if (mounted) {
        setState(() {
          _summary = results[0] as ProviderEarningsSummary;
          _chartPoints = results[1] as List<ProviderEarningsChartPoint>;
          _recentEarnings = results[2] as List<ProviderEarningTransaction>;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading provider earnings: $e');
      if (mounted) {
        setState(() {
          _summary ??= ProviderEarningsSummary.reference;
          _chartPoints =
              List.from(ProviderEarningsChartPoint.referenceSeries);
          _recentEarnings =
              List.from(ProviderEarningTransaction.referenceTransactions);
          _isLoading = false;
        });
      }
    }
  }

  void _handlePayoutNow() {
    final available = _summary?.availableForPayout ?? 0.0;
    final currency = _summary?.currencySymbol ?? '\$';

    if (available <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No payable balance available for payout at this time.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: const Color(0xFFD97706),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Request Payout',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: ProviderEarningsScreen._darkNavy,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Available balance for payout:',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: ProviderEarningsScreen._bodyGrey,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$currency${available.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: ProviderEarningsScreen._tealColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Payouts are processed to your preferred bank account within 2-3 business days.',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: ProviderEarningsScreen._bodyGrey,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: ProviderEarningsScreen._bodyGrey),
            ),
          ),
          ElevatedButton(
            key: const Key('provider_dialog_btn_confirm_payout'),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final success = await _repository.requestPayout(amount: available);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Payout request submitted successfully!'
                          : 'Failed to submit payout request.',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: success
                        ? ProviderEarningsScreen._tealColor
                        : const Color(0xFFDC2626),
                  ),
                );
                if (success && widget.preloadedSummary == null) {
                  _summary = null;
                }
                await _loadEarningsData();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ProviderEarningsScreen._tealColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Confirm Payout',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = _summary ?? ProviderEarningsSummary.reference;
    final currency = summary.currencySymbol;

    return Scaffold(
      backgroundColor: ProviderEarningsScreen._backgroundColor,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  ProviderEarningsScreen._tealColor,
                ),
              ),
            )
          : RefreshIndicator(
              color: ProviderEarningsScreen._tealColor,
              onRefresh: _loadEarningsData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Teal Earnings Summary Card
                    _buildTealSummaryCard(summary, currency),
                    const SizedBox(height: 16),

                    // Financial Summary 2x2 Grid
                    _buildFinancialGrid(summary, currency),
                    const SizedBox(height: 24),

                    // Earnings Over Time Chart
                    _buildEarningsChartSection(currency),
                    const SizedBox(height: 24),

                    // Recent Earnings Section
                    _buildRecentEarningsSection(currency),
                    const SizedBox(height: 28),

                    // Bank & Payout Settings Footer Row
                    _buildBankSettingsFooter(),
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

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        key: const Key('provider_earnings_btn_back'),
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: ProviderEarningsScreen._darkNavy, size: 20),
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => ProviderHomeScreen()),
              (route) => false,
            );
          }
        },
      ),
      title: Text(
        'Earnings',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: ProviderEarningsScreen._darkNavy,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('provider_earnings_btn_more'),
          icon: const Icon(Icons.more_vert,
              color: ProviderEarningsScreen._darkNavy),
          onPressed: () {},
        ),
      ],
    );
  }

  // ── TEAL SUMMARY CARD ──
  Widget _buildTealSummaryCard(
      ProviderEarningsSummary summary, String currency) {
    return Container(
      key: const Key('provider_earnings_summary_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ProviderEarningsScreen._tealColor,
            ProviderEarningsScreen._tealDark,
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: ProviderEarningsScreen._tealColor.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Total Earnings & Wallet Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Earnings (${summary.periodLabel})',
                    key: const Key('provider_text_total_earnings_label'),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$currency${_formatCurrencyWithDecimals(summary.totalEarnings)}',
                    key: const Key('provider_text_total_earnings'),
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.arrow_upward_rounded,
                          color: Color(0xFF86EFAC), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '+${summary.changePercentage.toInt()}% from last month',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF86EFAC),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          Divider(color: Colors.white.withValues(alpha: 0.2), height: 1),
          const SizedBox(height: 16),

          // Bottom Row: Available for Payout & Payout Now Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Available for Payout',
                      key: const Key('provider_text_available_payout_label'),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$currency${_formatCurrencyWithDecimals(summary.availableForPayout)}',
                      key: const Key('provider_text_available_payout'),
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                key: const Key('provider_btn_payout_now'),
                onPressed: _handlePayoutNow,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: ProviderEarningsScreen._tealColor,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'Payout Now',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ProviderEarningsScreen._tealColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── FINANCIAL SUMMARY 2X2 GRID ──
  Widget _buildFinancialGrid(ProviderEarningsSummary summary, String currency) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                key: const Key('provider_card_total_earned'),
                label: 'Total Earned',
                value: '$currency${_formatCurrency(summary.totalEarned)}',
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildMetricCard(
                key: const Key('provider_card_pending'),
                label: 'Pending',
                value: '$currency${_formatCurrency(summary.pendingPayout)}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                key: const Key('provider_card_available'),
                label: 'Available',
                value: '$currency${_formatCurrency(summary.availableForPayout)}',
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildMetricCard(
                key: const Key('provider_card_total_paid_out'),
                label: 'Total Paid Out',
                value: '$currency${_formatCurrency(summary.totalPaidOut)}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required Key key,
    required String label,
    required String value,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderEarningsScreen._borderColor),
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
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ProviderEarningsScreen._bodyGrey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: ProviderEarningsScreen._darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  // ── EARNINGS CHART SECTION ──
  Widget _buildEarningsChartSection(String currency) {
    return Container(
      key: const Key('provider_earnings_chart_container'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ProviderEarningsScreen._borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title & Period Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Earnings Over Time',
                  key: const Key('provider_earnings_chart_title'),
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ProviderEarningsScreen._darkNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ProviderEarningsScreen._backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: ProviderEarningsScreen._borderColor),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const Key('provider_dropdown_chart_filter'),
                    value: _selectedChartPeriod,
                    isDense: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 16, color: ProviderEarningsScreen._bodyGrey),
                    items: const [
                      DropdownMenuItem(
                        value: 'Last 6 Months',
                        child: Text('Last 6 Months'),
                      ),
                      DropdownMenuItem(
                        value: 'Last 3 Months',
                        child: Text('Last 3 Months'),
                      ),
                      DropdownMenuItem(
                        value: 'Last 1 Year',
                        child: Text('Last 1 Year'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedChartPeriod = val);
                        _loadEarningsData();
                      }
                    },
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: ProviderEarningsScreen._darkNavy,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Custom Chart Canvas
          if (_chartPoints.isEmpty)
            Container(
              height: 160,
              alignment: Alignment.center,
              child: Text(
                'No earnings data available for this period',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: ProviderEarningsScreen._bodyGrey,
                ),
              ),
            )
          else
            SizedBox(
              height: 160,
              child: CustomPaint(
                key: const Key('provider_earnings_chart'),
                painter: _EarningsLineChartPainter(
                  points: _chartPoints,
                  lineColor: ProviderEarningsScreen._tealColor,
                ),
                child: Container(),
              ),
            ),
        ],
      ),
    );
  }

  // ── RECENT EARNINGS SECTION ──
  Widget _buildRecentEarningsSection(String currency) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Earnings',
              key: const Key('provider_recent_earnings_title'),
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ProviderEarningsScreen._darkNavy,
              ),
            ),
            GestureDetector(
              key: const Key('provider_btn_view_all_earnings'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProviderPaymentHistoryScreen(
                      repository: _repository,
                    ),
                  ),
                );
              },
              child: Text(
                'View All',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ProviderEarningsScreen._tealColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (_recentEarnings.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ProviderEarningsScreen._borderColor),
            ),
            child: Text(
              'No recent earnings found.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: ProviderEarningsScreen._bodyGrey,
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recentEarnings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, index) {
              final tx = _recentEarnings[index];
              return _buildTransactionItem(tx);
            },
          ),
      ],
    );
  }

  Widget _buildTransactionItem(ProviderEarningTransaction tx) {
    IconData icon;
    Color iconBg;
    Color iconColor;

    switch (tx.category.toLowerCase()) {
      case 'hvac':
        icon = Icons.ac_unit_rounded;
        iconBg = const Color(0xFFE0F2FE);
        iconColor = const Color(0xFF0284C7);
        break;
      case 'plumbing':
        icon = Icons.water_drop_rounded;
        iconBg = const Color(0xFFECFDF5);
        iconColor = const Color(0xFF059669);
        break;
      case 'electrical':
        icon = Icons.bolt_rounded;
        iconBg = const Color(0xFFFEF3C7);
        iconColor = const Color(0xFFD97706);
        break;
      default:
        icon = Icons.cleaning_services_rounded;
        iconBg = ProviderEarningsScreen._lightMint;
        iconColor = ProviderEarningsScreen._tealColor;
    }

    Color statusBg;
    Color statusTextColor;
    String statusLabel = tx.status.toUpperCase();

    if (tx.status.toLowerCase() == 'paid') {
      statusBg = const Color(0xFFDCFCE7);
      statusTextColor = const Color(0xFF16A34A);
    } else if (tx.status.toLowerCase() == 'processing') {
      statusBg = const Color(0xFFFEF3C7);
      statusTextColor = const Color(0xFFD97706);
    } else {
      statusBg = const Color(0xFFF1F5F9);
      statusTextColor = const Color(0xFF64748B);
    }

    final dateStr =
        '${_monthNames[tx.date.month - 1]} ${tx.date.day}, ${tx.date.year}';

    return GestureDetector(
      key: Key('provider_txn_item_${tx.id}'),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProviderPaymentStatusScreen(
              projectId: tx.projectId,
              invoiceNumber: tx.invoiceNumber,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ProviderEarningsScreen._borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tx.projectName,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ProviderEarningsScreen._darkNavy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateStr,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: ProviderEarningsScreen._bodyGrey,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${tx.currencySymbol}${_formatCurrencyWithDecimals(tx.amount)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ProviderEarningsScreen._darkNavy,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: statusTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── BANK SETTINGS FOOTER ──
  Widget _buildBankSettingsFooter() {
    return Center(
      child: InkWell(
        key: const Key('provider_btn_bank_payout_settings'),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProviderBankPayoutScreen(
                repository: _repository,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.settings_outlined,
                  size: 18, color: ProviderEarningsScreen._darkNavy),
              const SizedBox(width: 8),
              Text(
                'Bank & Payout Settings',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ProviderEarningsScreen._darkNavy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    final parts = amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2).split('.');
    final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
    parts[0] = parts[0].replaceAll(reg, ',');
    return parts.join('.');
  }

  String _formatCurrencyWithDecimals(double amount) {
    final parts = amount.toStringAsFixed(2).split('.');
    final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
    parts[0] = parts[0].replaceAll(reg, ',');
    return parts.join('.');
  }

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
}

/// Custom line chart painter rendering smooth curve with gradient fill and data points
class _EarningsLineChartPainter extends CustomPainter {
  final List<ProviderEarningsChartPoint> points;
  final Color lineColor;

  _EarningsLineChartPainter({
    required this.points,
    required this.lineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final double paddingLeft = 45.0;
    final double paddingBottom = 25.0;
    final double chartWidth = size.width - paddingLeft;
    final double chartHeight = size.height - paddingBottom;

    // Y Grid lines and values: 4500, 3000, 1500
    final gridPaint = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..strokeWidth = 1.0;

    final textStyle = GoogleFonts.poppins(
      fontSize: 10,
      color: const Color(0xFF94A3B8),
    );

    const yValues = [4500.0, 3000.0, 1500.0];
    const maxVal = 5000.0;

    for (final yVal in yValues) {
      final y = chartHeight - (yVal / maxVal * chartHeight);
      canvas.drawLine(
        Offset(paddingLeft, y),
        Offset(size.width, y),
        gridPaint,
      );

      final textPainter = TextPainter(
        text: TextSpan(text: yVal.toInt().toString(), style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(paddingLeft - textPainter.width - 8, y - 6),
      );
    }

    // Coordinates for points
    final coordinates = <Offset>[];
    final stepX = chartWidth / (points.length - 1);

    for (int i = 0; i < points.length; i++) {
      final x = paddingLeft + (i * stepX);
      final y = chartHeight - (points[i].amount / maxVal * chartHeight);
      coordinates.add(Offset(x, y.clamp(10, chartHeight)));

      // X-axis label
      final textPainter = TextPainter(
        text: TextSpan(text: points[i].month, style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(x - (textPainter.width / 2), size.height - 18),
      );
    }

    // Path for line and gradient
    final linePath = Path();
    linePath.moveTo(coordinates.first.dx, coordinates.first.dy);

    for (int i = 0; i < coordinates.length - 1; i++) {
      final p0 = coordinates[i];
      final p1 = coordinates[i + 1];
      final controlX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    // Gradient fill under the curve
    final fillPath = Path.from(linePath);
    fillPath.lineTo(coordinates.last.dx, chartHeight);
    fillPath.lineTo(coordinates.first.dx, chartHeight);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.25),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, chartHeight));

    canvas.drawPath(fillPath, fillPaint);

    // Line stroke
    final strokePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);

    // Points on the line
    final dotPaint = Paint()..color = lineColor;
    final dotInnerPaint = Paint()..color = Colors.white;

    for (final coord in coordinates) {
      canvas.drawCircle(coord, 4.0, dotPaint);
      canvas.drawCircle(coord, 2.0, dotInnerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _EarningsLineChartPainter oldDelegate) => true;
}
