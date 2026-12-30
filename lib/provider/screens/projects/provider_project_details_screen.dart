import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/provider_project_model.dart';
import 'provider_project_execution_screen.dart';
import 'provider_rams_approval_screen.dart';
import 'provider_work_checklist_screen.dart';
import '../../repositories/provider_project_repository.dart';
import '../../widgets/amazon_promo_banner.dart';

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
  static const Color _backgroundColor = Color(0xFFFAF6F0);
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
        builder: (_) => ProviderRamsApprovalScreen(
          projectId: _project!.id,
          project: _project!,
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
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
                  color: ProviderProjectDetailsScreen._borderColor,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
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
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'PROVIDER PORTAL',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.0,
                    color: ProviderProjectDetailsScreen._labelGrey,
                  ),
                ),
                Text(
                  'Project Overview',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ProviderProjectDetailsScreen._darkNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: ProviderProjectDetailsScreen._borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.more_horiz_rounded,
                size: 18,
                color: ProviderProjectDetailsScreen._darkNavy,
              ),
              onPressed: () {},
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
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: Colors.red,
              ),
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
      return const Center(child: Text('Project details not available.'));
    }

    final p = _project!;
    final isUpcoming = p.status == ProviderProjectStatus.upcoming;
    final isActive =
        p.status == ProviderProjectStatus.inProgress ||
        p.status == ProviderProjectStatus.onHold;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AmazonPromoBanner(),
                const SizedBox(height: 16),

                // Mint/Teal-tinted Project Summary Card
                _buildOverviewCard(p),
                const SizedBox(height: 16),

                // Client & Location Card
                _buildClientAndLocationCard(p),
                const SizedBox(height: 16),

                // Required Documents & Protocols Card
                _buildDocumentsCard(),
                const SizedBox(height: 16),

                // Site Pre-Inspection Photos Card
                _buildPreInspectionPhotosCard(),
                const SizedBox(height: 16),

                // Progress Card (if Active)
                if (isActive && p.progressPercentage != null) ...[
                  _buildProgressCard(p),
                  const SizedBox(height: 16),
                ],

                // View Work Checklist Button
                _buildWorkChecklistButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        // Pinned bottom CTA
        if (isUpcoming || isActive)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: isUpcoming
                ? _buildStartJobButton()
                : _buildExecutionButton(p),
          ),
      ],
    );
  }

  Widget _buildOverviewCard(ProviderProjectModel p) {
    final currency = p.currencySymbol.isNotEmpty ? p.currencySymbol : '£';
    final amountStr = '$currency${(p.agreedValue ?? 1500.0).toStringAsFixed(2)}';
    final projectIdLabel = p.id.isNotEmpty ? 'ID: ${p.id}' : 'ID: FX-1025';
    final dateStr = p.formattedScheduledDateTime.isNotEmpty
        ? p.formattedScheduledDateTime.split('•').first.trim()
        : '07 Aug 2026';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF7F3), // Mint/teal-tinted summary card
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFD1ECE4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      p.status == ProviderProjectStatus.upcoming
                          ? 'SCHEDULED'
                          : p.status.displayName.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: ProviderProjectDetailsScreen._tealColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    projectIdLabel,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: ProviderProjectDetailsScreen._textGrey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Terms: Fixed Payout',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: ProviderProjectDetailsScreen._textGrey,
                    ),
                  ),
                  Text(
                    amountStr,
                    key: const Key('provider_detail_agreed_value'),
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ProviderProjectDetailsScreen._tealColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1FAE5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '100% On Completion',
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: ProviderProjectDetailsScreen._tealColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            p.title,
            key: const Key('provider_detail_project_title'),
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ProviderProjectDetailsScreen._darkNavy,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            p.description?.isNotEmpty == true
                ? p.description!
                : 'Specialized sanitization & carpet treatment',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: ProviderProjectDetailsScreen._textGrey,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),

          // 3 info tiles: DATE, START, DURATION
          Row(
            children: [
              Expanded(
                child: _buildSummaryInfoTile(
                  label: 'DATE',
                  value: dateStr,
                  bgColor: const Color(0xFFE0F2FE).withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryInfoTile(
                  label: 'START',
                  value: '08:30 AM',
                  bgColor: const Color(0xFFE0F2FE).withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryInfoTile(
                  label: 'DURATION',
                  value: '~5 Hours',
                  bgColor: const Color(0xFFFEF3C7).withValues(alpha: 0.7),
                  valueColor: const Color(0xFFB45309),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryInfoTile({
    required String label,
    required String value,
    required Color bgColor,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: ProviderProjectDetailsScreen._textGrey,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: valueColor ?? ProviderProjectDetailsScreen._darkNavy,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildClientAndLocationCard(ProviderProjectModel p) {
    final initials = p.clientName.trim().isNotEmpty
        ? p.clientName
              .trim()
              .split(RegExp(r'\s+'))
              .take(3)
              .map((w) => w[0].toUpperCase())
              .join()
        : 'ABC';
    final address = p.siteLocation.isNotEmpty
        ? p.siteLocation
        : '124 Victoria St, London, SW1E 5JL';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ProviderProjectDetailsScreen._cardBorderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFB45309),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.clientName,
                      key: const Key('provider_detail_client_name'),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: ProviderProjectDetailsScreen._darkNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Corporate Verified Client • ★ 4.9',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: ProviderProjectDetailsScreen._textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6F7F2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.phone_outlined,
                  color: ProviderProjectDetailsScreen._tealColor,
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: const Color(0xFFF1F5F9)),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F7F2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: ProviderProjectDetailsScreen._tealColor,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SERVICE ADDRESS',
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: ProviderProjectDetailsScreen._labelGrey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      address,
                      key: const Key('provider_detail_site_location'),
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ProviderProjectDetailsScreen._darkNavy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Open in Apple Maps >',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: ProviderProjectDetailsScreen._tealColor,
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

  Widget _buildDocumentsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ProviderProjectDetailsScreen._cardBorderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'REQUIRED DOCUMENTS & PROTOCOLS',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: ProviderProjectDetailsScreen._darkNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '2 Files',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: ProviderProjectDetailsScreen._tealColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildPdfRow(
            title: 'Site Safety Protocol.pdf',
            subtitle: '1.4 MB • Mandatory review',
            badgeColor: const Color(0xFFFFE4E6),
            badgeTextColor: const Color(0xFFE11D48),
          ),
          const SizedBox(height: 10),
          _buildPdfRow(
            title: 'Service Requirements.pdf',
            subtitle: '850 KB • Client scope specification',
            badgeColor: const Color(0xFFE0F2FE),
            badgeTextColor: const Color(0xFF0369A1),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfRow({
    required String title,
    required String subtitle,
    required Color badgeColor,
    required Color badgeTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'PDF',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: badgeTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ProviderProjectDetailsScreen._darkNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: ProviderProjectDetailsScreen._textGrey,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.download_rounded,
            size: 18,
            color: ProviderProjectDetailsScreen._textGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildPreInspectionPhotosCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ProviderProjectDetailsScreen._cardBorderColor,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        'SITE PRE-INSPECTION PHOTOS',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: ProviderProjectDetailsScreen._darkNavy,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '4',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: ProviderProjectDetailsScreen._darkNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Tap to view >',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: ProviderProjectDetailsScreen._tealColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(4, (index) {
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < 3 ? 8 : 0),
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.photo_library_outlined,
                      color: Color(0xFF64748B),
                      size: 22,
                    ),
                  ),
                ),
              );
            }),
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
          color: ProviderProjectDetailsScreen._cardBorderColor,
        ),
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
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildStartJobButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        key: const Key('provider_detail_btn_start_job'),
        onPressed: _handleStartJob,
        style: ElevatedButton.styleFrom(
          backgroundColor: ProviderProjectDetailsScreen._tealColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.play_arrow_rounded, size: 20, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              'Start Work',
              style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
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
          style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700),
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
