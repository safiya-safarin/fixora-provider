import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/provider_rfq_models.dart';
import 'provider_confirm_availability_screen.dart';
import '../../repositories/provider_rfq_repository.dart';

/// Screen 2: Provider RFQ Details Screen (Screenshot 2)
/// Displays Project Information, Description, Site Photos, Requirements Checklist,
/// Attached Documents, and Bottom Action Bar (Decline / Accept RFQ).
class ProviderRfqDetailsScreen extends StatefulWidget {
  final String rfqId;
  final ProviderRfqModel? rfqModel;
  final IProviderRfqRepository? repository;

  const ProviderRfqDetailsScreen({
    super.key,
    required this.rfqId,
    this.rfqModel,
    this.repository,
  });

  @override
  State<ProviderRfqDetailsScreen> createState() =>
      _ProviderRfqDetailsScreenState();
}

class _ProviderRfqDetailsScreenState extends State<ProviderRfqDetailsScreen> {
  late final IProviderRfqRepository _repository;
  late ProviderRfqModel _rfq;
  bool _isLoading = false;
  String? _errorMessage;

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF0FAF8);
  static const Color _sectionLabelColor = Color(0xFF64748B);
  static const Color _borderColor = Color(0xFFE2E8F0);

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderRfqRepository();
    if (widget.rfqModel != null) {
      _rfq = widget.rfqModel!;
    } else {
      _loadDetails();
    }
  }

  Future<void> _loadDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final details = await _repository.getProviderRfqDetails(widget.rfqId);
      if (mounted) {
        setState(() {
          _rfq = details;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  void _showDeclineDialog() {
    final TextEditingController reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Decline RFQ',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: _darkNavy,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to decline this request? The client will be notified that you are unable to quote at this time.',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF475569),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const Key('provider_decline_reason_input'),
              controller: reasonController,
              style: GoogleFonts.poppins(fontSize: 13, color: _darkNavy),
              decoration: InputDecoration(
                hintText: 'Reason for declining (optional)',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFF94A3B8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _borderColor),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('provider_btn_dialog_cancel_decline'),
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: _sectionLabelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('provider_btn_dialog_confirm_decline'),
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await _processDecline(reasonController.text.trim());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Decline'),
          ),
        ],
      ),
    );
  }

  Future<void> _processDecline(String reason) async {
    try {
      await _repository.declineRfq(widget.rfqId,
          reason: reason.isNotEmpty ? reason : null);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('RFQ declined successfully.'),
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to decline RFQ: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _navigateToAccept() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderConfirmAvailabilityScreen(
          rfqId: _rfq.id,
          rfqModel: _rfq,
          repository: _repository,
        ),
      ),
    );
  }

  void _previewDocument(ProviderRfqAttachment doc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.picture_as_pdf_rounded,
                color: Color(0xFFEF4444), size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                doc.name,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _darkNavy,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Document: ${doc.name}',
              style: GoogleFonts.poppins(fontSize: 13, color: _darkNavy),
            ),
            const SizedBox(height: 4),
            Text(
              'File Size: ${doc.fileSize}',
              style: GoogleFonts.poppins(fontSize: 12, color: _sectionLabelColor),
            ),
            const SizedBox(height: 16),
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.description_rounded,
                        color: _sectionLabelColor, size: 36),
                    const SizedBox(height: 6),
                    Text(
                      'Preview Ready (${doc.fileType.toUpperCase()})',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: _sectionLabelColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: _tealColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _previewImage(String label, int index) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 220,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  size: 64,
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Site Photo #${index + 1}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _darkNavy,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: _backgroundColor,
        body: Center(
          child: CircularProgressIndicator(color: _tealColor),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: _backgroundColor,
        appBar: AppBar(
          title: const Text('RFQ Details'),
          backgroundColor: Colors.white,
          foregroundColor: _darkNavy,
        ),
        body: Center(
          child: Text(_errorMessage!),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // White Header with Back Button and Dark Title
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full-width photographic hero image
                    _buildHeroImage(),

                    // Floating Project Information Card
                    Transform.translate(
                      offset: const Offset(0, -48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: _buildProjectInfoCard(),
                      ),
                    ),

                    // Content sections
                    Transform.translate(
                      offset: const Offset(0, -30),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Project Description
                            _buildSectionHeader('PROJECT DESCRIPTION'),
                            const SizedBox(height: 8),
                            _buildDescriptionCard(),
                            const SizedBox(height: 20),

                            // Site Photos
                            _buildSitePhotosSection(),
                            const SizedBox(height: 20),

                            // Requirements Checklist
                            _buildRequirementsSection(),
                            const SizedBox(height: 20),

                            // Attached Documents
                            _buildAttachedDocumentsSection(),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Fixed Bottom Action Bar (Decline / Accept RFQ)
            _buildBottomActionBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              key: const Key('provider_rfq_details_back_button'),
              icon: const Icon(
                Icons.chevron_left_rounded,
                color: _darkNavy,
                size: 24,
              ),
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          const SizedBox(width: 14),
          Text(
            'Rqt Details',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    return SizedBox(
      height: 235,
      width: double.infinity,
      child: Image.asset(
        'assets/images/office_cleaning_hero.jpg',
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: const Color(0xFF0F766E),
          child: const Center(
            child: Icon(
              Icons.cleaning_services_rounded,
              color: Colors.white,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROJECT INFORMATION',
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: _sectionLabelColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _rfq.title,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
            ),
          ),
          const SizedBox(height: 18),

          // 3 Columns: VALUE | DURATION | LOCATION
          Row(
            children: [
              // Value
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'VALUE',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _rfq.formattedValue,
                      style: GoogleFonts.poppins(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: _tealColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Duration
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DURATION',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _rfq.duration,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _darkNavy,
                      ),
                    ),
                  ],
                ),
              ),

              // Location
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOCATION',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.apartment_rounded,
                          size: 16,
                          color: _darkNavy,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _rfq.location,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: _darkNavy,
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
            ],
          ),
          const Divider(height: 32, thickness: 1, color: Color(0xFFF1F5F9)),

          // Client Company
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Client Company',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: _sectionLabelColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _rfq.clientCompany,
                  textAlign: TextAlign.end,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _darkNavy,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: _sectionLabelColor,
      ),
    );
  }

  Widget _buildDescriptionCard() {
    final descText = _rfq.description.isNotEmpty
        ? _rfq.description
        : 'Deep cleaning of a 5-floor commercial office including lobby, meeting rooms, washrooms and common areas. High-standard finishing required for executive suites.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Text(
        descText,
        style: GoogleFonts.poppins(
          fontSize: 12.5,
          color: const Color(0xFF334155),
          height: 1.45,
        ),
      ),
    );
  }

  Widget _buildSitePhotosSection() {
    final photosCount = _rfq.sitePhotos.isNotEmpty ? _rfq.sitePhotos.length : 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSectionHeader('SITE PHOTOS'),
            Text(
              '$photosCount images',
              style: GoogleFonts.poppins(
                fontSize: 11,
                color: _sectionLabelColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 95,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: photosCount,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _previewImage('Site Photo', index),
                child: Container(
                  width: 145,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFCBD5E1),
                        const Color(0xFFE2E8F0),
                      ],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.image_outlined,
                        color: Colors.black.withOpacity(0.2),
                        size: 32,
                      ),
                      Positioned(
                        bottom: 6,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '#${index + 1}',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRequirementsSection() {
    final List<String> reqs = _rfq.requirements.isNotEmpty
        ? _rfq.requirements
        : [
            'Commercial Equipment',
            'Safety Certified Staff',
            'Insurance Required',
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('REQUIREMENTS CHECKLIST'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF1F5F9)),
          ),
          child: Column(
            children: reqs.map((req) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE6F7F5),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.radio_button_checked_rounded,
                          color: _tealColor,
                          size: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        req,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: _darkNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildAttachedDocumentsSection() {
    final List<ProviderRfqAttachment> docs = _rfq.attachments.isNotEmpty
        ? _rfq.attachments
        : const [
            ProviderRfqAttachment(name: 'FloorPlan.pdf', fileSize: '2.8 MB'),
            ProviderRfqAttachment(name: 'Scope.pdf', fileSize: '1.2 MB'),
            ProviderRfqAttachment(name: 'Contract.pdf', fileSize: '2.5 MB'),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('ATTACHED DOCUMENTS'),
        const SizedBox(height: 10),
        ...docs.map((doc) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Row(
              children: [
                // Red PDF icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFECEB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.description_rounded,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Name and size
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.name,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: _darkNavy,
                        ),
                      ),
                      Text(
                        doc.fileSize,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),

                // Magnifying glass preview action
                IconButton(
                  icon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF64748B),
                    size: 20,
                  ),
                  onPressed: () => _previewDocument(doc),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          // Decline Button
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const Key('provider_btn_rfq_decline'),
                onPressed: _showDeclineDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF1F5F9),
                  foregroundColor: const Color(0xFF334155),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Decline',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          // Accept RFQ Button
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                key: const Key('provider_btn_rfq_accept'),
                onPressed: _navigateToAccept,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _tealColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Accept RFQ',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


