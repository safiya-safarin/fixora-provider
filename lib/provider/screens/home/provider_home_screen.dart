import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../earnings/provider_earnings_screen.dart';
import '../notifications/provider_notifications_screen.dart';
import '../../services/provider_notification_demo_data.dart';
import '../profile/provider_profile_screen.dart';
import '../../models/provider_verification_draft.dart';
import '../../utils/provider_verification_progress_calculator.dart';
import '../profile/document_verification/provider_contractor_declaration_screen.dart';
import '../profile/document_verification/provider_verification_review_screen.dart';
import '../../models/provider_project_model.dart';
import '../projects/provider_project_details_screen.dart';
import '../projects/provider_projects_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../rfqs/provider_rfqs_screen.dart';
import '../../repositories/provider_rfq_repository.dart';
import '../schedule/provider_schedule_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';

class ProviderHomeScreen extends StatefulWidget {
  final IProviderRfqRepository? rfqRepository;
  final IProviderProjectRepository? projectRepository;

  const ProviderHomeScreen({
    super.key,
    this.rfqRepository,
    this.projectRepository,
  });

  @override
  State<ProviderHomeScreen> createState() => _ProviderHomeScreenState();
}

class _ProviderHomeScreenState extends State<ProviderHomeScreen> {
  String _companyName = 'Facility Services';
  String _location = 'London, UK';
  int _completionPercentage = 0;

  // Real metric counts (default 0 as per screenshot / backend pending status)
  int _activeProjectsCount = 0;
  int _pendingQuotesCount = 0;

  @override
  void initState() {
    super.initState();
    _loadProviderProfile();
  }

  @override
  void didUpdateWidget(covariant ProviderHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadProviderProfile();
  }

  Future<void> _loadProviderProfile() async {
    try {
      final name = await SharedPreferencesHelper.getUserName();
      final userInfoRaw = await SharedPreferencesHelper.getUserInfo();
      bool isBackendVerified = false;

      final draftMap =
          await SharedPreferencesHelper.getProviderVerificationDraft();
      final effectiveDraft =
          await ProviderVerificationProgressCalculator.loadEffectiveDraft();

      final report = ProviderVerificationProgressCalculator.calculateReport(
        effectiveDraft,
        isBackendVerified: isBackendVerified,
      );

      int effectivePercent = report.percentage;
      String? loadedCity;
      int? loadedActiveProjects;
      int? loadedPendingQuotes;

      if (userInfoRaw != null && userInfoRaw.isNotEmpty) {
        try {
          final data = jsonDecode(userInfoRaw);
          if (data is Map<String, dynamic>) {
            final city = data['city'] ?? data['location'] ?? data['address'];
            if (city is String && city.trim().isNotEmpty) {
              loadedCity = city.trim();
            }
            if (data['isVerified'] == true) {
              isBackendVerified = true;
            }
            if (data['activeProjects'] is int) {
              loadedActiveProjects = data['activeProjects'] as int;
            }
            if (data['pendingQuotes'] is int) {
              loadedPendingQuotes = data['pendingQuotes'] as int;
            }
            if ((draftMap == null ||
                    draftMap.isEmpty ||
                    ProviderVerificationProgressCalculator.isDraftEmpty(
                        effectiveDraft)) &&
                data['completionPercentage'] is int) {
              effectivePercent = data['completionPercentage'] as int;
            }
          }
        } catch (_) {}
      }

      if (mounted) {
        setState(() {
          if (name != null && name.trim().isNotEmpty) {
            _companyName = name.trim();
          }
          if (loadedCity != null) {
            _location = loadedCity;
          }
          if (loadedActiveProjects != null) {
            _activeProjectsCount = loadedActiveProjects;
          }
          if (loadedPendingQuotes != null) {
            _pendingQuotesCount = loadedPendingQuotes;
          }
          _completionPercentage = effectivePercent;
        });
      }

      // Query project and RFQ summary counts to update metric cards if not explicitly loaded from userInfo
      try {
        final repo = widget.projectRepository ?? ProviderProjectRepository();
        final counts = await repo.getProjectSummaryCounts();
        if (mounted &&
            loadedActiveProjects == null &&
            counts.containsKey('inProgress') &&
            (counts['total'] ?? 0) > 0) {
          setState(() {
            _activeProjectsCount = counts['inProgress'] ?? _activeProjectsCount;
          });
        }
      } catch (_) {}

      try {
        final rfqRepo = widget.rfqRepository ?? ProviderRfqRepository();
        final rfqs = await rfqRepo.getProviderRfqs(tab: 'new');
        if (mounted && loadedPendingQuotes == null && rfqs.isNotEmpty) {
          setState(() {
            _pendingQuotesCount = rfqs.length;
          });
        }
      } catch (_) {}
    } catch (_) {}
  }

