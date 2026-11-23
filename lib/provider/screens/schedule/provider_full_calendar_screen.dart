import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../models/provider_project_model.dart';
import '../projects/provider_project_details_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_schedule_job.dart';

/// Provider Full Calendar Screen matching the reference mockup.
/// Features a dark teal curved header, custom month calendar grid with job indicator dots,
/// interactive month and date switching, and date-synchronized Schedule Overview timeline.
class ProviderFullCalendarScreen extends StatefulWidget {
  final DateTime? initialDate;
  final List<ProviderScheduleJob>? jobs;

  const ProviderFullCalendarScreen({
    super.key,
    this.initialDate,
    this.jobs,
  });

  @override
  State<ProviderFullCalendarScreen> createState() =>
      _ProviderFullCalendarScreenState();
}

class _ProviderFullCalendarScreenState
    extends State<ProviderFullCalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;
  late List<ProviderScheduleJob> _jobs;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    // Normalize to date only
    _selectedDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);

    // If jobs are provided, use them; otherwise default to reference sample jobs for design verification
    _jobs = widget.jobs ?? ProviderScheduleJob.referenceSampleJobs(_selectedDate);
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
        1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
        1,
      );
    });
  }

  void _onDateSelected(DateTime date) {
    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day);
      if (date.month != _displayedMonth.month || date.year != _displayedMonth.year) {
        _displayedMonth = DateTime(date.year, date.month, 1);
      }
    });
  }

  bool _hasJobsOnDate(DateTime date) {
    return _jobs.any((j) =>
        j.scheduledDateTime.year == date.year &&
        j.scheduledDateTime.month == date.month &&
        j.scheduledDateTime.day == date.day);
  }

  List<ProviderScheduleJob> _jobsForSelectedDate() {
    final list = _jobs
        .where((j) =>
            j.scheduledDateTime.year == _selectedDate.year &&
            j.scheduledDateTime.month == _selectedDate.month &&
            j.scheduledDateTime.day == _selectedDate.day)
        .toList();
    list.sort((a, b) => a.scheduledDateTime.compareTo(b.scheduledDateTime));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final dayJobs = _jobsForSelectedDate();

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

                  // 2. CALENDAR CARD
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildCalendarCard(),
                    ),
                  ),

                  // 3. SCHEDULE OVERVIEW SECTION
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildOverviewHeader(),
                        const SizedBox(height: 16),
                        if (dayJobs.isEmpty)
                          _buildEmptyOverview()
                        else
                          _buildOverviewTimeline(dayJobs),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. FIXED PROVIDER BOTTOM NAVIGATION
          const ProviderBottomNavWidget(
            currentIndex: 2, // Schedule / Calendar tab active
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
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 48,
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
      child: Row(
        children: [
          // Circular Back Button
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              key: const Key('provider_calendar_back_button'),
              icon: const Icon(
                Icons.chevron_left_rounded,
                color: Colors.white,
                size: 24,
              ),
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(_selectedDate),
            ),
          ),
          Expanded(
            child: Center(
              child: Text(
                'Full Calendar',
                key: const Key('provider_calendar_title'),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 40), // Balance the back button
        ],
      ),
    );
  }

  // ── 2. CALENDAR CARD ──
  Widget _buildCalendarCard() {
    final monthYearStr = DateFormat('MMMM yyyy').format(_displayedMonth);

    return Container(
      key: const Key('provider_calendar_card'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Month header & controls row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                monthYearStr,
                key: const Key('provider_calendar_month_text'),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Row(
                children: [
                  _buildMonthNavButton(
                    key: const Key('provider_calendar_prev_month'),
                    icon: Icons.chevron_left_rounded,
                    onTap: _previousMonth,
                  ),
                  const SizedBox(width: 8),
                  _buildMonthNavButton(
                    key: const Key('provider_calendar_next_month'),
                    icon: Icons.chevron_right_rounded,
                    onTap: _nextMonth,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Weekday Labels Row (S, M, T, W, T, F, S)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const [
              _WeekdayLabel('S'),
              _WeekdayLabel('M'),
              _WeekdayLabel('T'),
              _WeekdayLabel('W'),
              _WeekdayLabel('T'),
              _WeekdayLabel('F'),
              _WeekdayLabel('S'),
            ],
          ),
          const SizedBox(height: 10),

          // Days Grid
          _buildMonthGrid(),
        ],
      ),
    );
  }

  Widget _buildMonthNavButton({
    required Key key,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: const Color(0xFF475569),
        ),
      ),
    );
  }

  Widget _buildMonthGrid() {
    final firstDayOfMonth = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;

    // Weekday in Dart: 1 = Mon, ..., 7 = Sun.
    // Sunday in our grid is index 0.
    final startOffset = firstDayOfMonth.weekday % 7;

    // Days from previous month to fill first row
    final prevMonthLastDay = DateTime(_displayedMonth.year, _displayedMonth.month, 0).day;

    final cells = <Widget>[];

    // Previous month trailing days
    for (int i = startOffset - 1; i >= 0; i--) {
      final dayNumber = prevMonthLastDay - i;
      final prevDate = DateTime(_displayedMonth.year, _displayedMonth.month - 1, dayNumber);
      cells.add(_buildDayCell(prevDate, isCurrentMonth: false));
    }

    // Current month days
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_displayedMonth.year, _displayedMonth.month, day);
      cells.add(_buildDayCell(date, isCurrentMonth: true));
    }

    // Next month leading days to complete full weeks
    final totalCells = cells.length;
    final remaining = (totalCells % 7 == 0) ? 0 : 7 - (totalCells % 7);
    for (int day = 1; day <= remaining; day++) {
      final nextDate = DateTime(_displayedMonth.year, _displayedMonth.month + 1, day);
      cells.add(_buildDayCell(nextDate, isCurrentMonth: false));
    }

    // Split into rows of 7
    final rows = <Widget>[];
    for (int i = 0; i < cells.length; i += 7) {
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: cells.sublist(i, i + 7),
          ),
        ),
      );
    }

    return Column(children: rows);
  }

  Widget _buildDayCell(DateTime date, {required bool isCurrentMonth}) {
    final isSelected = date.year == _selectedDate.year &&
        date.month == _selectedDate.month &&
        date.day == _selectedDate.day;

    final hasJobs = _hasJobsOnDate(date);

    Color textColor;
    if (isSelected) {
      textColor = Colors.white;
    } else if (isCurrentMonth) {
      textColor = const Color(0xFF0F172A);
    } else {
      textColor = const Color(0xFFCBD5E1); // Muted grey for out-of-month days
    }

    return GestureDetector(
      key: Key('provider_calendar_day_${date.year}_${date.month}_${date.day}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => _onDateSelected(date),
      child: SizedBox(
        width: 38,
        height: 44,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF0F766E) : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${date.day}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            // Indicator dot
            if (hasJobs && !isSelected)
              Container(
                key: Key('provider_calendar_dot_${date.year}_${date.month}_${date.day}'),
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Color(0xFF0F766E),
                  shape: BoxShape.circle,
                ),
              )
            else if (hasJobs && isSelected)
              Container(
                key: Key('provider_calendar_dot_${date.year}_${date.month}_${date.day}'),
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              )
            else
              const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  // ── 3. SCHEDULE OVERVIEW ──
  Widget _buildOverviewHeader() {
    final formatted = DateFormat('MMM d, yyyy').format(_selectedDate);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Schedule Overview',
          key: const Key('provider_calendar_overview_heading'),
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        Text(
          formatted,
          key: const Key('provider_calendar_overview_date'),
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF64748B),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyOverview() {
    return Container(
      key: const Key('provider_calendar_empty_overview'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.event_available_rounded,
              color: Color(0xFF0F766E),
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No jobs scheduled for this date',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your schedule is clear. You can take on new client service requests.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTimeline(List<ProviderScheduleJob> jobs) {
    return Column(
      children: List.generate(jobs.length, (index) {
        final job = jobs[index];
        final isLast = index == jobs.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Time & Timeline Dot
              SizedBox(
                width: 65,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.timeDigits12h,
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

              // Dot & Line
              Column(
                children: [
                  const SizedBox(height: 4),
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
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _buildJobCard(job),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildJobCard(ProviderScheduleJob job) {
    return InkWell(
      key: Key('provider_calendar_job_${job.id}'),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProviderProjectDetailsScreen(
              projectId: job.id,
            ),
          ),
        ).then((_) {
          if (mounted) {
            setState(() {
              _jobs = _jobs.map((j) {
                final status = ProviderProjectRepository.getProjectStatus(j.id);
                if (status == ProviderProjectStatus.inProgress) {
                  return j.copyWith(status: ProviderJobStatus.inProgress);
                }
                return j;
              }).toList();
            });
          }
        });
      },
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
            // Status row + chevron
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

            // Client / Company
            Text(
              job.clientOrCompany,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 10),

            // Location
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
              ],
            ),
          ],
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
}

class _WeekdayLabel extends StatelessWidget {
  final String label;
  const _WeekdayLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}

