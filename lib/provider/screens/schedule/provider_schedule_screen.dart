import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/provider_project_model.dart';
import '../projects/provider_project_details_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_schedule_job.dart';
import 'provider_full_calendar_screen.dart';

/// Provider Schedule Screen matching the UI reference mockup.
/// Features a dark teal header, floating selected date card with calendar trigger,
/// Today/Week/Month filter tabs, chronological timeline cards, and Upcoming jobs list.
class ProviderScheduleScreen extends StatefulWidget {
  final List<ProviderScheduleJob>? initialJobs;
  final DateTime? initialDate;
  final bool simulateError;

  const ProviderScheduleScreen({
    super.key,
    this.initialJobs,
    this.initialDate,
    this.simulateError = false,
  });

  @override
  State<ProviderScheduleScreen> createState() => _ProviderScheduleScreenState();
}

class _ProviderScheduleScreenState extends State<ProviderScheduleScreen> {
  late DateTime _selectedDate;
  String _selectedFilter = 'Today'; // 'Today', 'Week', 'Month'

  bool _isLoading = false;
  String? _errorMessage;
  late List<ProviderScheduleJob> _jobs;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _selectedDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );

    _loadScheduleData();
  }

  void _loadScheduleData() {
    if (widget.simulateError) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load provider schedule. Please try again.';
        _jobs = [];
      });
      return;
    }

    setState(() {
      _isLoading = false;
      _errorMessage = null;
      // If initialJobs is provided (e.g. from tests or caller), use it.
      // Otherwise default to reference sample jobs for design fidelity while
      // backend API is pending.
      final initial = widget.initialJobs ??
          ProviderScheduleJob.referenceSampleJobs(_selectedDate);
      _jobs = _applySessionStatuses(initial);
    });
  }

  List<ProviderScheduleJob> _applySessionStatuses(List<ProviderScheduleJob> jobList) {
    return jobList.map((job) {
      final status = ProviderProjectRepository.getProjectStatus(job.id);
      if (status == ProviderProjectStatus.inProgress) {
        return job.copyWith(status: ProviderJobStatus.inProgress);
      }
      return job;
    }).toList();
  }

  Future<void> _openFullCalendar() async {
    final result = await Navigator.of(context).push<DateTime>(
      MaterialPageRoute(
        builder: (_) => ProviderFullCalendarScreen(
          initialDate: _selectedDate,
          jobs: _jobs,
        ),
      ),
    );

    if (mounted) {
      setState(() {
        if (result != null) {
          _selectedDate = DateTime(result.year, result.month, result.day);
        }
        _jobs = _applySessionStatuses(_jobs);
      });
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  List<ProviderScheduleJob> _getFilteredJobs() {
    List<ProviderScheduleJob> filtered = [];

    switch (_selectedFilter) {
      case 'Today':
        filtered = _jobs.where((j) => j.isSameDay(_selectedDate)).toList();
        break;
      case 'Week':
        filtered = _jobs.where((j) => j.isSameWeek(_selectedDate)).toList();
        break;
      case 'Month':
        filtered = _jobs.where((j) => j.isSameMonth(_selectedDate)).toList();
        break;
    }

    filtered.sort((a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime));
    return filtered;
  }

  List<ProviderScheduleJob> _getUpcomingJobs() {
    final endOfSelectedDay = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      23,
      59,
      59,
    );

    final upcoming = _jobs
        .where((j) => j.scheduledDateTime.isAfter(endOfSelectedDay))
        .toList();
    upcoming.sort((a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime));
    return upcoming;
  }

  void _openJobDetails(ProviderScheduleJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderProjectDetailsScreen(
          projectId: job.id,
        ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {
          _jobs = _applySessionStatuses(_jobs);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. TOP CURVED TEAL HEADER
                  _buildHeader(),

                  // 2. SELECTED DATE CARD
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildSelectedDateCard(),
                    ),
                  ),

                  // Content Body: Loading, Error, or Main Schedule View
                  if (_isLoading)
                    _buildLoadingState()
                  else if (_errorMessage != null)
                    _buildErrorState()
                  else ...[
                    // 3. SCHEDULE FILTERS (Today, Week, Month)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildFilterTabs(),
                    ),
                    const SizedBox(height: 20),

                    // 4. DAILY SCHEDULE TIMELINE
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildScheduleTimelineSection(),
                    ),
                    const SizedBox(height: 24),

                    // 5. UPCOMING SECTION
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildUpcomingSection(),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // 6. FIXED PROVIDER BOTTOM NAVIGATION
          const ProviderBottomNavWidget(
            currentIndex: -1,
          ),
        ],
      ),
    );
  }

  // ── 1. HEADER ──
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 50,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0F766E), // Dark Teal
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Schedule',
            key: const Key('provider_schedule_title'),
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage your daily work schedule.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. SELECTED DATE CARD ──
  Widget _buildSelectedDateCard() {
    final dateFormatted = DateFormat('MMMM d, yyyy').format(_selectedDate);
    final isTodayDate = _isToday(_selectedDate);

    return Container(
      key: const Key('provider_schedule_selected_date_card'),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Date label & value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTodayDate ? 'TODAY' : 'SELECTED DATE',
                  key: const Key('provider_schedule_date_label'),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateFormatted,
                  key: const Key('provider_schedule_date_value'),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Calendar Trigger Button
          GestureDetector(
            key: const Key('provider_schedule_calendar_button'),
            onTap: _openFullCalendar,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFE6F7F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.calendar_month_outlined,
                color: Color(0xFF0F766E),
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. FILTER TABS (Today, Week, Month) ──
  Widget _buildFilterTabs() {
    return Container(
      key: const Key('provider_schedule_filter_bar'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _buildFilterPill('Today', key: const Key('provider_filter_today')),
          _buildFilterPill('Week', key: const Key('provider_filter_week')),
          _buildFilterPill('Month', key: const Key('provider_filter_month')),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String filterName, {required Key key}) {
    final isSelected = _selectedFilter == filterName;

    return Expanded(
      child: GestureDetector(
        key: key,
        onTap: () {
          setState(() {
            _selectedFilter = filterName;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              filterName,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? const Color(0xFF0F766E)
                    : const Color(0xFF64748B),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── 4. DAILY SCHEDULE TIMELINE ──
  Widget _buildScheduleTimelineSection() {
    final filteredJobs = _getFilteredJobs();

    if (filteredJobs.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: List.generate(filteredJobs.length, (index) {
        final job = filteredJobs[index];
        final isLast = index == filteredJobs.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time digits and AM/PM
              SizedBox(
                width: 60,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.timeDigits12h,
                      key: Key('provider_job_time_${job.id}'),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      job.timePeriod,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),

              // Dot & Vertical Line
              Column(
                children: [
                  const SizedBox(height: 5),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F766E),
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        color: const Color(0xFFE2E8F0),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),

              // Job Card
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildTimelineJobCard(job),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTimelineJobCard(ProviderScheduleJob job) {
    return InkWell(
      key: Key('provider_schedule_job_card_${job.id}'),
      onTap: () => _openJobDetails(job),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge & Right Arrow
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatusBadge(job.status),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF94A3B8),
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Job Title
            Text(
              job.title,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 2),

            // Client / Company Name
            Text(
              job.clientOrCompany,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),

            // Location & Avatar
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    job.location,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF64748B),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildProviderAvatar(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProviderAvatar() {
    return Container(
      width: 26,
      height: 26,
      decoration: const BoxDecoration(
        color: Color(0xFFF1F5F9),
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/icon/app_icon.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.person_rounded,
            color: Color(0xFF0F766E),
            size: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ProviderJobStatus status) {
    Color bg;
    Color fg;

    switch (status) {
      case ProviderJobStatus.confirmed:
        bg = const Color(0xFFE6F7ED);
        fg = const Color(0xFF16A34A);
        break;
      case ProviderJobStatus.inProgress:
        bg = const Color(0xFFE8F5F1);
        fg = const Color(0xFF0F766E);
        break;
      case ProviderJobStatus.pending:
        bg = const Color(0xFFEBF5FF);
        fg = const Color(0xFF2563EB);
        break;
      case ProviderJobStatus.cancelled:
        bg = const Color(0xFFFEE2E2);
        fg = const Color(0xFFDC2626);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.displayName,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // ── 5. UPCOMING SECTION ──
  Widget _buildUpcomingSection() {
    final upcomingJobs = _getUpcomingJobs();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upcoming',
          key: const Key('provider_schedule_upcoming_heading'),
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        if (upcomingJobs.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: Color(0xFF94A3B8), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No upcoming jobs scheduled after this date.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: upcomingJobs.map((job) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildUpcomingJobCard(job),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildUpcomingJobCard(ProviderScheduleJob job) {
    return InkWell(
      key: Key('provider_upcoming_job_${job.id}'),
      onTap: () => _openJobDetails(job),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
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
            // Date Badge (OCT / 25)
            Container(
              width: 50,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    job.monthShort,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  Text(
                    job.dayNumber,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Job Title, Time & Location
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${job.formattedTime12h} • ${job.location}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),

            // Chevron
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // ── EMPTY, LOADING & ERROR STATES ──
  Widget _buildEmptyState() {
    return Container(
      key: const Key('provider_schedule_empty_state'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.calendar_today_rounded,
              color: Color(0xFF0F766E),
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No Scheduled Jobs',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No jobs found for this period. Active client proposals and accepted requests will appear in your schedule.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF64748B),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Backend provider schedule API integration is pending.',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      key: Key('provider_schedule_loading'),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: CircularProgressIndicator(
          color: Color(0xFF0F766E),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      key: const Key('provider_schedule_error_state'),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFEE2E2)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFDC2626),
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            'Unable to Load Schedule',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _errorMessage ?? 'An error occurred while loading your schedule.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            key: const Key('provider_schedule_retry_button'),
            onPressed: () {
              setState(() {
                _isLoading = false;
                _errorMessage = null;
                _jobs = widget.initialJobs ??
                    ProviderScheduleJob.referenceSampleJobs(_selectedDate);
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Text(
              'Retry',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

