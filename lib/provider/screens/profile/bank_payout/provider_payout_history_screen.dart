import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../widgets/provider_bottom_nav_widget.dart';
import '../../../models/provider_payout_record.dart';
import 'provider_payout_details_screen.dart';

/// Provider Payout History Screen matching Screenshot 3.
/// Displays summary cards (Paid Out, Pending, Processing),
/// filter tabs (All, Paid, Processing, Pending),
/// and list of payout records with status badges and navigation to Payout Details.
class ProviderPayoutHistoryScreen extends StatefulWidget {
  final List<ProviderPayoutRecord>? initialRecords;

  const ProviderPayoutHistoryScreen({
    super.key,
    this.initialRecords,
  });

  @override
  State<ProviderPayoutHistoryScreen> createState() =>
      _ProviderPayoutHistoryScreenState();
}

class _ProviderPayoutHistoryScreenState
    extends State<ProviderPayoutHistoryScreen> {
  late List<ProviderPayoutRecord> _allRecords;
  String _selectedFilter = 'All';
  final bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Use passed records if provided (e.g. during tests or when loaded from provider session),
    // otherwise default to reference demonstration records matching screenshot 3.
    _allRecords = widget.initialRecords != null
        ? List.from(widget.initialRecords!)
        : List.from(ProviderPayoutRecord.referenceRecords);
  }

  List<ProviderPayoutRecord> get _filteredRecords {
    if (_selectedFilter == 'All') return _allRecords;
    if (_selectedFilter == 'Paid') {
      return _allRecords
          .where((r) => r.status == PayoutStatus.paid)
          .toList();
    }
    if (_selectedFilter == 'Processing') {
      return _allRecords
          .where((r) => r.status == PayoutStatus.processing)
          .toList();
    }
    if (_selectedFilter == 'Pending') {
      return _allRecords
          .where((r) => r.status == PayoutStatus.pending)
          .toList();
    }
    return _allRecords;
  }

  double get _totalPaidOut {
    return _allRecords
        .where((r) => r.status == PayoutStatus.paid)
        .fold(0.0, (sum, r) => sum + r.amount);
  }

  double get _totalPending {
    return _allRecords
        .where((r) => r.status == PayoutStatus.pending)
        .fold(0.0, (sum, r) => sum + r.amount);
  }

  double get _totalProcessing {
    return _allRecords
        .where((r) => r.status == PayoutStatus.processing)
        .fold(0.0, (sum, r) => sum + r.amount);
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _filteredRecords;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards Row (Paid Out, Pending, Process)
            _buildSummaryCards(),
            const SizedBox(height: 20),

            // Filter Tabs (All, Paid, Processing, Pending)
            _buildFilterTabs(),
            const SizedBox(height: 18),

            // Payout List or Empty State
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: CircularProgressIndicator(
                    key: Key('provider_payout_loading_indicator'),
                    color: Color(0xFF0F766E),
                  ),
                ),
              )
            else if (filteredList.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredList.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final record = filteredList[index];
                  return _buildPayoutCard(record);
                },
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 1, // Earnings tab active in reference design
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        key: const Key('provider_payout_history_back_button'),
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: Color(0xFF0F766E),
          size: 24,
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'Payout History',
        key: const Key('provider_payout_history_title'),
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

  Widget _buildSummaryCards() {
    return Row(
      children: [
        // Paid Out Card
        Expanded(
          child: _buildSummaryItem(
            key: const Key('provider_summary_paid_out'),
            label: 'PAID OUT',
            amount: '£${_totalPaidOut.toStringAsFixed(2)}',
            amountColor: const Color(0xFF0F766E),
          ),
        ),
        const SizedBox(width: 10),

        // Pending Card
        Expanded(
          child: _buildSummaryItem(
            key: const Key('provider_summary_pending'),
            label: 'PENDING',
            amount: '£${_totalPending.toStringAsFixed(2)}',
            amountColor: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(width: 10),

        // Processing Card
        Expanded(
          child: _buildSummaryItem(
            key: const Key('provider_summary_processing'),
            label: 'PROCESS',
            amount: '£${_totalProcessing.toStringAsFixed(2)}',
            amountColor: const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem({
    required Key key,
    required String label,
    required String amount,
    required Color amountColor,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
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
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF94A3B8),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amount,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['All', 'Paid', 'Processing', 'Pending'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = _selectedFilter == filter;
          final keyName = 'provider_payout_filter_${filter.toLowerCase()}';

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              key: Key(keyName),
              onTap: () {
                setState(() => _selectedFilter = filter);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF0F766E)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF0F766E)
                        : const Color(0xFFE2E8F0),
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(0xFF0F766E)
                                .withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  filter,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPayoutCard(ProviderPayoutRecord record) {
    return GestureDetector(
      key: Key('provider_payout_card_${record.id}'),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProviderPayoutDetailsScreen(payout: record),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Project Title & Amount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    record.projectTitle,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  record.formattedAmount,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: record.status == PayoutStatus.paid
                        ? const Color(0xFF0F766E)
                        : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Middle Row: Reference and Date
            Text(
              '${record.payoutReference} • ${record.date}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 12),

            // Bottom Row: Status Badge
            _buildStatusBadge(record.status),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(PayoutStatus status) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case PayoutStatus.paid:
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF059669);
        label = 'Paid';
        break;
      case PayoutStatus.processing:
        bg = const Color(0xFFFFFBEB);
        fg = const Color(0xFFD97706);
        label = 'Processing';
        break;
      case PayoutStatus.pending:
        bg = const Color(0xFFF1F5F9);
        fg = const Color(0xFF64748B);
        label = 'Pending';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      key: const Key('provider_payout_empty_state'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF94A3B8),
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No Payouts Found',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'No payout records matching the "$_selectedFilter" filter were found. Completed project payouts will appear here.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
