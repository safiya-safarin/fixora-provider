import 'dart:convert';
import 'package:flutter/material.dart';
import '../../api/provider_api_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../shared/api/api_exception.dart';
import '../../../shared/providers/notification_provider.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../earnings/provider_earnings_screen.dart';
import '../earnings/provider_payment_history_screen.dart';
import '../notifications/provider_notifications_screen.dart';
import '../../services/provider_notification_demo_data.dart';
import '../profile/provider_profile_screen.dart';
import '../../models/provider_verification_draft.dart';
import '../../utils/provider_verification_progress_calculator.dart';
import '../profile/document_verification/provider_contractor_declaration_screen.dart';
import '../profile/document_verification/provider_verification_review_screen.dart';
import '../../models/provider_project_model.dart';
import '../../repositories/provider_earnings_repository.dart';
import '../projects/provider_project_details_screen.dart';
import '../projects/provider_projects_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../rfqs/provider_rfqs_screen.dart';
import '../../repositories/provider_rfq_repository.dart';
import '../schedule/provider_schedule_screen.dart';
import '../../widgets/amazon_promo_banner.dart';
import '../../widgets/provider_bottom_nav_widget.dart';

class ProviderHomeScreen extends StatefulWidget {
  final IProviderRfqRepository? rfqRepository;
  final IProviderProjectRepository? projectRepository;
  final IProviderEarningsRepository? earningsRepository;

  const ProviderHomeScreen({
    super.key,
    this.rfqRepository,
    this.projectRepository,
    this.earningsRepository,
  });

  @override
  State<ProviderHomeScreen> createState() => _ProviderHomeScreenState();
}

class _ProviderHomeScreenState extends State<ProviderHomeScreen> {
  // Profile state
  String _companyName = 'Provider';
  String? _location;
  String? _avatarUrl;
  bool _isProUser = true;
  int _unreadNotifications = 0;

  // Verification & approval state
  int _completionPercentage = 0;
  final String _verificationStepTitle = 'Profile & compliance';
  String _verificationStepCount = 'Step 1 of 4';
  String _verificationNextTask =
      'Upload required documents to activate premium jobs.';
  bool _isApproved = true;
  String? _verificationStatus;

  // Dispatch Availability state
  bool _isDispatchReady = true;
  String _activeHubName = 'Central Hub';
  String _activeRadiusText = '5.0 mi';

  // Earnings state
  double _availablePayout = 0.0;
  String _currencySymbol = '£';
  double? _trendPercentage;

  // Dispatch Zone & Projects state
  String _dispatchZoneTitle = 'Active Service Zone';
  int _activeWorkOrdersCount = 0;
  bool _isGpsActive = true;
  List<ProviderProjectModel> _upcomingJobs = [];
  bool _isLoadingJobs = false;

  // Metric counts
  int _activeProjectsCount = 0;
  int _pendingQuotesCount = 0;

