import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/provider_project_model.dart';
import '../../repositories/provider_project_repository.dart';

/// Provider Start Job Screen
/// Allows a Provider to confirm readiness (tools ready + details reviewed)
/// and formally start an upcoming assigned project.
class ProviderStartJobScreen extends StatefulWidget {
  final String projectId;
  final ProviderProjectModel? preloadedProject;
  final IProviderProjectRepository? repository;

  const ProviderStartJobScreen({
    super.key,
    required this.projectId,
    this.preloadedProject,
    this.repository,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _lightMint = Color(0xFFE8F5F1);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF6B7280);
  static const Color _labelGrey = Color(0xFF94A3B8);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFFAF6F0);

  @override
  State<ProviderStartJobScreen> createState() => _ProviderStartJobScreenState();
}

class _ProviderStartJobScreenState extends State<ProviderStartJobScreen> {
  late final IProviderProjectRepository _repository;

  ProviderProjectModel? _project;
  bool _isLoading = false;
  String? _errorMessage;

  // Readiness Checkboxes
  bool _toolsReady = false;
  bool _detailsReviewed = false;
  String? _validationError;

  // Start Job Submission state
  bool _isStartingJob = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderProjectRepository();
    if (widget.preloadedProject != null) {
      _project = widget.preloadedProject;
    } else {
      _fetchProject();
    }
  }

  Future<void> _fetchProject() async {
    if (widget.projectId.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Invalid or missing project ID.';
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
    if (_isStartingJob) return;

    // 1. Validate both readiness checkboxes are selected
    if (!_toolsReady || !_detailsReviewed) {
      setState(() {
        _validationError =
            'Please confirm both readiness checks before starting the job.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _validationError!,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // 2. Validate actual project ID
    if (widget.projectId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cannot start job: Invalid project ID.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // 3. Provider session verification
    final prefs = await SharedPreferences.getInstance();
    final accountType = prefs.getString('account_type');
    if (accountType != null &&
        accountType.isNotEmpty &&
        accountType.toLowerCase() != 'provider') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unauthorized: This action is exclusively for Providers.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // 4. Validate current project status
    if (_project != null) {
      if (_project!.status == ProviderProjectStatus.completed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'This project has already been completed.',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
        return;
      }

      if (_project!.status == ProviderProjectStatus.inProgress) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'This project is already in progress.',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: Colors.orange.shade800,
          ),
        );
        return;
      }

      if (_project!.status == ProviderProjectStatus.cancelled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cancelled projects cannot be started.',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }
    }

    setState(() {
      _isStartingJob = true;
      _validationError = null;
    });

    try {
      final updated = await _repository.startJob(widget.projectId);
      if (mounted) {
        setState(() {
          _project = updated;
          _isStartingJob = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Job started! ${updated.title} is now in progress.',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: ProviderStartJobScreen._tealColor,
          ),
        );

        // Return updated project to caller screen
        Navigator.of(context).pop(updated);
      }
    } catch (e) {
      if (mounted) {
        final errorMsg = e.toString().replaceFirst('Exception: ', '');
        setState(() {
          _isStartingJob = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to start job: $errorMsg',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderStartJobScreen._backgroundColor,
      appBar: _buildHeader(),
      body: SafeArea(child: _buildBody()),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            bottom: BorderSide(
              color: ProviderStartJobScreen._borderColor,
              width: 1.0,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                IconButton(
                  key: const Key('provider_start_job_btn_back'),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: ProviderStartJobScreen._darkNavy,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'Start Job',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: ProviderStartJobScreen._darkNavy,
                      ),
                    ),
                  ),
                ),
                // Symmetry placeholder
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: ProviderStartJobScreen._tealColor,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: ProviderStartJobScreen._darkNavy,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('provider_start_job_btn_retry'),
                onPressed: _fetchProject,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProviderStartJobScreen._tealColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final project = _project;
    if (project == null) {
      return Center(
        child: Text(
          'Project not found.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: ProviderStartJobScreen._bodyGrey,
          ),
        ),
      );
    }

    final bool bothChecked = _toolsReady && _detailsReviewed;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Project Information Card
          _buildProjectInfoCard(project),

          const SizedBox(height: 24),

          // 2. Readiness Section Heading
          Center(
            child: Text(
              'Are you ready to begin this project?',
              key: const Key('provider_start_job_readiness_heading'),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ProviderStartJobScreen._darkNavy,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 3. Checkbox 1: Tools & Equipment Ready
          _buildCheckCard(
            key: const Key('provider_start_job_checkbox_tools_container'),
            checkboxKey: const Key('provider_start_job_checkbox_tools'),
            title: 'Required tools and equipment are ready.',
            isChecked: _toolsReady,
            onChanged: (val) {
              setState(() {
                _toolsReady = val;
                if (_toolsReady && _detailsReviewed) {
                  _validationError = null;
                }
              });
            },
          ),

          const SizedBox(height: 12),

          // 4. Checkbox 2: Project Details Reviewed
          _buildCheckCard(
            key: const Key('provider_start_job_checkbox_details_container'),
            checkboxKey: const Key('provider_start_job_checkbox_details'),
            title: 'Project details have been reviewed.',
            isChecked: _detailsReviewed,
            onChanged: (val) {
              setState(() {
                _detailsReviewed = val;
                if (_toolsReady && _detailsReviewed) {
                  _validationError = null;
                }
              });
            },
          ),

          // Validation message
          if (_validationError != null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                _validationError!,
                key: const Key('provider_start_job_validation_message'),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],

          const SizedBox(height: 28),

          // 5. Start Job Primary Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('provider_start_job_btn_submit'),
              onPressed: _isStartingJob ? null : _handleStartJob,
              style: ElevatedButton.styleFrom(
                backgroundColor: ProviderStartJobScreen._tealColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor: ProviderStartJobScreen._tealColor
                    .withOpacity(0.5),
                elevation: bothChecked ? 1 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: _isStartingJob
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.build_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Start Job',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 12),

          // 6. Back to Project Button
          Center(
            child: TextButton(
              key: const Key('provider_start_job_btn_back_to_project'),
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Back to Project',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ProviderStartJobScreen._tealColor,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildProjectInfoCard(ProviderProjectModel project) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ProviderStartJobScreen._borderColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Building icon + Project Name + Client
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: ProviderStartJobScreen._lightMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: ProviderStartJobScreen._tealColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title.isNotEmpty
                          ? project.title
                          : 'Untitled Project',
                      key: const Key('provider_start_job_project_title'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ProviderStartJobScreen._darkNavy,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.clientName.isNotEmpty
                          ? project.clientName
                          : 'Client not specified',
                      key: const Key('provider_start_job_client_name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ProviderStartJobScreen._bodyGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Row 2: Location icon + Location
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: ProviderStartJobScreen._lightMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: ProviderStartJobScreen._tealColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Location',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: ProviderStartJobScreen._labelGrey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.siteLocation.isNotEmpty
                          ? project.siteLocation
                          : 'Location not specified',
                      key: const Key('provider_start_job_location'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderStartJobScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Row 3: Clock icon + Scheduled Date & Time
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: ProviderStartJobScreen._lightMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.access_time_rounded,
                  color: ProviderStartJobScreen._tealColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Scheduled Date & Time',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: ProviderStartJobScreen._labelGrey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.formattedScheduledDateTimeLong,
                      key: const Key('provider_start_job_scheduled_time'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderStartJobScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckCard({
    required Key key,
    required Key checkboxKey,
    required String title,
    required bool isChecked,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      key: key,
      onTap: () => onChanged(!isChecked),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isChecked
                ? ProviderStartJobScreen._tealColor
                : ProviderStartJobScreen._borderColor,
            width: isChecked ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.015),
              blurRadius: 6,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                key: checkboxKey,
                value: isChecked,
                activeColor: ProviderStartJobScreen._tealColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                side: BorderSide(
                  color: isChecked
                      ? ProviderStartJobScreen._tealColor
                      : const Color(0xFFCBD5E1),
                  width: 1.5,
                ),
                onChanged: (val) => onChanged(val ?? false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ProviderStartJobScreen._darkNavy,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
