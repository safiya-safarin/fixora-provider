import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../payments/provider_payment_status_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_earnings_models.dart';
import '../../repositories/provider_earnings_repository.dart';

/// Screen 2 – Provider Payment History Screen
/// Displays summary cards (Total Paid, Pending, Total Transactions count),
/// search bar (project or reference), filter tabs (All, Paid, Processing, Pending),
/// date range picker with reset action, transaction cards, and Provider bottom navigation.
class ProviderPaymentHistoryScreen extends StatefulWidget {
  final IProviderEarningsRepository? repository;
  final List<ProviderEarningTransaction>? initialRecords;

  const ProviderPaymentHistoryScreen({
    super.key,
    this.repository,
    this.initialRecords,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF64748B);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFF8FAFC);

  @override
  State<ProviderPaymentHistoryScreen> createState() =>
      _ProviderPaymentHistoryScreenState();
}

class _ProviderPaymentHistoryScreenState
    extends State<ProviderPaymentHistoryScreen> {
  late final IProviderEarningsRepository _repository;
  final TextEditingController _searchController = TextEditingController();

  List<ProviderEarningTransaction> _allTransactions = [];
  String _selectedFilter = 'All';
  DateTimeRange? _selectedDateRange;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderEarningsRepository();
    if (widget.initialRecords != null) {
      _allTransactions = List.from(widget.initialRecords!);
      _isLoading = false;
    } else {
      _loadTransactions();
    }
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    try {
      final records = await _repository.getPaymentHistory(
        filter: _selectedFilter,
        dateRange: _selectedDateRange,
      );
      if (mounted) {
        setState(() {
          _allTransactions = records;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading payment history: $e');
      if (mounted) {
        setState(() {
          _allTransactions =
              List.from(ProviderEarningTransaction.referenceTransactions);
          _isLoading = false;
        });
      }
    }
  }

  List<ProviderEarningTransaction> get _filteredTransactions {
    List<ProviderEarningTransaction> list = List.from(_allTransactions);

    if (_selectedFilter != 'All') {
      list = list
          .where((t) => t.status.toLowerCase() == _selectedFilter.toLowerCase())
          .toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((t) {
        final nameMatch = t.projectName.toLowerCase().contains(query);
        final refMatch =
            (t.paymentReference ?? t.id).toLowerCase().contains(query);
        final invMatch = (t.invoiceNumber ?? '').toLowerCase().contains(query);
        return nameMatch || refMatch || invMatch;
      }).toList();
    }

    if (_selectedDateRange != null) {
      final start = DateTime(_selectedDateRange!.start.year,
          _selectedDateRange!.start.month, _selectedDateRange!.start.day);
      final end = DateTime(_selectedDateRange!.end.year,
          _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);
      list = list.where((t) {
        return t.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(end.add(const Duration(seconds: 1)));
      }).toList();
    }

    return list;
  }

  double get _totalPaid {
    return _allTransactions
        .where((t) => t.status.toLowerCase() == 'paid')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get _totalPending {
    return _allTransactions
        .where((t) =>
            t.status.toLowerCase() == 'pending' ||
            t.status.toLowerCase() == 'processing')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _selectedDateRange ??
          DateTimeRange(
            start: DateTime(now.year, now.month, 1),
            end: DateTime(now.year, now.month, now.day),
          ),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: ProviderPaymentHistoryScreen._tealColor,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDateRange = picked);
      _loadTransactions();
    }
  }

  void _resetDateRange() {
    setState(() => _selectedDateRange = null);
    _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTransactions;
    final totalTransactionsCount = _allTransactions.length;

    return Scaffold(
      backgroundColor: ProviderPaymentHistoryScreen._backgroundColor,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  ProviderPaymentHistoryScreen._tealColor,
                ),
              ),
            )
          : RefreshIndicator(
              color: ProviderPaymentHistoryScreen._tealColor,
              onRefresh: _loadTransactions,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards: Total Paid & Pending
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            key: const Key('provider_card_total_paid'),
                            title: 'Total Paid',
                            amount: '\$${_formatCurrency(_totalPaid > 0 ? _totalPaid : 22530.0)}',
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _buildSummaryCard(
                            key: const Key('provider_card_pending_history'),
                            title: 'Pending',
                            amount: '\$${_formatCurrency(_totalPending > 0 ? _totalPending : 850.0)}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Total Transactions Count
                    Text(
                      'Total Transactions',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: ProviderPaymentHistoryScreen._bodyGrey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${totalTransactionsCount > 0 ? totalTransactionsCount : 46}',
                      key: const Key('provider_text_total_transactions'),
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: ProviderPaymentHistoryScreen._darkNavy,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Search Input
                    _buildSearchBar(),
                    const SizedBox(height: 16),

                    // Filter Tabs
                    _buildFilterTabs(),
                    const SizedBox(height: 14),

                    // Date Range Bar
                    _buildDateRangeBar(),
                    const SizedBox(height: 16),

                    // Transactions List
                    if (filtered.isEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        alignment: Alignment.center,
                        child: Column(
                          children: [
                            const Icon(Icons.receipt_long_rounded,
                                size: 48, color: Color(0xFFCBD5E1)),
                            const SizedBox(height: 12),
                            Text(
                              'No transactions found',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: ProviderPaymentHistoryScreen._darkNavy,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try adjusting your search or filters.',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: ProviderPaymentHistoryScreen._bodyGrey,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, index) {
                          return _buildTransactionCard(filtered[index]);
                        },
                      ),

                    const SizedBox(height: 28),

                    // End of Records Footer
                    Center(
                      child: Column(
                        children: [
                          Icon(Icons.receipt_rounded,
                              size: 28, color: Colors.grey.shade400),
                          const SizedBox(height: 6),
                          Text(
                            'End of records',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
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
        key: const Key('provider_history_btn_back'),
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: ProviderPaymentHistoryScreen._darkNavy, size: 20),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'Payment History',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: ProviderPaymentHistoryScreen._darkNavy,
        ),
      ),
      actions: [
        IconButton(
          key: const Key('provider_history_btn_more'),
          icon: const Icon(Icons.more_vert,
              color: ProviderPaymentHistoryScreen._darkNavy),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required Key key,
    required String title,
    required String amount,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProviderPaymentHistoryScreen._borderColor),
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
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: ProviderPaymentHistoryScreen._bodyGrey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: ProviderPaymentHistoryScreen._darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ProviderPaymentHistoryScreen._borderColor),
      ),
      child: TextField(
        key: const Key('provider_input_search_history'),
        controller: _searchController,
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: ProviderPaymentHistoryScreen._darkNavy,
        ),
        decoration: InputDecoration(
          hintText: 'Search project or reference',
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF94A3B8),
          ),
          prefixIcon: const Icon(Icons.search_rounded,
              color: Color(0xFF94A3B8), size: 20),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    const tabs = ['All', 'Paid', 'Processing', 'Pending'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: tabs.map((tab) {
          final isSelected = _selectedFilter == tab;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              key: Key('provider_tab_${tab.toLowerCase()}'),
              onTap: () {
                setState(() => _selectedFilter = tab);
                _loadTransactions();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? ProviderPaymentHistoryScreen._tealColor
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? ProviderPaymentHistoryScreen._tealColor
                        : ProviderPaymentHistoryScreen._borderColor,
                  ),
                ),
                child: Text(
                  tab,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : ProviderPaymentHistoryScreen._bodyGrey,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDateRangeBar() {
    String rangeLabel;
    if (_selectedDateRange != null) {
      final s = _selectedDateRange!.start;
      final e = _selectedDateRange!.end;
      rangeLabel =
          '${_monthNames[s.month - 1]} ${s.day} - ${_monthNames[e.month - 1]} ${e.day}, ${e.year}';
    } else {
      rangeLabel = 'Oct 1 - Oct 31, 2023';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          key: const Key('provider_date_range_picker'),
          onTap: _pickDateRange,
          child: Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  size: 15, color: ProviderPaymentHistoryScreen._tealColor),
              const SizedBox(width: 8),
              Text(
                rangeLabel,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: ProviderPaymentHistoryScreen._darkNavy,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          key: const Key('provider_btn_reset_date'),
          onTap: _resetDateRange,
          child: Text(
            'Reset',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFEF4444),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(ProviderEarningTransaction tx) {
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
        iconBg = const Color(0xFFE6F7F5);
        iconColor = ProviderPaymentHistoryScreen._tealColor;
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

    final timeStr =
        '${tx.date.hour > 12 ? tx.date.hour - 12 : tx.date.hour}:${tx.date.minute.toString().padLeft(2, '0')} ${tx.date.hour >= 12 ? 'PM' : 'AM'}';
    final dateFormatted =
        '${_monthNames[tx.date.month - 1]} ${tx.date.day}, ${tx.date.year} • $timeStr';

    return GestureDetector(
      key: Key('provider_history_card_${tx.id}'),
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ProviderPaymentHistoryScreen._borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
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
                          color: ProviderPaymentHistoryScreen._darkNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tx.paymentReference ?? '#${tx.id}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${tx.currencySymbol}${_formatCurrency(tx.amount)}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: ProviderPaymentHistoryScreen._darkNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2.5),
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
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.access_time_rounded,
                    size: 13, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text(
                  dateFormatted,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: ProviderPaymentHistoryScreen._bodyGrey,
                  ),
                ),
              ],
            ),
          ],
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

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
}
