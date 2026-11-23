import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/provider_project_model.dart';
import 'provider_project_execution_screen.dart';
import 'provider_start_job_screen.dart';
import 'provider_work_checklist_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../../widgets/provider_project_status_badge.dart';

/// Provider Project Details Screen
/// Displays full details for an assigned project, progress information,
/// agreed value, client details, work checklist link, and Start Job action.
class ProviderProjectDetailsScreen extends StatefulWidget {
  final String projectId;
  final ProviderProjectModel? preloadedModel;
  final IProviderProjectRepository? repository;

  const ProviderProjectDetailsScreen({
    super.key,
    required this.projectId,
    this.preloadedModel,
    this.repository,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _cardBorderColor = Color(0xFFF1F5F9);
  static const Color _textGrey = Color(0xFF64748B);
  static const Color _labelGrey = Color(0xFF94A3B8);

  @override
  State<ProviderProjectDetailsScreen> createState() =>
      _ProviderProjectDetailsScreenState();
}

class _ProviderProjectDetailsScreenState
    extends State<ProviderProjectDetailsScreen> {
  late final IProviderProjectRepository _repository;
  ProviderProjectModel? _project;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderProjectRepository();
    if (widget.preloadedModel != null) {
      _project = widget.preloadedModel;
    } else {
      _loadProjectDetails();
    }
  }

  Future<void> _loadProjectDetails() async {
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
      final fetched = await _repository.getProjectDetails(widget.projectId);
      if (mounted) {
        setState(() {
          _project = fetched;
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

  Future<void> _handleStartJob() async {
    if (_project == null) return;
    final updated = await Navigator.of(context).push<ProviderProjectModel>(
      MaterialPageRoute(
        builder: (_) => ProviderStartJobScreen(
          projectId: _project!.id,
          preloadedProject: _project,
          repository: _repository,
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _project = updated;
      });
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderProjectExecutionScreen(
            projectId: updated.id,
            preloadedProject: updated,
          ),
        ),
      );
    }
  }

  void _navigateToWorkChecklist() {
    if (_project == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderWorkChecklistScreen(
          projectId: _project!.id,
          projectTitle: _project!.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderProjectDetailsScreen._backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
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
            key: const Key('provider_btn_back_project_details'),
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                    color: ProviderProjectDetailsScreen._borderColor),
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
                color: ProviderProjectDetailsScreen._darkNavy,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Project Details',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ProviderProjectDetailsScreen._darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        key: Key('provider_project_details_loading'),
        child: CircularProgressIndicator(
          color: ProviderProjectDetailsScreen._tealColor,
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
              const Icon(Icons.error_outline_rounded,
                  size: 40, color: Colors.red),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: ProviderProjectDetailsScreen._textGrey,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('provider_btn_retry_project_details'),
                onPressed: _loadProjectDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProviderProjectDetailsScreen._tealColor,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_project == null) {
      return const Center(
        child: Text('Project details not available.'),
      );
    }

    final p = _project!;
    final isUpcoming = p.status == ProviderProjectStatus.upcoming;
    final isActive = p.status == ProviderProjectStatus.inProgress ||
        p.status == ProviderProjectStatus.onHold;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Project Overview Card
          _buildOverviewCard(p),
          const SizedBox(height: 16),

          // Progress Card (if Active)
          if (isActive && p.progressPercentage != null) ...[
            _buildProgressCard(p),
            const SizedBox(height: 16),
          ],

          // Service & Team Card
          _buildServiceAndTeamCard(p),
          const SizedBox(height: 16),

          // Description Card
          if (p.description != null && p.description!.isNotEmpty) ...[
            _buildDescriptionCard(p),
            const SizedBox(height: 16),
          ],

          // View Work Checklist Button
          _buildWorkChecklistButton(),
          const SizedBox(height: 16),

          // Project Execution & Live Session Button (if inProgress / active)
          if (isActive) ...[
            _buildExecutionButton(p),
            const SizedBox(height: 16),
          ],

          // Start Job Button (if Upcoming)
          if (isUpcoming) ...[
            _buildStartJobButton(),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewCard(ProviderProjectModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: ProviderProjectDetailsScreen._cardBorderColor),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  p.title,
                  key: const Key('provider_detail_project_title'),
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ProviderProjectDetailsScreen._darkNavy,
                  ),
                ),
              ),
              ProviderProjectStatusBadge(
                status: p.status,
                paymentStatus: p.paymentStatus,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            p.clientName,
            key: const Key('provider_detail_client_name'),
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: ProviderProjectDetailsScreen._labelGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),

          // Location
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: ProviderProjectDetailsScreen._labelGrey,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  p.siteLocation,
                  key: const Key('provider_detail_site_location'),
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    color: ProviderProjectDetailsScreen._textGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Value and Date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AGREED VALUE',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: ProviderProjectDetailsScreen._labelGrey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.formattedValue,
                    key: const Key('provider_detail_agreed_value'),
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: ProviderProjectDetailsScreen._tealColor,
                    ),
                  ),
                ],
              ),
              if (p.formattedStartDate.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'START DATE',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: ProviderProjectDetailsScreen._labelGrey,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.formattedStartDate,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderProjectDetailsScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(ProviderProjectModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: ProviderProjectDetailsScreen._cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'WORK PROGRESS',
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: ProviderProjectDetailsScreen._labelGrey,
                ),
              ),
              Text(
                '${p.progressPercentage}%',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: ProviderProjectDetailsScreen._tealColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (p.progressPercentage! / 100).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                ProviderProjectDetailsScreen._tealColor,
              ),
            ),
          ),
          if (p.nextStage != null) ...[
            const SizedBox(height: 8),
            Text(
              'Next Stage: ${p.nextStage!}',
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: ProviderProjectDetailsScreen._textGrey,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildServiceAndTeamCard(ProviderProjectModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: ProviderProjectDetailsScreen._cardBorderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SERVICE CATEGORY',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: ProviderProjectDetailsScreen._labelGrey,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  p.serviceCategory,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: ProviderProjectDetailsScreen._darkNavy,
                  ),
                ),
              ],
            ),
          ),
          if (p.assignedTeamName != null) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'ASSIGNED TEAM',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: ProviderProjectDetailsScreen._labelGrey,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.assignedTeamName!,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: ProviderProjectDetailsScreen._darkNavy,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDescriptionCard(ProviderProjectModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: ProviderProjectDetailsScreen._cardBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROJECT DESCRIPTION',
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: ProviderProjectDetailsScreen._labelGrey,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            p.description!,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: ProviderProjectDetailsScreen._textGrey,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkChecklistButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        key: const Key('provider_detail_btn_checklist'),
        onPressed: _navigateToWorkChecklist,
        style: OutlinedButton.styleFrom(
          foregroundColor: ProviderProjectDetailsScreen._darkNavy,
          side: const BorderSide(color: Color(0xFFCBD5E1)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'View Work Checklist',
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
      child: ElevatedButton(
        key: const Key('provider_detail_btn_start_job'),
        onPressed: _handleStartJob,
        style: ElevatedButton.styleFrom(
          backgroundColor: ProviderProjectDetailsScreen._tealColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          'Start Job',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildExecutionButton(ProviderProjectModel p) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        key: const Key('provider_detail_btn_execution'),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProviderProjectExecutionScreen(
                projectId: p.id,
                preloadedProject: p,
              ),
            ),
          );
        },
        icon: const Icon(Icons.play_circle_outline_rounded, size: 20),
        label: Text(
          'Project Execution & Live Session',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: ProviderProjectDetailsScreen._tealColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