  Future<void> _navigateToVerificationWorkflow() async {
    final draft =
        await ProviderVerificationProgressCalculator.loadEffectiveDraft();

    if (draft.applicationSubmissionStatus == 'Submitted' ||
        draft.applicationSubmissionStatus == 'Under Review') {
      if (!mounted) return;
      _showSubmissionStatusDialog(draft);
      return;
    }

    final targetScreen =
        ProviderVerificationProgressCalculator.getResumeScreen(draft);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => targetScreen),
    );
    await _loadProviderProfile();
  }

  void _showSubmissionStatusDialog(ProviderVerificationDraft draft) {
    final status = draft.applicationSubmissionStatus.isNotEmpty
        ? draft.applicationSubmissionStatus
        : 'Under Review';
    final refId = draft.applicationReferenceId.isNotEmpty
        ? draft.applicationReferenceId
        : 'FX-VER-${DateTime.now().year}-001';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F4F1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.assignment_turned_in_rounded,
                      color: Color(0xFF0F766E),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Application $status',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Reference: $refId',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Your onboarding documents and contractor declaration have been saved and submitted for compliance review. You can review your submitted application or view your signed declaration below.',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFF475569),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('provider_btn_view_review'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF0F766E)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProviderVerificationReviewScreen(initialDraft: draft),
                          ),
                        ).then((_) => _loadProviderProfile());
                      },
                      child: Text(
                        'Review Summary',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F766E),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      key: const Key('provider_btn_view_declaration'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F766E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProviderContractorDeclarationScreen(initialDraft: draft),
                          ),
                        ).then((_) => _loadProviderProfile());
                      },
                      child: Text(
                        'View Declaration',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Curved Green Header & Welcome Card
            _buildHeaderWithWelcomeCard(),

            // Job Performance Section
            _buildJobPerformanceSection(),

            // Quick Actions Section
            _buildQuickActionsSection(),

            // Upcoming Jobs Section
            _buildUpcomingJobsSection(),
          ],
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 0,
      ),
    );
  }

  // ── HEADER WITH WELCOME CARD ──
  Widget _buildHeaderWithWelcomeCard() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F766E), // Deep emerald/teal matching UI reference
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20,
        right: 20,
        bottom: 24,
      ),
      child: Column(
        children: [
          // Top Bar: Avatar, Company Name, Active Indicator, Notification Icon
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Company Avatar
              GestureDetector(
                key: const Key('provider_header_avatar_button'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProviderProfileScreen(),
                    ),
                  );
                },
                child: _buildCompanyAvatar(size: 46),
              ),
              const SizedBox(width: 12),

              // Company Name & Location
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _companyName,
                            key: const Key('provider_header_company_name'),
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Active status green dot
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 13,
                          color: Colors.white70,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _location,
                          key: const Key('provider_header_location'),
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Notification Icon Button
              GestureDetector(
                key: const Key('provider_header_notification_button'),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ProviderNotificationsScreen(),
                    ),
                  );
                  if (mounted) setState(() {});
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF1E293B),
                        size: 22,
                      ),
                      if (ProviderNotificationDemoData.isDemoEnabled
                          ? ProviderNotificationDemoData.getUnreadCount() > 0
                          : true)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            key: const Key('provider_header_unread_indicator'),
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Welcome to Fixora / Profile Completion Card
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              key: const Key('provider_welcome_card'),
              onTap: _navigateToVerificationWorkflow,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Worker / Company Avatar Graphic
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDE8D7), // Peach/tan background
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.person_rounded,
                          color: Color(0xFFD97706),
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Welcome message & Supporting text
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome to Fixora',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Complete your company verification to unlock premium jobs.',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF64748B),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Circular Progress Indicator Ring (Percentage)
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: _completionPercentage / 100.0,
                      ),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        final displayPercent = (value * 100).round();
                        return SizedBox(
                          width: 48,
                          height: 48,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: value,
                                strokeWidth: 3.5,
                                backgroundColor: const Color(0xFFE2E8F0),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF0F766E),
                                ),
                              ),
                              Text(
                                '$displayPercent%',
                                key: const Key('provider_profile_completion_text'),
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── JOB PERFORMANCE SECTION ──
  Widget _buildJobPerformanceSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 24, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'JOB PERFORMANCE',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Active Projects Card
              Expanded(
                child: _buildMetricCard(
                  key: const Key('provider_active_projects_card'),
                  iconBgColor: const Color(0xFFE6F7F5),
                  iconColor: const Color(0xFF0F766E),
                  icon: Icons.business_center_rounded,
                  title: 'Active Projects',
                  count: '$_activeProjectsCount',
                  statusColor: const Color(0xFF0F766E),
                  statusText: 'In Progress',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProviderProjectsScreen(
                          initialTab: ProviderProjectTab.active,
                          repository: widget.projectRepository,
                        ),
                      ),
                    ).then((_) => _loadProviderProfile());
                  },
                ),
              ),
              const SizedBox(width: 14),

              // Pending Quotes Card
              Expanded(
                child: _buildMetricCard(
                  key: const Key('provider_pending_quotes_card'),
                  iconBgColor: const Color(0xFFFEF7E6),
                  iconColor: const Color(0xFFF59E0B),
                  icon: Icons.description_rounded,
                  title: 'Pending Quotes',
                  count: '$_pendingQuotesCount',
                  statusColor: const Color(0xFFF59E0B),
                  statusText: 'Action Needed',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProviderRfqsScreen(
                          initialTab: 1,
                          repository: widget.rfqRepository,
                        ),
                      ),
                    ).then((_) => _loadProviderProfile());
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required Key key,
    required Color iconBgColor,
    required Color iconColor,
    required IconData icon,
    required String title,
    required String count,
    required Color statusColor,
    required String statusText,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.03),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              count,
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  statusText,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── QUICK ACTIONS SECTION ──
  Widget _buildQuickActionsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 24, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Actions',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildQuickActionButton(
                key: const Key('provider_action_schedule'),
                icon: Icons.calendar_month_rounded,
                label: 'Schedule',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ProviderScheduleScreen(),
                    ),
                  );
                },
              ),
              _buildQuickActionButton(
                key: const Key('provider_action_rfq_inbox'),
                icon: Icons.inbox_rounded,
                label: 'RFQ Inbox',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProviderRfqsScreen(
                        repository: widget.rfqRepository,
                      ),
                    ),
                  ).then((_) => _loadProviderProfile());
                },
              ),
              _buildQuickActionButton(
                key: const Key('provider_action_earnings'),
                icon: Icons.account_balance_wallet_outlined,
                label: 'Earnings',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ProviderEarningsScreen(),
                    ),
                  ).then((_) => _loadProviderProfile());
                },
              ),
              _buildQuickActionButton(
                key: const Key('provider_action_projects'),
                icon: Icons.work_outline_rounded,
                label: 'Projects',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProviderProjectsScreen(
                        initialTab: ProviderProjectTab.all,
                        repository: widget.projectRepository,
                      ),
                    ),
                  ).then((_) => _loadProviderProfile());
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: const Color(0xFF0F766E),
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  // ── UPCOMING JOBS SECTION ──
  Widget _buildUpcomingJobsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 24, left: 20, right: 20),
      child: Column(
        key: const Key('provider_upcoming_jobs_section'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Upcoming Jobs',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProviderProjectsScreen(
                        initialTab: ProviderProjectTab.upcoming,
                        repository: widget.projectRepository,
                      ),
                    ),
                  ).then((_) => _loadProviderProfile());
                },
                child: Text(
                  'View All',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F766E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Job Card 1: Office Cleaning
          () {
            final p1Status = ProviderProjectRepository.getProjectStatus('PROP-JOB-001');
            final p1StatusText = p1Status == ProviderProjectStatus.inProgress
                ? 'In Progress'
                : 'Confirmed';

            return _buildJobCard(
              key: const Key('provider_job_card_office_cleaning'),
              time: '09:00',
              period: 'AM',
              title: 'Office Cleaning',
              subtitle: 'ABC Hotel Group • London',
              scheduleText: p1Status == ProviderProjectStatus.inProgress
                  ? 'Started • Active Work'
                  : 'Tomorrow at 9:00 AM',
              statusText: p1StatusText,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProviderProjectDetailsScreen(
                      projectId: 'PROP-JOB-001',
                      repository: widget.projectRepository,
                    ),
                  ),
                ).then((_) => _loadProviderProfile());
              },
            );
          }(),
          const SizedBox(height: 12),

          // Job Card 2: HVAC Maintenance
          () {
            final p2Status = ProviderProjectRepository.getProjectStatus('PROP-JOB-002');
            final p2StatusText = p2Status == ProviderProjectStatus.inProgress
                ? 'In Progress'
                : 'Confirmed';

            return _buildJobCard(
              key: const Key('provider_job_card_hvac_maintenance'),
              time: '11:30',
              period: 'AM',
              title: 'HVAC Maintenance',
              subtitle: 'Global Prop • Manchester',
              scheduleText: p2Status == ProviderProjectStatus.inProgress
                  ? 'Started • Active Work'
                  : 'In 2 hours',
              statusText: p2StatusText,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProviderProjectDetailsScreen(
                      projectId: 'PROP-JOB-002',
                      repository: widget.projectRepository,
                    ),
                  ),
                ).then((_) => _loadProviderProfile());
              },
            );
          }(),
        ],
      ),
    );
  }

  Widget _buildJobCard({
    Key? key,
    required String time,
    required String period,
    required String title,
    required String subtitle,
    required String scheduleText,
    required String statusText,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Time Column
          SizedBox(
            width: 48,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  time,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                Text(
                  period,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Job Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  scheduleText,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F766E),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          // Status Badge Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  }

  // ── COMPANY AVATAR ──
  Widget _buildCompanyAvatar({required double size}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/icon/app_icon.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFF0F766E),
            child: const Icon(
              Icons.business_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
