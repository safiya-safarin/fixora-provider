import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/provider_project_model.dart';
import '../projects/provider_project_details_screen.dart';
import '../projects/provider_work_checklist_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../../models/provider_job_confirmed_model.dart';
import '../../repositories/provider_job_confirmed_repository.dart';

/// Provider Job Confirmed Notification Detail Screen
/// Exclusively for the Service Provider role.
/// Opened when a provider taps a Job Confirmed notification.
/// Displays the confirmation badge, confirmed project details, agreed value, and View Work Checklist action.
class ProviderJobConfirmedScreen extends StatefulWidget {
  final String projectId;
  final String? notificationId;
  final Map<String, dynamic>? initialData;
  final IProviderJobConfirmedRepository? repository;
  final ProviderJobConfirmedModel? preloadedModel;

  const ProviderJobConfirmedScreen({
    super.key,
    required this.projectId,
    this.notificationId,
    this.initialData,
    this.repository,
    this.preloadedModel,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _cardBorderColor = Color(0xFFF1F5F9);
  static const Color _textGrey = Color(0xFF64748B);
  static const Color _labelGrey = Color(0xFF94A3B8);
  static const Color _mintBg = Color(0xFFE6F7F5);

  @override
  State<ProviderJobConfirmedScreen> createState() =>
      _ProviderJobConfirmedScreenState();
}

class _ProviderJobConfirmedScreenState extends State<ProviderJobConfirmedScreen> {
  late final IProviderJobConfirmedRepository _repository;
  ProviderJobConfirmedModel? _model;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderJobConfirmedRepository();

    if (widget.preloadedModel != null) {
      _model = widget.preloadedModel;
    }

    _initData();
  }

  Future<void> _initData() async {
    // 1. Mark notification as read if notificationId is present
    if (widget.notificationId != null &&
        widget.notificationId!.trim().isNotEmpty) {
      _repository.markNotificationAsRead(widget.notificationId!).catchError((_) {});
    }

    // 2. If preloaded model is present, no need to fetch unless forced
    if (_model != null) return;

    if (widget.projectId.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Project ID is missing or invalid.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await _repository.getConfirmedJobDetails(
        projectId: widget.projectId,
        initialData: widget.initialData,
      );

      if (mounted) {
        setState(() {
          _model = fetched;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToWorkChecklist() {
    if (_model == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderWorkChecklistScreen(
          projectId: _model!.projectId,
          projectTitle: _model!.projectName,
        ),
      ),
    );
  }

  void _navigateToProjectDetails() {
    if (_model == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderProjectDetailsScreen(
          projectId: _model!.projectId,
        ),
      ),
    ).then((_) {
      if (mounted) {
        _initData();
      }
    });
  }

  bool get _isEligibleToStart {
    if (_model == null) return false;
    final currentStatus = ProviderProjectRepository.getProjectStatus(_model!.projectId);
    if (currentStatus == ProviderProjectStatus.inProgress ||
        currentStatus == ProviderProjectStatus.completed ||
        _model!.status.toLowerCase().contains('progress') ||
        _model!.status.toLowerCase().contains('complet')) {
      return false;
    }

    if (_model!.scheduledDate != null) {
      final now = DateTime.now();
      final sched = _model!.scheduledDate!;
      final schedDay = DateTime(sched.year, sched.month, sched.day);
      final today = DateTime(now.year, now.month, now.day);
      if (today.isBefore(schedDay)) {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderJobConfirmedScreen._backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with back button and title
            _buildTopBar(),

            // Content
            Expanded(
              child: _buildBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          InkWell(
            key: const Key('provider_btn_back_job_confirmed'),
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: ProviderJobConfirmedScreen._borderColor),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 15,
                color: ProviderJobConfirmedScreen._darkNavy,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Job Confirmed',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ProviderJobConfirmedScreen._darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        key: Key('provider_job_confirmed_loading'),
        child: CircularProgressIndicator(
          color: ProviderJobConfirmedScreen._tealColor,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.error_outline_rounded,
                  color: Colors.red.shade600,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Unable to Load Job',
                style: GoogleFonts.poppins(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: ProviderJobConfirmedScreen._darkNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: ProviderJobConfirmedScreen._textGrey,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                key: const Key('provider_btn_retry_job_confirmed'),
                onPressed: _initData,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProviderJobConfirmedScreen._tealColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_model == null) {
      return Center(
        key: const Key('provider_job_confirmed_missing_project'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.folder_off_outlined,
                size: 48,
                color: ProviderJobConfirmedScreen._labelGrey,
              ),
              const SizedBox(height: 14),
              Text(
                'Missing Project Information',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ProviderJobConfirmedScreen._darkNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'The project record associated with this notification could not be identified.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: ProviderJobConfirmedScreen._textGrey,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ProviderJobConfirmedScreen._darkNavy,
                  side: const BorderSide(color: ProviderJobConfirmedScreen._borderColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Return to Notifications'),
              ),
            ],
          ),
        ),
      );
    }

    final model = _model!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          // 1. Job Confirmation Success Card
          _buildSuccessCard(model),
          const SizedBox(height: 16),

          // 2. Project Details Card
          _buildProjectDetailsCard(model),
          const SizedBox(height: 20),

          // 3. View Work Checklist Button
          _buildViewWorkChecklistButton(),
          const SizedBox(height: 12),

          // 4. View Project Details Action
          _buildViewProjectDetailsButton(),

          // 5. Start Job Action (only when eligible to start)
          if (_isEligibleToStart) ...[
            const SizedBox(height: 12),
            _buildStartJobButton(),
          ],
          const SizedBox(height: 16),

          // 6. Informational Message Note
          _buildInformationalNote(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSuccessCard(ProviderJobConfirmedModel model) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ProviderJobConfirmedScreen._cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Circular mint background with teal success check icon
          Container(
            key: const Key('provider_icon_job_confirmed_success'),
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: ProviderJobConfirmedScreen._mintBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: ProviderJobConfirmedScreen._tealColor,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),

          // Heading: Job Confirmed!
          Text(
            'Job Confirmed!',
            style: GoogleFonts.poppins(
              fontSize: 18.5,
              fontWeight: FontWeight.w700,
              color: ProviderJobConfirmedScreen._darkNavy,
            ),
          ),
          const SizedBox(height: 8),

          // Description
          Text(
            'The client has approved your availability. This job is now officially on your schedule.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: ProviderJobConfirmedScreen._textGrey,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),

          // Date badge
          Container(
            key: const Key('provider_badge_scheduled_date'),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: ProviderJobConfirmedScreen._mintBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              model.scheduledBadgeText,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ProviderJobConfirmedScreen._tealColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectDetailsCard(ProviderJobConfirmedModel model) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ProviderJobConfirmedScreen._cardBorderColor),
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
          // Card Header: Project Details + SCHEDULED badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Project Details',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ProviderJobConfirmedScreen._darkNavy,
                ),
              ),
              Container(
                key: const Key('provider_badge_project_status'),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ProviderJobConfirmedScreen._mintBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  model.status.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: ProviderJobConfirmedScreen._tealColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // PROJECT NAME
          _buildFieldSection(
            label: 'PROJECT NAME',
            value: model.projectName,
            valueKey: const Key('provider_text_project_name'),
            isBold: true,
          ),
          const SizedBox(height: 14),

          // CLIENT
          _buildFieldSection(
            label: 'CLIENT',
            value: model.clientName,
            valueKey: const Key('provider_text_client_name'),
            isBold: true,
          ),
          const SizedBox(height: 14),

          // SITE LOCATION
          Text(
            'SITE LOCATION',
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: ProviderJobConfirmedScreen._labelGrey,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 15,
                  color: ProviderJobConfirmedScreen._labelGrey,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  model.siteLocation,
                  key: const Key('provider_text_site_location'),
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: ProviderJobConfirmedScreen._textGrey,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Divider
          const Divider(
            height: 1,
            color: ProviderJobConfirmedScreen._cardBorderColor,
          ),
          const SizedBox(height: 14),

          // Bottom Row: AGREED VALUE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'AGREED VALUE',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: ProviderJobConfirmedScreen._labelGrey,
                ),
              ),
              Text(
                model.formattedAgreedValue,
                key: const Key('provider_text_agreed_value'),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: ProviderJobConfirmedScreen._tealColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFieldSection({
    required String label,
    required String value,
    required Key valueKey,
    bool isBold = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: ProviderJobConfirmedScreen._labelGrey,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          key: valueKey,
          style: GoogleFonts.poppins(
            fontSize: 14.5,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: ProviderJobConfirmedScreen._darkNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildViewWorkChecklistButton() {
    return InkWell(
      key: const Key('provider_btn_view_work_checklist'),
      onTap: _navigateToWorkChecklist,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 48,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFCBD5E1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.015),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          'View Work Checklist',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ProviderJobConfirmedScreen._darkNavy,
          ),
        ),
      ),
    );
  }

  Widget _buildViewProjectDetailsButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        key: const Key('provider_btn_view_project_details'),
        onPressed: _navigateToProjectDetails,
        style: OutlinedButton.styleFrom(
          foregroundColor: ProviderJobConfirmedScreen._tealColor,
          side: const BorderSide(color: ProviderJobConfirmedScreen._tealColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'View Project Details',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildStartJobButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        key: const Key('provider_btn_start_job_confirmed'),
        onPressed: _navigateToProjectDetails,
        icon: const Icon(Icons.play_arrow_rounded, size: 20),
        label: Text(
          'Start Job',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: ProviderJobConfirmedScreen._tealColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildInformationalNote() {
    return Text(
      'You can start the job on the scheduled date. Ensure you have all necessary equipment ready.',
      key: const Key('provider_text_job_confirmed_footer_note'),
      textAlign: TextAlign.center,
      style: GoogleFonts.poppins(
        fontSize: 11.5,
        color: ProviderJobConfirmedScreen._labelGrey,
        height: 1.4,
      ),
    );
  }
}

