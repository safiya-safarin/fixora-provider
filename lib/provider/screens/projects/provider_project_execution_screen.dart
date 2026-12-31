import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgets/provider_bottom_nav_widget.dart';
import '../../widgets/amazon_promo_banner.dart';
import '../../models/provider_project_model.dart';
import 'provider_live_work_screen.dart';
import '../../repositories/provider_execution_repository.dart';

/// Screen 1 – Provider Project Overview / Start Work
/// Displays complete project details, overview cards, safety/service documents,
/// site photo, and action to launch the live work session.
class ProviderProjectExecutionScreen extends StatefulWidget {
  final String projectId;
  final ProviderProjectModel? preloadedProject;
  final IProviderExecutionRepository? repository;

  const ProviderProjectExecutionScreen({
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
  State<ProviderProjectExecutionScreen> createState() =>
      _ProviderProjectExecutionScreenState();
}

class _ProviderProjectExecutionScreenState
    extends State<ProviderProjectExecutionScreen> {
  late final IProviderExecutionRepository _repository;
  ProviderProjectModel? _project;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isStartingWork = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderExecutionRepository();
    if (widget.preloadedProject != null) {
      _project = widget.preloadedProject;
    } else {
      _loadProject();
    }
  }

  Future<void> _loadProject() async {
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
      final fetched = await _repository.getProject(widget.projectId);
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

  Future<void> _handleStartWork() async {
    if (_isStartingWork) return;

    if (widget.projectId.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cannot start work: Invalid project ID.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    // Provider session verification
    final prefs = await SharedPreferences.getInstance();
    final accountType = prefs.getString('account_type');
    if (accountType != null &&
        accountType.isNotEmpty &&
        accountType.toLowerCase() != 'provider') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unauthorized: Only Providers can start work.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    setState(() => _isStartingWork = true);

    try {
      final activeSession = await _repository.getActiveSession(widget.projectId);
      if (activeSession == null) {
        await _repository.startWork(widget.projectId);
      }

      if (mounted) {
        setState(() => _isStartingWork = false);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProviderLiveWorkScreen(
              projectId: widget.projectId,
              preloadedProject: _project,
              repository: _repository,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isStartingWork = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Unable to start work session: $e',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _openDocument(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Opening $title...',
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
        ),
        backgroundColor: ProviderProjectExecutionScreen._tealColor,
      ),
    );
  }

  void _previewSitePhotos() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Site Photos (4)',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ProviderProjectExecutionScreen._darkNavy,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFF1E293B),
                ),
                child: const Center(
                  child: Icon(
                    Icons.apartment_rounded,
                    color: Colors.white70,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Close',
                  style: GoogleFonts.poppins(
                    color: ProviderProjectExecutionScreen._tealColor,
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
      backgroundColor: ProviderProjectExecutionScreen._backgroundColor,
      appBar: _buildHeader(),
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: const ProviderBottomNavWidget(currentIndex: 2),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('provider_execution_btn_back'),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: ProviderProjectExecutionScreen._darkNavy,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'PROVIDER PORTAL',
                        style: GoogleFonts.poppins(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: ProviderProjectExecutionScreen._tealColor,
                        ),
                      ),
                      Text(
                        'Project Overview',
                        key: const Key('provider_execution_project_title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: ProviderProjectExecutionScreen._darkNavy,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF93C5FD)),
                  ),
                  child: Text(
                    _project?.status == ProviderProjectStatus.inProgress
                        ? 'IN PROGRESS'
                        : 'SCHEDULED',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D4ED8),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  key: const Key('provider_execution_btn_more'),
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: ProviderProjectExecutionScreen._bodyGrey,
                  ),
                  onPressed: () {},
                ),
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
          color: ProviderProjectExecutionScreen._tealColor,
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
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('provider_execution_btn_retry'),
                onPressed: _loadProject,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProviderProjectExecutionScreen._tealColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final p = _project;
    final clientName = p?.clientName.isNotEmpty == true
        ? p!.clientName
        : 'ABC Business Centre Ltd';
    final location = p?.siteLocation.isNotEmpty == true
        ? p!.siteLocation
        : '124 Victoria St, London, SW1E 5JL';
    final startDate = p?.formattedStartDate.isNotEmpty == true
        ? p!.formattedStartDate
        : '07 Aug 2026';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AmazonPromoBanner(),
          const SizedBox(height: 16),

          // 1. Project Overview Card
          _buildProjectOverviewCard(
            p?.title.isNotEmpty == true ? p!.title : 'Office Cleaning',
            p?.id ?? widget.projectId,
            clientName,
            location,
            startDate,
          ),

          const SizedBox(height: 16),

          // 2. Project Documents Card
          _buildProjectDocumentsCard(),

          const SizedBox(height: 16),

          // 3. Site Photo Card
          _buildSitePhotoCard(),

          const SizedBox(height: 24),

          // 4. Start Work Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('provider_execution_btn_start_work'),
              onPressed: _isStartingWork ? null : _handleStartWork,
              style: ElevatedButton.styleFrom(
                backgroundColor: ProviderProjectExecutionScreen._tealColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isStartingWork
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
                          Icons.play_arrow_rounded,
                          size: 22,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Start Work',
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

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildProjectOverviewCard(
    String projectTitle,
    String projectId,
    String clientName,
    String location,
    String startDate,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ProviderProjectExecutionScreen._borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROJECT OVERVIEW',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ProviderProjectExecutionScreen._labelGrey,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            projectTitle,
            key: const Key('provider_execution_project_name'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ProviderProjectExecutionScreen._darkNavy,
            ),
          ),
          Text(
            'ID: $projectId',
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: ProviderProjectExecutionScreen._labelGrey,
            ),
          ),
          const SizedBox(height: 14),

          // Client row
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ProviderProjectExecutionScreen._lightMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: ProviderProjectExecutionScreen._tealColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Client',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: ProviderProjectExecutionScreen._labelGrey,
                      ),
                    ),
                    Text(
                      clientName,
                      key: const Key('provider_execution_client_name'),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderProjectExecutionScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Location row
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: ProviderProjectExecutionScreen._lightMint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.location_on_outlined,
                  color: ProviderProjectExecutionScreen._tealColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Location',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: ProviderProjectExecutionScreen._labelGrey,
                      ),
                    ),
                    Text(
                      location,
                      key: const Key('provider_execution_location'),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ProviderProjectExecutionScreen._darkNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Date and Duration row
          Row(
            children: [
              // Date column
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: ProviderProjectExecutionScreen._lightMint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
                        color: ProviderProjectExecutionScreen._tealColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: ProviderProjectExecutionScreen._labelGrey,
                            ),
                          ),
                          Text(
                            startDate,
                            key: const Key('provider_execution_start_date'),
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ProviderProjectExecutionScreen._darkNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Duration column
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: ProviderProjectExecutionScreen._lightMint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.access_time_rounded,
                        color: ProviderProjectExecutionScreen._tealColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Duration',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: ProviderProjectExecutionScreen._labelGrey,
                            ),
                          ),
                          Text(
                            '~4 Hours',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: ProviderProjectExecutionScreen._darkNavy,
                            ),
                          ),
                        ],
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

  Widget _buildProjectDocumentsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ProviderProjectExecutionScreen._borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROJECT DOCUMENTS',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ProviderProjectExecutionScreen._labelGrey,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          _buildDocRow(
            key: const Key('provider_doc_safety_protocol'),
            title: 'Site Safety Protocol.pdf',
            onTap: () => _openDocument('Site Safety Protocol.pdf'),
          ),
          const Divider(height: 18),
          _buildDocRow(
            key: const Key('provider_doc_service_requirements'),
            title: 'Service Requirements.pdf',
            onTap: () => _openDocument('Service Requirements.pdf'),
          ),
        ],
      ),
    );
  }

  Widget _buildDocRow({
    required Key key,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.picture_as_pdf_rounded,
              color: Color(0xFFDC2626),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: ProviderProjectExecutionScreen._darkNavy,
              ),
            ),
          ),
          const Icon(
            Icons.download_rounded,
            size: 20,
            color: ProviderProjectExecutionScreen._bodyGrey,
          ),
        ],
      ),
    );
  }

  Widget _buildSitePhotoCard() {
    return GestureDetector(
      key: const Key('provider_site_photos_badge'),
      onTap: _previewSitePhotos,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: const Color(0xFF1E293B),
        ),
        child: Stack(
          children: [
            Center(
              child: Icon(
                Icons.apartment_rounded,
                color: Colors.white.withOpacity(0.25),
                size: 64,
              ),
            ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.1),
                    Colors.black.withOpacity(0.6),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.camera_alt_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '4 Site Photos',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
