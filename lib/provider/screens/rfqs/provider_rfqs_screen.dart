import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/provider_rfq_models.dart';
import 'provider_rfq_details_screen.dart';
import '../../repositories/provider_rfq_repository.dart';

/// Provider RFQs Listing Screen (Screenshot 1)
/// Features New / Pending tabs, search, priority badges, and Quote Now actions.
class ProviderRfqsScreen extends StatefulWidget {
  final int initialTab;
  final IProviderRfqRepository? repository;

  const ProviderRfqsScreen({
    super.key,
    this.initialTab = 0,
    this.repository,
  });

  @override
  State<ProviderRfqsScreen> createState() => _ProviderRfqsScreenState();
}

class _ProviderRfqsScreenState extends State<ProviderRfqsScreen> {
  late final IProviderRfqRepository _repository;
  final TextEditingController _searchController = TextEditingController();

  int _selectedTabIndex = 0; // 0 = New, 1 = Pending
  bool _isLoading = true;
  String? _errorMessage;

  List<ProviderRfqModel> _rfqs = [];
  String _searchQuery = '';

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _textGrey = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderRfqRepository();
    _selectedTabIndex = widget.initialTab;
    _loadRfqs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRfqs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final tabKey = _selectedTabIndex == 0 ? 'new' : 'pending';
      final list = await _repository.getProviderRfqs(tab: tabKey);
      if (mounted) {
        setState(() {
          _rfqs = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load RFQs: $e';
          _isLoading = false;
        });
      }
    }
  }

  List<ProviderRfqModel> get _filteredRfqs {
    if (_searchQuery.trim().isEmpty) return _rfqs;
    final query = _searchQuery.trim().toLowerCase();
    return _rfqs.where((rfq) {
      return rfq.title.toLowerCase().contains(query) ||
          rfq.location.toLowerCase().contains(query) ||
          rfq.clientCompany.toLowerCase().contains(query) ||
          rfq.service.toLowerCase().contains(query);
    }).toList();
  }

  void _onTabChanged(int index) {
    if (_selectedTabIndex == index) return;
    setState(() {
      _selectedTabIndex = index;
    });
    _loadRfqs();
  }

  void _navigateToDetails(ProviderRfqModel rfq) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderRfqDetailsScreen(
          rfqId: rfq.id,
          rfqModel: rfq,
          repository: _repository,
        ),
      ),
    ).then((_) {
      _loadRfqs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            _buildTopBar(),

            // Search Bar
            _buildSearchBar(),
            const SizedBox(height: 12),

            // Tabs (New / Pending)
            _buildTabsRow(),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // RFQ Cards List / Empty / Loading / Error
            Expanded(
              child: RefreshIndicator(
                color: _tealColor,
                onRefresh: _loadRfqs,
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          // Back button
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              key: const Key('provider_rfqs_back_button'),
              icon: const Icon(
                Icons.chevron_left_rounded,
                color: _darkNavy,
                size: 24,
              ),
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: 14),

          // Title
          Text(
            'RFQs',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor),
        ),
        child: TextField(
          key: const Key('provider_rfq_search_input'),
          controller: _searchController,
          onChanged: (val) {
            setState(() {
              _searchQuery = val;
            });
          },
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: _darkNavy,
          ),
          decoration: InputDecoration(
            hintText: 'Search requests...',
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 16),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildTabsRow() {
    final newCount = _selectedTabIndex == 0 ? _rfqs.length : 12;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          // New tab
          GestureDetector(
            key: const Key('provider_rfq_tab_new'),
            onTap: () => _onTabChanged(0),
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    _selectedTabIndex == 0 ? 'New ($newCount)' : 'New',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: _selectedTabIndex == 0
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: _selectedTabIndex == 0
                          ? _darkNavy
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                if (_selectedTabIndex == 0)
                  Container(
                    height: 2.5,
                    width: 65,
                    decoration: BoxDecoration(
                      color: _darkNavy,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )
                else
                  const SizedBox(height: 2.5),
              ],
            ),
          ),
          const SizedBox(width: 24),

          // Pending tab
          GestureDetector(
            key: const Key('provider_rfq_tab_pending'),
            onTap: () => _onTabChanged(1),
            behavior: HitTestBehavior.opaque,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Pending',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: _selectedTabIndex == 1
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: _selectedTabIndex == 1
                          ? _darkNavy
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                if (_selectedTabIndex == 1)
                  Container(
                    height: 2.5,
                    width: 55,
                    decoration: BoxDecoration(
                      color: _darkNavy,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )
                else
                  const SizedBox(height: 2.5),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _tealColor),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: Colors.red, size: 36),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 13, color: _textGrey),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _loadRfqs,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _tealColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final displayList = _filteredRfqs;

    if (displayList.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.inbox_outlined,
                    size: 32,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _searchQuery.isNotEmpty
                      ? 'No requests matching "$_searchQuery"'
                      : (_selectedTabIndex == 0
                          ? 'No new requests available'
                          : 'No pending requests at the moment'),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _darkNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _selectedTabIndex == 0
                      ? 'New client requests matching your services will appear here.'
                      : 'Accepted or in-progress requests will appear here.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: _textGrey,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: displayList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final rfq = displayList[index];
        return _buildRfqCard(rfq);
      },
    );
  }

  Widget _buildRfqCard(ProviderRfqModel rfq) {
    final isHighPriority = rfq.priority == ProviderRfqPriority.high;

    return GestureDetector(
      key: Key('provider_rfq_card_${rfq.id}'),
      onTap: () => _navigateToDetails(rfq),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Priority Badge + Chevron Right
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildPriorityBadge(rfq.priority),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFCBD5E1),
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Project Title
            Text(
              rfq.title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _darkNavy,
              ),
            ),
            const SizedBox(height: 6),

            // Location + Time Remaining
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: _textGrey,
                ),
                const SizedBox(width: 4),
                Text(
                  rfq.location,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: _textGrey,
                  ),
                ),
                const SizedBox(width: 14),
                Icon(
                  Icons.access_time_rounded,
                  size: 15,
                  color: isHighPriority
                      ? const Color(0xFFEF4444)
                      : _textGrey,
                ),
                const SizedBox(width: 4),
                Text(
                  rfq.timeRemaining,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: isHighPriority
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isHighPriority
                        ? const Color(0xFFEF4444)
                        : _textGrey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Bottom Row: EST. VALUE & Quote Now button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EST. VALUE',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rfq.formattedValue,
                      style: GoogleFonts.poppins(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _darkNavy,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  key: Key('provider_btn_quote_now_${rfq.id}'),
                  onPressed: () => _navigateToDetails(rfq),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _darkNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    elevation: 0,
                  ),
                  child: Text(
                    'Quote Now',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  Widget _buildPriorityBadge(ProviderRfqPriority priority) {
    Color bg;
    Color textColor;

    switch (priority) {
      case ProviderRfqPriority.high:
        bg = const Color(0xFFFFEBEB);
        textColor = const Color(0xFFEF4444);
        break;
      case ProviderRfqPriority.newRfq:
        bg = const Color(0xFFE0F2FE);
        textColor = const Color(0xFF0284C7);
        break;
      case ProviderRfqPriority.regular:
      case ProviderRfqPriority.normal:
        bg = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF64748B);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        priority.label,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: textColor,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