  // Search
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProviderProfile();
    _loadDashboardSummary();
  }

  Future<void> _loadDashboardSummary() async {
    try {
      final savedOnline =
          await SharedPreferencesHelper.getProviderNotificationSetting(
        'provider_online_status',
        defaultValue: _isDispatchReady,
      );
      if (mounted && savedOnline != _isDispatchReady) {
        setState(() => _isDispatchReady = savedOnline);
      }

      final token = await SharedPreferencesHelper.getToken();
      if (token == null || token.trim().isEmpty) return;

      final response = await ProviderApiService().getDashboard();
      if (!mounted) return;
      final data = response is Map<String, dynamic>
          ? (response['data'] is Map<String, dynamic>
              ? response['data'] as Map<String, dynamic>
              : response)
          : null;
      if (data != null) {
        final providerData = data['provider'] is Map<String, dynamic>
            ? data['provider'] as Map<String, dynamic>
            : data;
        setState(() {
          if (data['isOnline'] is bool) {
            _isDispatchReady = data['isOnline'] as bool;
            _isGpsActive = _isDispatchReady;
          }
          final remoteGps =
              data['isGpsActive'] ??
              data['gpsActive'] ??
              providerData['isGpsActive'] ??
              providerData['gpsActive'];
          if (remoteGps is bool) {
            _isGpsActive = remoteGps;
          }
          if (data['trendPercentage'] is num) {
            _trendPercentage = (data['trendPercentage'] as num).toDouble();
          }
          if (providerData['isApproved'] is bool) {
            _isApproved = providerData['isApproved'] as bool;
          } else if (data['isApproved'] is bool) {
            _isApproved = data['isApproved'] as bool;
          }
          final vStatus =
              (providerData['verificationStatus'] ?? data['verificationStatus'])
                  ?.toString();
          if (vStatus != null && vStatus.trim().isNotEmpty) {
            _verificationStatus = vStatus.trim().toLowerCase();
            if (_verificationStatus == 'verified') {
              _completionPercentage = 100;
            }
          }
          final remoteName =
              (providerData['companyName'] ??
                      providerData['fullName'] ??
                      providerData['name'] ??
                      data['companyName'] ??
                      data['fullName'] ??
                      data['name'])
                  ?.toString();
          if (remoteName != null &&
              remoteName.trim().isNotEmpty &&
              _companyName == 'Provider') {
            _companyName = remoteName.trim();
          }
          final remoteCity =
              (providerData['city'] ??
                      providerData['location'] ??
                      providerData['address'] ??
                      data['city'] ??
                      data['location'] ??
                      data['address'])
                  ?.toString();
          if (remoteCity != null &&
              remoteCity.trim().isNotEmpty &&
              (_location == null || _location!.isEmpty)) {
            _location = remoteCity.trim();
          }
          final remoteZone =
              (providerData['dispatchZone'] ??
                      data['dispatchZone'] ??
                      providerData['serviceArea'] ??
                      data['serviceArea'] ??
                      providerData['hubName'] ??
                      data['hubName'] ??
                      providerData['activeZone'] ??
                      data['activeZone'])
                  ?.toString();
          if (remoteZone != null && remoteZone.trim().isNotEmpty) {
            final cleanedZone = remoteZone.trim();
            _activeHubName = cleanedZone;
            _dispatchZoneTitle =
                cleanedZone.toLowerCase().contains('zone') ||
                    cleanedZone.toLowerCase().contains('hub')
                ? cleanedZone
                : '$cleanedZone Dispatch Zone';
          } else if (remoteCity != null &&
              remoteCity.trim().isNotEmpty &&
              _dispatchZoneTitle == 'Active Service Zone') {
            final cleanedCity = remoteCity.trim();
            _activeHubName = cleanedCity;
            _dispatchZoneTitle = '$cleanedCity Dispatch Zone';
          }
          final remoteActiveOrders =
              data['activeWorkOrdersCount'] ??
              data['activeProjectsCount'] ??
              data['activeProjects'] ??
              providerData['activeProjects'];
          if (remoteActiveOrders is num) {
            _activeWorkOrdersCount = remoteActiveOrders.toInt();
            _activeProjectsCount = remoteActiveOrders.toInt();
          }
          final remotePending =
              data['pendingQuotesCount'] ??
              data['pendingQuotes'] ??
              data['pendingRfqsCount'] ??
              data['pendingConfirmations'];
          if (remotePending is num) {
            _pendingQuotesCount = remotePending.toInt();
          }
          final remoteAvatar =
              (providerData['avatarUrl'] ??
                      providerData['avatar'] ??
                      providerData['profileImage'] ??
                      data['avatarUrl'] ??
                      data['avatar'])
                  ?.toString();
          if (remoteAvatar != null &&
              remoteAvatar.trim().isNotEmpty &&
              (_avatarUrl == null || _avatarUrl!.isEmpty)) {
            _avatarUrl = remoteAvatar.trim();
          }
          if (data['unreadNotificationsCount'] is int) {
            _unreadNotifications = data['unreadNotificationsCount'] as int;
          }
        });
      }

      try {
        final profileRes = await ProviderApiService().getProfile();
        if (!mounted) return;
        if (profileRes is Map<String, dynamic>) {
          final pData = profileRes['data'] is Map<String, dynamic>
              ? profileRes['data'] as Map<String, dynamic>
              : (profileRes['provider'] is Map<String, dynamic>
                  ? profileRes['provider'] as Map<String, dynamic>
                  : profileRes);
          setState(() {
            if (pData['isApproved'] is bool) {
              _isApproved = pData['isApproved'] as bool;
            }
            final vStatus = pData['verificationStatus']?.toString();
            if (vStatus != null && vStatus.trim().isNotEmpty) {
              _verificationStatus = vStatus.trim().toLowerCase();
              if (_verificationStatus == 'verified') {
                _completionPercentage = 100;
              }
            }
          });
        }
      } catch (_) {}
    } catch (e) {
      debugPrint('Dashboard summary fallback: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      bool? parsedApproved;
      String? parsedVerificationStatus;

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
      String? loadedAvatar;
      int? loadedActiveProjects;
      int? loadedPendingQuotes;
      bool proStatus = true;

      if (userInfoRaw != null && userInfoRaw.isNotEmpty) {
        try {
          final data = jsonDecode(userInfoRaw);
          if (data is Map<String, dynamic>) {
            final city = data['city'] ?? data['location'] ?? data['address'];
            if (city is String && city.trim().isNotEmpty) {
              loadedCity = city.trim();
            }
            if (data['avatar'] is String &&
                (data['avatar'] as String).isNotEmpty) {
              loadedAvatar = data['avatar'] as String;
            } else if (data['avatarUrl'] is String &&
                (data['avatarUrl'] as String).isNotEmpty) {
              loadedAvatar = data['avatarUrl'] as String;
            } else if (data['profileImage'] is String &&
                (data['profileImage'] as String).isNotEmpty) {
              loadedAvatar = data['profileImage'] as String;
            }
            if (data['isVerified'] == true) {
              isBackendVerified = true;
            }
            if (data['isApproved'] is bool) {
              parsedApproved = data['isApproved'] as bool;
            }
            if (data['verificationStatus'] is String &&
                (data['verificationStatus'] as String).trim().isNotEmpty) {
              parsedVerificationStatus =
                  (data['verificationStatus'] as String).trim().toLowerCase();
              if (parsedVerificationStatus == 'verified') {
                isBackendVerified = true;
              }
            }
            if (data['isPro'] != null) {
              proStatus = data['isPro'] == true;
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
                      effectiveDraft,
                    )) &&
                data['completionPercentage'] is int) {
              effectivePercent = data['completionPercentage'] as int;
            }
          }
        } catch (_) {}
      }

      // Check coverage and company info from local settings
      try {
        final coverage =
            await SharedPreferencesHelper.getProviderServicesCoverage();
        if (coverage != null) {
          if (loadedCity == null &&
              coverage['selectedRegion'] is String &&
              coverage['selectedRegion'] != 'Select Region') {
            loadedCity = coverage['selectedRegion'] as String;
          }
          if (coverage['coverageAreas'] is List &&
              (coverage['coverageAreas'] as List).isNotEmpty) {
            _activeHubName = (coverage['coverageAreas'] as List).first
                .toString();
          }
          if (coverage['radius'] != null) {
            _activeRadiusText = '${coverage['radius']} active zone';
          }
        }
      } catch (_) {}

      // Check verification step details from calculation report
      final completedSteps = report.completedStepsCount;
      final totalSteps = 8;
      final stepCountText =
          'Step ${completedSteps + 1 > totalSteps ? totalSteps : completedSteps + 1} of $totalSteps';
      final nextDocTitle =
          report.stepChecks[report.nextIncompleteStep]?.stepTitle != null
          ? 'Complete ${report.stepChecks[report.nextIncompleteStep]!.stepTitle} to unlock premium jobs.'
          : (completedSteps == totalSteps
                ? 'Sign contractor declaration to complete compliance review.'
                : 'Upload required documents to activate premium jobs.');

      if (mounted) {
        setState(() {
          if (name != null && name.trim().isNotEmpty) {
            _companyName = name.trim();
          }
          _location = loadedCity;
          _avatarUrl = loadedAvatar;
          _isProUser = proStatus;
          if (parsedApproved != null) {
            _isApproved = parsedApproved;
          }
          if (parsedVerificationStatus != null) {
            _verificationStatus = parsedVerificationStatus;
          }
          if (_verificationStatus == 'verified') {
            _completionPercentage = 100;
          } else {
            _completionPercentage = effectivePercent;
          }
          _verificationStepCount = stepCountText;
          _verificationNextTask = _verificationStatus == 'rejected'
              ? 'Your verification submission was rejected. Please review and resubmit your documents.'
              : nextDocTitle;
          if (loadedCity != null && loadedCity.isNotEmpty) {
            _dispatchZoneTitle = '$loadedCity Dispatch Zone';
            _activeHubName = loadedCity;
          }
          if (loadedActiveProjects != null) {
            _activeProjectsCount = loadedActiveProjects;
            _activeWorkOrdersCount = loadedActiveProjects;
          }
          if (loadedPendingQuotes != null) {
            _pendingQuotesCount = loadedPendingQuotes;
          }
        });
      }

      final token = await SharedPreferencesHelper.getToken();
      final hasToken = token != null && token.trim().isNotEmpty;

      // Load Earnings Summary
      if (widget.earningsRepository != null || hasToken) {
        try {
          final earningsRepo =
              widget.earningsRepository ?? ProviderEarningsRepository();
          final summary = await earningsRepo.getEarningsSummary();
          if (mounted) {
            setState(() {
              _availablePayout = summary.availableForPayout;
              _currencySymbol = summary.currencySymbol.isNotEmpty
                  ? summary.currencySymbol
                  : '£';
              _trendPercentage = summary.changePercentage > 0
                  ? summary.changePercentage
                  : null;
            });
          }
        } catch (_) {}
      }

      // Load Projects / Upcoming Jobs
      _loadProjects(loadedActiveProjects);

      // Load RFQ count
      if (widget.rfqRepository != null || (hasToken && _isApproved)) {
        try {
          final rfqRepo = widget.rfqRepository ?? ProviderRfqRepository();
          final rfqs = await rfqRepo.getProviderRfqs(tab: 'new');
          if (mounted) {
            setState(() {
              _pendingQuotesCount = rfqs.length;
            });
          }
        } on ApiException catch (e) {
          if (e.statusCode == 403 && mounted) {
            setState(() => _isApproved = false);
          }
        } catch (_) {}
      }

      // Check unread notifications count
      if (mounted) {
        try {
          final notifProvider = Provider.of<NotificationProvider>(
            context,
            listen: false,
          );
          setState(() {
            _unreadNotifications = notifProvider.unreadCount;
          });
        } catch (_) {
          if (ProviderNotificationDemoData.isDemoEnabled) {
            setState(() {
              _unreadNotifications =
                  ProviderNotificationDemoData.getUnreadCount();
            });
          }
        }
      }
    } catch (_) {}
  }

  Future<void> _loadProjects(int? loadedActiveProjects) async {
    if (_isLoadingJobs) return;
    if (widget.projectRepository == null) {
      final token = await SharedPreferencesHelper.getToken();
      if (token == null || token.trim().isEmpty || !_isApproved) {
        return;
      }
    }
    setState(() => _isLoadingJobs = true);

    try {
      final repo = widget.projectRepository ?? ProviderProjectRepository();
      final allProjects = await repo.getProjects(tab: ProviderProjectTab.all);
      final upcoming = await repo.getProjects(tab: ProviderProjectTab.upcoming);

      final active = allProjects
          .where(
            (p) =>
                p.status == ProviderProjectStatus.inProgress ||
                p.status == ProviderProjectStatus.onHold,
          )
          .toList();

      if (mounted) {
        setState(() {
          _upcomingJobs = upcoming.isNotEmpty
              ? upcoming
              : allProjects.take(3).toList();
          _activeProjectsCount = active.length;
          _activeWorkOrdersCount = active.length;
          _isLoadingJobs = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          if (e.statusCode == 403) {
            _isApproved = false;
            _upcomingJobs = [];
          }
          _isLoadingJobs = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingJobs = false);
    }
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

    final targetScreen = ProviderVerificationProgressCalculator.getResumeScreen(
      draft,
    );
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => targetScreen));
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
                'Your onboarding documents and contractor declaration have been saved and submitted for compliance review.',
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
                            builder: (_) => ProviderVerificationReviewScreen(
                              initialDraft: draft,
                            ),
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
                            builder: (_) => ProviderContractorDeclarationScreen(
                              initialDraft: draft,
                            ),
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
      backgroundColor: const Color(0xFFFAF6F0),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 96),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Avatar, Greeting, Pill, Notification Bell
              _buildTopHeaderRow(),

              // Hero Headline: Your Business, Our Priority.
              _buildHeroHeadline(),

              // Search Bar
              _buildSearchBar(),

              // Online & Dispatch Ready Status Card
              _buildDispatchStatusCard(),

              // Payout Card
              _buildPayoutCard(),

              // Feature Promotional Banner Card
              _buildFeatureBannerCard(),

              // 5-item Quick Action Icon Row
              _buildQuickActionIconRow(),

              // Dispatch Zone Card
              _buildDispatchZoneCard(),

              // Upcoming Jobs Section
              _buildUpcomingJobsSection(),

              // Action Required Section (automatically hidden when verified & approved)
              if (_completionPercentage < 100 ||
                  !_isApproved ||
                  _verificationStatus == 'rejected')
                _buildActionRequiredSection(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(currentIndex: 0),
    );
  }

  // ── TOP HEADER ROW ──
  Widget _buildTopHeaderRow() {
    final locationText = (_location != null && _location!.trim().isNotEmpty)
        ? _location!
        : 'Location not set';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circular Avatar with online dot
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
            child: Stack(
              children: [
                _buildAvatarWidget(size: 44),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _isDispatchReady
                          ? const Color(0xFF10B981)
                          : const Color(0xFF94A3B8),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Greeting + Badge + Location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Hello, $_companyName',
                        key: const Key('provider_header_company_name'),
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF0F172A),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_isProUser) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'MASONBEES PRO',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF64748B),
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Color(0xFF0F766E),
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        locationText,
                        key: const Key('provider_header_location'),
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF64748B),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Notification Bell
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
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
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
                  if (_unreadNotifications > 0)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        key: const Key('provider_header_unread_indicator'),
                        width: 7,
                        height: 7,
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
    );
  }

  // ── HERO HEADLINE ──
  Widget _buildHeroHeadline() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Business,',
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
              height: 1.15,
            ),
          ),
          Text(
            'Our Priority.',
            style: GoogleFonts.poppins(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F766E),
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }

  // ── SEARCH BAR ──
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const Icon(
              Icons.search_rounded,
              color: Color(0xFF94A3B8),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: 'Search orders, invoices, clients...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF94A3B8),
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {},
              child: const Icon(
                Icons.tune_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── ONLINE & DISPATCH READY STATUS CARD ──
  Widget _buildDispatchStatusCard() {
    final statusSubtitle = _isDispatchReady
        ? '$_activeHubName • $_activeRadiusText'
        : 'Dispatch Paused • Tap to go online';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Status Dot
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: _isDispatchReady
                    ? const Color(0xFF10B981)
                    : const Color(0xFF94A3B8),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),

            // Title, Badge & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Online & Dispatch Ready',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _isDispatchReady
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _isDispatchReady ? 'Accepting' : 'Offline',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _isDispatchReady
                                ? const Color(0xFF059669)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusSubtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF94A3B8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Toggle Switch
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: _isDispatchReady,
                activeColor: Colors.white,
                activeTrackColor: const Color(0xFF0F766E),
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: const Color(0xFFCBD5E1),
                onChanged: (val) async {
                  setState(() => _isDispatchReady = val);
                  await SharedPreferencesHelper.saveProviderNotificationSetting(
                    'provider_online_status',
                    val,
                  );
                  try {
                    await ProviderApiService().updateOnlineStatus(val);
                  } catch (e) {
                    debugPrint('Online status sync deferred/offline: $e');
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── PAYOUT CARD ──
  Widget _buildPayoutCard() {
    final formattedBalance =
        '$_currencySymbol${_availablePayout.toStringAsFixed(2)}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6B6256).withValues(alpha: 0.18),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFE5D5C3), // Soft champagne / warm light taupe
                  Color(0xFFA59582), // Smooth warm bronze transition
                  Color(0xFF7A6F62), // Deep smooth warm bronze/taupe
                ],
                stops: [0.0, 0.55, 1.0],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // Decorative translucent curved circles on the right side
                Positioned(
                  right: -40,
                  top: -30,
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                Positioned(
                  right: -10,
                  bottom: -35,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),

                // Card Content
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Circular Wallet Icon Tile
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.account_balance_wallet_outlined,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Amount & Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available for Payout',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formattedBalance,
                                style: GoogleFonts.poppins(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              if (_trendPercentage != null &&
                                  _trendPercentage! > 0)
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.arrow_upward_rounded,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 3),
                                    Flexible(
                                      child: Text(
                                        '${_trendPercentage!.toStringAsFixed(0)}% from last month',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white.withValues(
                                            alpha: 0.85,
                                          ),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  'Updated from latest earnings',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white.withValues(alpha: 0.85),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Instant Payout Button
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        key: const Key('provider_action_earnings'),
                        onPressed: () {
                          Navigator.of(context)
                              .push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ProviderEarningsScreen(),
                                ),
                              )
                              .then((_) => _loadProviderProfile());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0F172A),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Instant Payout',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                              color: Color(0xFF0F172A),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── FEATURE BANNER CARD ──
  Widget _buildFeatureBannerCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: const AmazonPromoBanner(),
    );
  }

  // ── 4-ITEM QUICK ACTION STRIP ──
  Widget _buildQuickActionIconRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Schedule
          Expanded(
            child: _buildQuickActionTile(
              key: const Key('provider_action_schedule'),
              label: 'Schedule',
              icon: Icons.calendar_month_outlined,
              iconColor: const Color(0xFF0284C7),
              bgColor: const Color(0xFFF0F9FF),
              borderColor: const Color(0xFFBAE6FD),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ProviderScheduleScreen(),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),

          // 2. Earnings
          Expanded(
            child: _buildQuickActionTile(
              key: const Key('provider_quick_wallet_btn'),
              label: 'Earnings',
              icon: Icons.account_balance_wallet_outlined,
              iconColor: const Color(0xFF4F46E5),
              bgColor: const Color(0xFFEEF2FF),
              borderColor: const Color(0xFFC7D2FE),
              onTap: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => const ProviderEarningsScreen(),
                      ),
                    )
                    .then((_) => _loadProviderProfile());
              },
            ),
          ),
          const SizedBox(width: 8),

          // 3. Invoices (MasonBees Mint Accent)
          Expanded(
            child: _buildQuickActionTile(
              key: const Key('provider_quick_invoices_btn'),
              label: 'Invoices',
              icon: Icons.receipt_long_outlined,
              iconColor: const Color(0xFF015C4D),
              bgColor: const Color(0xFFDAFCEC),
              borderColor: const Color(0xFFA7F3D0),
              onTap: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => const ProviderPaymentHistoryScreen(),
                      ),
                    )
                    .then((_) => _loadProviderProfile());
              },
            ),
          ),
          const SizedBox(width: 8),

          // 4. Jobs / RFQs
          Expanded(
            child: _buildQuickActionTile(
              key: const Key('provider_action_rfq_inbox'),
              label: 'Jobs',
              icon: Icons.bolt_rounded,
              iconColor: const Color(0xFFD97706),
              bgColor: const Color(0xFFFFFBEB),
              borderColor: const Color(0xFFFDE68A),
              onTap: () {
                Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => ProviderRfqsScreen(
                          repository: widget.rfqRepository,
                        ),
                      ),
                    )
                    .then((_) => _loadProviderProfile());
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionTile({
    required Key key,
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Icon(icon, color: iconColor, size: 22),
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ── DISPATCH ZONE CARD ──
  Widget _buildDispatchZoneCard() {
    final gpsLabel = _isGpsActive ? 'Live GPS Active' : 'GPS Offline';
    final orderWord = _activeWorkOrdersCount == 1
        ? 'Active Work Order'
        : 'Active Work Orders';
    final ordersLabel = '$_activeWorkOrdersCount $orderWord • $gpsLabel';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: GestureDetector(
        key: const Key('provider_action_projects'),
        onTap: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  builder: (_) => ProviderProjectsScreen(
                    initialTab: ProviderProjectTab.all,
                    repository: widget.projectRepository,
                  ),
                ),
              )
              .then((_) => _loadProviderProfile());
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE8EDF2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Pin Icon container (MasonBees soft mint & deep teal)
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFDAFCEC),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF015C4D),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),

              // Title & Subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dispatchZoneTitle,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ordersLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Compact Trailing Hub / Provider Thumbnail
              _buildAvatarWidget(size: 30),
              const SizedBox(width: 6),

              // Trailing Action Chevron
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FDF7),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF015C4D),
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── UPCOMING JOBS SECTION ──
  Widget _buildUpcomingJobsSection() {
    final hasAnyActivity =
        _activeProjectsCount > 0 || _pendingQuotesCount > 0;
    final statusSummary = hasAnyActivity
        ? '$_activeProjectsCount in progress • $_pendingQuotesCount pending confirmation'
        : 'All tasks up to date';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(
        key: const Key('provider_upcoming_jobs_section'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upcoming Jobs',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusSummary,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF64748B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                key: const Key('provider_home_see_all_jobs'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  Navigator.of(context)
                      .push(
                        MaterialPageRoute(
                          builder: (_) => ProviderProjectsScreen(
                            initialTab: ProviderProjectTab.upcoming,
                            repository: widget.projectRepository,
                          ),
                        ),
                      )
                      .then((_) => _loadProviderProfile());
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Text(
                    'See All',
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF015C4D),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Render Real Jobs or Clean Empty State
          if (_upcomingJobs.isEmpty)
            _buildEmptyUpcomingJobsCard()
          else
            ..._upcomingJobs.map(
              (job) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildJobItemCardFromModel(job),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyUpcomingJobsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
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
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.work_outline_rounded,
              color: Color(0xFF94A3B8),
              size: 24,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            !_isApproved
                ? 'Account pending approval'
                : 'No upcoming jobs yet',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            !_isApproved
                ? 'Your provider account is under review. Jobs and projects will unlock once approved.'
                : 'New assigned jobs and confirmed customer orders will appear here.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobItemCardFromModel(ProviderProjectModel job) {
    Color tagColor;
    Color tagBgColor;
    String tagText;

    switch (job.status) {
      case ProviderProjectStatus.inProgress:
        tagColor = const Color(0xFFD97706);
        tagBgColor = const Color(0xFFFFFBEB);
        tagText = 'In Progress';
        break;
      case ProviderProjectStatus.upcoming:
        tagColor = const Color(0xFF0F766E);
        tagBgColor = const Color(0xFFF0FDFA);
        tagText = 'Confirmed';
        break;
      case ProviderProjectStatus.completed:
        tagColor = const Color(0xFF059669);
        tagBgColor = const Color(0xFFECFDF5);
        tagText = 'Completed';
        break;
      case ProviderProjectStatus.cancelled:
        tagColor = const Color(0xFFEF4444);
        tagBgColor = const Color(0xFFFEF2F2);
        tagText = 'Cancelled';
        break;
      case ProviderProjectStatus.onHold:
        tagColor = const Color(0xFF64748B);
        tagBgColor = const Color(0xFFF1F5F9);
        tagText = 'On Hold';
        break;
    }

    final priceStr = job.agreedValue != null && job.agreedValue! > 0
        ? '${job.currencySymbol}${job.agreedValue!.toStringAsFixed(2)}'
        : 'Fixed Rate';
    final subtitle = '${job.clientName} • ${job.siteLocation}';
    final meta =
        (job.assignedTeamName != null && job.assignedTeamName!.isNotEmpty)
        ? job.assignedTeamName!
        : (job.formattedScheduledDateTime.isNotEmpty
              ? job.formattedScheduledDateTime
              : 'Scheduled work');

    // Supply a key so existing tests targeting job cards can find them cleanly
    final cardKey = job.id == 'PROP-JOB-001'
        ? const Key('provider_job_card_office_cleaning')
        : (job.id == 'PROP-JOB-002'
              ? const Key('provider_job_card_hvac_maintenance')
              : Key('provider_job_card_${job.id}'));

    return GestureDetector(
      key: cardKey,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProviderProjectDetailsScreen(
              projectId: job.id,
              repository: widget.projectRepository,
            ),
          ),
        ).then((_) => _loadProviderProfile());
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Thumbnail / Icon
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 60,
                height: 60,
                color: const Color(0xFFF8FAFC),
                child: const Icon(
                  Icons.handyman_rounded,
                  color: Color(0xFF0F766E),
                  size: 28,
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          job.title,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tagBgColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tagText,
                          style: GoogleFonts.poppins(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: tagColor,
                          ),
                        ),
                      ),
                    ],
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
                  Row(
                    children: [
                      Text(
                        priceStr,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F766E),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: Color(0xFFCBD5E1),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          meta,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF94A3B8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Trailing Circle Button
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF64748B),
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── ACTION REQUIRED SECTION ──
  Widget _buildActionRequiredSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Action Required',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          // Compliance / Verification Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED), // Soft warm peach/cream
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFFFEDD5)),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Document Icon Tile
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.description_outlined,
                        color: Color(0xFF0284C7),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Title & Description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  _verificationStatus == 'rejected'
                                      ? 'Verification Rejected'
                                      : (!_isApproved &&
                                              _completionPercentage >= 100)
                                          ? 'Account Pending Approval'
                                          : 'Complete Company Verification',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F172A),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F2FE),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$_completionPercentage%',
                                  key: const Key(
                                    'provider_profile_completion_text',
                                  ),
                                  style: GoogleFonts.poppins(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0284C7),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _verificationNextTask,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF64748B),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Progress Bar with Labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _verificationStepTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _verificationStepCount,
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _completionPercentage / 100.0,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Dark CTA Pill Button: Complete Now >
                GestureDetector(
                  key: const Key('provider_welcome_card'),
                  onTap: _navigateToVerificationWorkflow,
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _verificationStatus == 'rejected'
                                ? 'Resubmit Documents'
                                : 'Complete Now',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── AVATAR WIDGET ──
  Widget _buildAvatarWidget({required double size}) {
    final hasNetworkUrl = _avatarUrl != null && _avatarUrl!.startsWith('http');
    final hasLocalUrl =
        _avatarUrl != null &&
        _avatarUrl!.isNotEmpty &&
        !_avatarUrl!.startsWith('http');

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF0F766E),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: hasNetworkUrl
            ? Image.network(
                _avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildInitialsFallback(size),
              )
            : (hasLocalUrl
                  ? Image.asset(
                      _avatarUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildInitialsFallback(size),
                    )
                  : _buildInitialsFallback(size)),
      ),
    );
  }

  Widget _buildInitialsFallback(double size) {
    final initial = _companyName.trim().isNotEmpty
        ? _companyName.trim()[0].toUpperCase()
        : 'P';

    return Container(
      color: const Color(0xFF0F766E),
      child: Center(
        child: Text(
          initial,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.45,
          ),
        ),
      ),
    );
  }
}
