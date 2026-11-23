import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../payments/provider_request_payment_screen.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import '../../models/provider_execution_models.dart';
import '../../models/provider_project_model.dart';
import '../../repositories/provider_execution_repository.dart';

/// Screen 3 – Completion Report
/// Displays completion summary (duration, team, tasks percentage), completion photo gallery,
/// provider notes, verification badges, and action to submit for verification.
class ProviderCompletionReportScreen extends StatefulWidget {
  final String projectId;
  final ProviderProjectModel? preloadedProject;
  final ProviderCompletionReportModel? preloadedReport;
  final IProviderExecutionRepository? repository;

  const ProviderCompletionReportScreen({
    super.key,
    required this.projectId,
    this.preloadedProject,
    this.preloadedReport,
    this.repository,
  });

  static const Color _tealColor = Color(0xFF0D6B5C);
  static const Color _lightMint = Color(0xFFE8F5F1);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _bodyGrey = Color(0xFF6B7280);
  static const Color _labelGrey = Color(0xFF8692A6);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _backgroundColor = Color(0xFFF2F9F6);

  @override
  State<ProviderCompletionReportScreen> createState() =>
      _ProviderCompletionReportScreenState();
}

class _ProviderCompletionReportScreenState
    extends State<ProviderCompletionReportScreen> {
  late final IProviderExecutionRepository _repository;
  ProviderProjectModel? _project;
  ProviderCompletionReportModel? _report;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderExecutionRepository();
    _project = widget.preloadedProject;
    _report = widget.preloadedReport;
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _isLoading = true);
    try {
      _project ??= await _repository.getProject(widget.projectId);
      _report ??= await _repository.getCompletionReport(widget.projectId);
    } catch (e) {
      debugPrint('Error loading completion report: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleSubmitVerification() async {
    if (_isSubmitting) return;

    final reportToSubmit = _report ??
        ProviderCompletionReportModel(
          projectId: widget.projectId,
          providerNotes:
              'Full deep clean completed as per requirements. All areas inspected and verified.',
          submittedAt: DateTime.now(),
        );

    setState(() => _isSubmitting = true);

    try {
      final updated = await _repository.submitVerification(
          widget.projectId, reportToSubmit);
      if (mounted) {
        setState(() {
          _report = updated;
          _isSubmitting = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Report submitted for verification!',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: ProviderCompletionReportScreen._tealColor,
          ),
        );

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProviderRequestPaymentScreen(
              projectId: widget.projectId,
              preloadedProject: _project,
              executionRepo: _repository,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Verification submission failed: $e',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _openGallery() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Completion Photos Gallery',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ProviderCompletionReportScreen._darkNavy,
                ),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 6,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.2,
                ),
                itemBuilder: (ctx, idx) => Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(Icons.image_outlined,
                        color: Colors.white70, size: 24),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Close',
                  style: GoogleFonts.poppins(
                    color: ProviderCompletionReportScreen._tealColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProviderCompletionReportScreen._backgroundColor,
      appBar: _buildHeader(),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: ProviderCompletionReportScreen._tealColor,
                ),
              )
            : _buildContent(),
      ),
      bottomNavigationBar:
          const ProviderBottomNavWidget(currentIndex: 0),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(132),
      child: Container(
        color: Colors.white,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              top: 6,
              bottom: 16,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Centered Title Block
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'COMPLETION REPORT',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ProviderCompletionReportScreen._labelGrey,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 48),
                      child: Text(
                        _project?.title.isNotEmpty == true
                            ? _project!.title
                            : 'ABC Business Centre',
                        key: const Key('provider_completion_project_title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: ProviderCompletionReportScreen._darkNavy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFDF5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFBBF24),
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: Color(0xFFD97706),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'PENDING VERIFICATION',
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFD97706),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Circular Back Button on Left
                Positioned(
                  left: 0,
                  top: 2,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: ProviderCompletionReportScreen._borderColor,
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      key: const Key('provider_completion_btn_back'),
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        size: 24,
                        color: ProviderCompletionReportScreen._darkNavy,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Completion Summary Single Unified Card
          _buildSummaryCards(),

          const SizedBox(height: 16),

          // 2. Completion Photos Card
          _buildPhotosCard(),

          const SizedBox(height: 16),

          // 3. Provider Notes Card
          _buildNotesCard(),

          const SizedBox(height: 20),

          // 4. Security & Audit Badges
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, size: 15, color: Color(0xFF10B981)),
                const SizedBox(width: 5),
                Text(
                  'GPS VERIFIED',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ProviderCompletionReportScreen._bodyGrey,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.lock, size: 15, color: Color(0xFF10B981)),
                const SizedBox(width: 5),
                Text(
                  'ENCRYPTED AUDIT',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: ProviderCompletionReportScreen._bodyGrey,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 5. Submit for Verification Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('provider_btn_submit_verification'),
              onPressed: _isSubmitting ? null : _handleSubmitVerification,
              style: ElevatedButton.styleFrom(
                backgroundColor: ProviderCompletionReportScreen._tealColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.send_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Submit for Verification',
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
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final duration = _report?.durationText ?? '5h 45m';
    final team = '${_report?.teamCount ?? 3} Members';
    final tasks = '${_report?.tasksPercentage ?? 100}%';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ProviderCompletionReportScreen._borderColor.withOpacity(0.6),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. DURATION
          Expanded(
            child: _buildMetricItem(
              iconWidget: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: ProviderCompletionReportScreen._lightMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.access_time_filled_rounded,
                  color: ProviderCompletionReportScreen._tealColor,
                  size: 22,
                ),
              ),
              label: 'DURATION',
              value: duration,
              valueKey: const Key('provider_completion_duration'),
              valueColor: ProviderCompletionReportScreen._darkNavy,
            ),
          ),

          // 2. TEAM
          Expanded(
            child: _buildMetricItem(
              iconWidget: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: ProviderCompletionReportScreen._lightMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.groups_rounded,
                  color: ProviderCompletionReportScreen._tealColor,
                  size: 22,
                ),
              ),
              label: 'TEAM',
              value: team,
              valueKey: const Key('provider_completion_team'),
              valueColor: ProviderCompletionReportScreen._darkNavy,
            ),
          ),

          // 3. TASKS
          Expanded(
            child: _buildMetricItem(
              iconWidget: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: ProviderCompletionReportScreen._lightMint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF0D9488),
                  size: 22,
                ),
              ),
              label: 'TASKS',
              value: tasks,
              valueKey: const Key('provider_completion_tasks'),
              valueColor: const Color(0xFF0D9488),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required Widget iconWidget,
    required String label,
    required String value,
    required Key valueKey,
    required Color valueColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        iconWidget,
        const SizedBox(height: 12),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: ProviderCompletionReportScreen._labelGrey,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              key: valueKey,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotosCard() {
    final photosCount = _report?.photoUrls.isNotEmpty == true
        ? _report!.photoUrls.length
        : 6;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ProviderCompletionReportScreen._borderColor.withOpacity(0.6),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Completion Photos ($photosCount)',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ProviderCompletionReportScreen._darkNavy,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                key: const Key('provider_completion_view_all_photos'),
                onTap: _openGallery,
                child: Text(
                  'View All',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: ProviderCompletionReportScreen._tealColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 6,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: _openGallery,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.apartment_rounded,
                      color: Colors.white.withOpacity(0.5),
                      size: 28,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    final notes = _report?.providerNotes.isNotEmpty == true
        ? _report!.providerNotes
        : 'Full deep clean completed as per requirements. All areas inspected and verified. Special attention was given to the high-traffic lobby area and glass partitions.';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ProviderCompletionReportScreen._borderColor.withOpacity(0.6),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.format_quote_rounded,
                size: 20,
                color: ProviderCompletionReportScreen._tealColor,
              ),
              const SizedBox(width: 6),
              Text(
                'Provider Notes',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: ProviderCompletionReportScreen._darkNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '"$notes"',
            key: const Key('provider_completion_notes_text'),
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              height: 1.5,
              fontStyle: FontStyle.italic,
              color: ProviderCompletionReportScreen._bodyGrey,
            ),
          ),
        ],
      ),
    );
  }
}
