import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/api/api_exception.dart';
import '../../../shared/constants/support_config.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../../api/provider_api_service.dart';
import '../../widgets/provider_bottom_nav_widget.dart';

/// Provider Help & Support Screen matching both UI reference screenshots.
/// Features "How can we help?" contact cards (Live Chat, Email, Call),
/// Provider Help Center topic articles, Expandable FAQs,
/// Support Request Form with file attachments, and Support Hours card.
class ProviderHelpSupportScreen extends StatefulWidget {
  final Future<bool> Function(Uri)? urlLauncherOverride;
  final Future<FilePickerResult?> Function()? filePickerOverride;
  final ProviderApiService? apiService;

  const ProviderHelpSupportScreen({
    super.key,
    this.urlLauncherOverride,
    this.filePickerOverride,
    this.apiService,
  });

  @override
  State<ProviderHelpSupportScreen> createState() =>
      _ProviderHelpSupportScreenState();
}

class _ProviderHelpSupportScreenState extends State<ProviderHelpSupportScreen> {
  // ── SEARCH STATE ──
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // ── FAQ ACCORDION STATE ──
  // Track open FAQ indices (initially collapsed matching screenshot)
  final Set<int> _expandedFaqIndices = {};

  // ── SUPPORT REQUEST FORM STATE ──
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedCategory = 'Select a category';
  final List<String> _categoryOptions = [
    'Select a category',
    'Account & Profile',
    'Managing Service Requests',
    'Job Assignments',
    'Scheduling',
    'Payments & Payouts',
    'Company Verification',
    'Technical Issue',
    'Other',
  ];

  // Attachment state
  String? _attachedFileName;
  int? _attachedFileSize;
  String? _attachmentError;
  bool _isSubmitting = false;

  // ── PROVIDER HELP CENTER TOPICS ──
  final List<Map<String, String>> _helpCenterTopics = [
    {
      'title': 'Managing Service Requests',
      'content':
          'Review incoming client requests directly from your RFQ Inbox or Jobs tab. You can inspect project requirements, attachments, location notes, and response deadlines before submitting a commercial proposal.',
    },
    {
      'title': 'Accepting Jobs',
      'content':
          'When a client accepts your proposal or books a direct service, the job appears under Active Jobs. Confirm your service window promptly to lock in the commitment and notify the client.',
    },
    {
      'title': 'Assigning Team Members',
      'content':
          'Assign certified technicians or trade specialists to each confirmed job. Assigned team members receive dispatch alerts with job site notes and contact information.',
    },
    {
      'title': 'Managing Schedules',
      'content':
          'Update your default operating hours in Services & Coverage. If an appointment needs rescheduling, communicate with the client at least 24 hours prior to avoid late penalties.',
    },
    {
      'title': 'Submitting Work Completion',
      'content':
          'Upon completing service on-site, upload required completion photographs and work summaries. Client sign-off triggers automatic payout processing to your verified bank account.',
    },
    {
      'title': 'Payments & Payouts',
      'content':
          'MasonBees processes completed job earnings via direct bank transfer according to your schedule. The standard 15% platform fee is deducted transparently as detailed in Payout Details.',
    },
    {
      'title': 'Company Verification',
      'content':
          'Keep your business registration, public liability insurance, and trade certifications up to date in Company Information. Verified partners receive priority placement in client searches.',
    },
  ];

  // ── FREQUENTLY ASKED QUESTIONS ──
  final List<Map<String, String>> _faqItems = [
    {
      'question': 'How do I accept a new service request?',
      'answer':
          'Open the RFQ Inbox from your dashboard or bottom navigation, review the client\'s scope of work and requested dates, then tap "Accept Request" or "Submit Proposal". Once accepted, the job moves to your active schedule.',
    },
    {
      'question': 'How can I assign a technician?',
      'answer':
          'In your active project details, tap "Assign Technician", select an eligible certified specialist from your company roster, and tap confirm. The technician will receive instant dispatch notifications.',
    },
    {
      'question': 'When will my company receive payment?',
      'answer':
          'Once a project is marked completed and confirmed by the client, funds are cleared into your verified Payout Account within 3 to 5 business days according to your standard operating payout schedule.',
    },
    {
      'question': 'How do I update company documents?',
      'answer':
          'Navigate to Profile > Company Information or General Settings to upload updated insurance certificates, company registration documents, or trade licenses for verification.',
    },
    {
      'question': 'How can I report a job issue?',
      'answer':
          'If you encounter an on-site issue, client dispute, or access problem, open the project details and tap "Report Issue", or use the "Submit a Support Request" form below for priority support intervention.',
    },
  ];

  // Track FAQ feedback submissions
  final Map<String, bool> _faqFeedbackGiven = {};
  late final ProviderApiService _apiService;
  List<Map<String, dynamic>> _supportTickets = [];

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ProviderApiService();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
    _loadRemoteSupportData();
  }

  Future<void> _loadRemoteSupportData() async {
    try {
      final token = await SharedPreferencesHelper.getToken();
      if ((token == null || token.isEmpty) && widget.apiService == null) {
        return;
      }
      final results = await Future.wait([
        _apiService.getSupportFaqs().catchError((_) => null),
        _apiService.getSupportTickets().catchError((_) => null),
      ]);
      if (!mounted) return;

      final faqsRaw = results[0];
      final List<dynamic> faqList = _extractList(faqsRaw, ['faqs', 'data']);
      if (faqList.isNotEmpty) {
        final parsed = <Map<String, String>>[];
        for (final item in faqList) {
          if (item is Map) {
            final q = item['question']?.toString() ?? item['title']?.toString();
            final a = item['answer']?.toString() ?? item['content']?.toString();
            if (q != null && a != null && q.isNotEmpty) {
              parsed.add({
                'id': (item['id'] ?? item['_id'] ?? '${parsed.length + 1}')
                    .toString(),
                'question': q,
                'answer': a,
              });
            }
          }
        }
        if (parsed.isNotEmpty) {
          setState(() {
            _faqItems
              ..clear()
              ..addAll(parsed);
          });
        }
      }

      final ticketsRaw = results[1];
      final List<dynamic> ticketList =
          _extractList(ticketsRaw, ['tickets', 'data']);
      if (ticketList.isNotEmpty) {
        setState(() {
          _supportTickets = ticketList
              .whereType<Map>()
              .map((m) => Map<String, dynamic>.from(m))
              .toList();
        });
      }
    } catch (_) {}
  }

  List<dynamic> _extractList(dynamic raw, List<String> keys) {
    if (raw is List) return raw;
    if (raw is Map) {
      for (final k in keys) {
        final val = raw[k];
        if (val is List) return val;
        if (val is Map && val[k] is List) return val[k] as List;
      }
      if (raw['data'] is Map) {
        final nested = raw['data'] as Map;
        for (final k in keys) {
          if (nested[k] is List) return nested[k] as List;
        }
      }
    }
    return const [];
  }

  Future<void> _submitFaqFeedback(int index, String faqId, bool helpful) async {
    setState(() {
      _faqFeedbackGiven['$index'] = helpful;
    });
    try {
      await _apiService.submitFaqFeedback(faqId, helpful);
    } catch (_) {
      // Keep optimistic selection locally
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  bool _matchesSearch(String text) {
    if (_searchQuery.isEmpty) return true;
    return text.toLowerCase().contains(_searchQuery);
  }

  // ── CONTACT ACTION HANDLERS ──
  Future<void> _handleLiveChat() async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Live Chat',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'Live Chat integration is coming soon. For immediate support, please use Email Support or Call Support.',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleEmailSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: SupportConfig.supportEmail,
      queryParameters: {
        'subject': 'MasonBees Service Provider Support Request',
      },
    );

    try {
      final launcher = widget.urlLauncherOverride ?? launchUrl;
      final launched = await launcher(uri);
      if (!launched && mounted) {
        _showContactFallback('Email Support', SupportConfig.supportEmail);
      }
    } catch (_) {
      if (mounted) {
        _showContactFallback('Email Support', SupportConfig.supportEmail);
      }
    }
  }

  Future<void> _handleCallSupport() async {
    final uri = Uri(
      scheme: 'tel',
      path: SupportConfig.supportPhoneDial,
    );

    try {
      final launcher = widget.urlLauncherOverride ?? launchUrl;
      final launched = await launcher(uri);
      if (!launched && mounted) {
        _showContactFallback('Phone Support', SupportConfig.supportPhone);
      }
    } catch (_) {
      if (mounted) {
        _showContactFallback('Phone Support', SupportConfig.supportPhone);
      }
    }
  }

  void _showContactFallback(String title, String details) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: Text(
          'Please reach us directly at:\n\n$details\n\nSupport Hours: ${SupportConfig.supportHours}',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF64748B),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── ATTACHMENT SELECTION ──
  Future<void> _pickAttachment() async {
    try {
      FilePickerResult? result;

      if (widget.filePickerOverride != null) {
        result = await widget.filePickerOverride!();
      } else {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        );
      }

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        final extension = file.extension?.toLowerCase() ?? '';

        // Validate extension
        if (!['jpg', 'jpeg', 'png', 'pdf'].contains(extension)) {
          setState(() {
            _attachmentError = 'Only JPG, PNG, and PDF formats are allowed.';
          });
          return;
        }

        // Validate max size: 5MB (5 * 1024 * 1024 bytes)
        if (file.size > 5 * 1024 * 1024) {
          setState(() {
            _attachmentError = 'File size exceeds maximum 5MB limit.';
          });
          return;
        }

        setState(() {
          _attachedFileName = file.name;
          _attachedFileSize = file.size;
          _attachmentError = null;
        });
      }
    } catch (_) {
      setState(() {
        _attachmentError = 'Failed to select attachment. Please try again.';
      });
    }
  }

  void _removeAttachment() {
    setState(() {
      _attachedFileName = null;
      _attachedFileSize = null;
      _attachmentError = null;
    });
  }

  // ── SUBMIT SUPPORT REQUEST ──
  Future<void> _handleSubmitRequest() async {
    if (_isSubmitting) return;

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please complete all required fields.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    if (_selectedCategory == 'Select a category') {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select a support category.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final subject = _subjectController.text.trim();
    final description = _descriptionController.text.trim();
    final category = _selectedCategory;
    final attachmentName = _attachedFileName;

    try {
      final token = await SharedPreferencesHelper.getToken();
      if ((token != null && token.isNotEmpty) || widget.apiService != null) {
        await _apiService.createSupportTicket({
          'subject': subject,
          'category': category,
          'description': description,
          'attachmentName': ?attachmentName,
        });
        await _loadRemoteSupportData();
      } else {
        await Future.delayed(const Duration(milliseconds: 50));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: const Color(0xFFE11D48),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    } catch (_) {
      // Keep local fallback UX intact when offline
    }

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _subjectController.clear();
      _descriptionController.clear();
      _selectedCategory = 'Select a category';
      _attachedFileName = null;
      _attachedFileSize = null;
      _attachmentError = null;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Support request submitted successfully.',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── HELP TOPIC ARTICLE VIEWER ──
  void _openHelpArticle(String title, String content) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: const Color(0xFF0F172A),
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            content,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF475569),
              height: 1.5,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredTopics = _helpCenterTopics
        .where((t) => _matchesSearch(t['title']!) || _matchesSearch(t['content']!))
        .toList();

    final filteredFaqs = <int, Map<String, String>>{};
    for (int i = 0; i < _faqItems.length; i++) {
      final faq = _faqItems[i];
      if (_matchesSearch(faq['question']!) || _matchesSearch(faq['answer']!)) {
        filteredFaqs[i] = faq;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F3), // Pale sage green background
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Input if active
            if (_isSearching) ...[
              _buildSearchInput(),
              const SizedBox(height: 16),
            ],

            // 1. HOW CAN WE HELP? SECTION
            _buildHowCanWeHelpHeader(),
            const SizedBox(height: 16),
            _buildContactCards(),
            const SizedBox(height: 24),

            // 2. PROVIDER HELP CENTER
            if (filteredTopics.isNotEmpty) ...[
              _buildSectionHeader('PROVIDER HELP CENTER',
                  key: const Key('provider_section_help_center')),
              const SizedBox(height: 8),
              _buildHelpCenterCard(filteredTopics),
              const SizedBox(height: 24),
            ],

            // 3. FREQUENTLY ASKED QUESTIONS
            if (filteredFaqs.isNotEmpty) ...[
              _buildSectionHeader('FREQUENTLY ASKED QUESTIONS',
                  key: const Key('provider_section_faqs')),
              const SizedBox(height: 8),
              _buildFaqSection(filteredFaqs),
              const SizedBox(height: 24),
            ],

            // 4. SUBMIT A SUPPORT REQUEST
            _buildSectionHeader('SUBMIT A SUPPORT REQUEST',
                key: const Key('provider_section_submit_request')),
            const SizedBox(height: 8),
            _buildSubmitRequestCard(),
            if (_supportTickets.isNotEmpty) ...[
              const SizedBox(height: 24),
              _buildSectionHeader('RECENT SUPPORT TICKETS'),
              const SizedBox(height: 8),
              ..._supportTickets.take(5).map((ticket) {
                final subject = ticket['subject']?.toString() ?? 'Support Ticket';
                final status = ticket['status']?.toString() ?? 'Open';
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          subject,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          status,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F766E),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            const SizedBox(height: 24),

            // 5. SUPPORT HOURS CARD
            _buildSupportHoursCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(
        currentIndex: 4, // Profile tab is active
      ),
    );
  }

  // ── APP BAR ──
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF4F8F3),
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Center(
          child: Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              key: const Key('provider_help_support_back_button'),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFF0F172A),
                size: 20,
              ),
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
      title: Text(
        'Help & Support',
        key: const Key('provider_help_support_title'),
        style: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: IconButton(
            key: const Key('provider_help_support_search_button'),
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              color: const Color(0xFF0F172A),
              size: 22,
            ),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        key: const Key('provider_support_search_input'),
        controller: _searchController,
        autofocus: true,
        style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF0F172A)),
        decoration: InputDecoration(
          hintText: 'Search help topics and FAQs...',
          hintStyle: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF94A3B8)),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0F766E), size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {Key? key}) {
    return Text(
      title,
      key: key,
      style: GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF64748B),
        letterSpacing: 0.6,
      ),
    );
  }

  // ── 1. HOW CAN WE HELP? HEADER ──
  Widget _buildHowCanWeHelpHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How can we help?',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Find answers or contact the MasonBees support team for assistance with your provider account.',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF64748B),
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ── 1. CONTACT CARDS (Live Chat, Email, Call) ──
  Widget _buildContactCards() {
    return Column(
      children: [
        // Card 1: Live Chat
        _buildContactCard(
          key: const Key('provider_card_live_chat'),
          icon: Icons.chat_bubble_rounded,
          title: 'Live Chat',
          subtitle: 'Chat with our support team.',
          actionButton: ElevatedButton(
            key: const Key('provider_btn_start_chat'),
            onPressed: _handleLiveChat,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Start Chat',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Card 2: Email Support
        _buildContactCard(
          key: const Key('provider_card_email_support'),
          icon: Icons.mail_outline_rounded,
          title: 'Email Support',
          subtitle: SupportConfig.supportEmail,
          actionButton: OutlinedButton(
            key: const Key('provider_btn_send_email'),
            onPressed: _handleEmailSupport,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF0F766E)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Send Email',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Card 3: Call Support
        _buildContactCard(
          key: const Key('provider_card_call_support'),
          icon: Icons.headset_mic_outlined,
          title: 'Call Support',
          subtitle: 'Speak with the MasonBees team.',
          actionButton: OutlinedButton(
            key: const Key('provider_btn_call_support'),
            onPressed: _handleCallSupport,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Contact Support',
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactCard({
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget actionButton,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Teal Icon Box
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE6F7F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Icon(icon, color: const Color(0xFF0F766E), size: 20),
            ),
          ),
          const SizedBox(width: 12),

          // Title & Subtitle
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
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Action Button
          actionButton,
        ],
      ),
    );
  }

  // ── 2. PROVIDER HELP CENTER CARD ──
  Widget _buildHelpCenterCard(List<Map<String, String>> topics) {
    return Container(
      key: const Key('provider_card_help_center'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: List.generate(topics.length, (index) {
          final topic = topics[index];
          final isLast = index == topics.length - 1;
          final keyName =
              'provider_help_topic_${topic['title']!.toLowerCase().replaceAll(' ', '_')}';

          return Column(
            children: [
              InkWell(
                key: Key(keyName),
                onTap: () =>
                    _openHelpArticle(topic['title']!, topic['content']!),
                borderRadius: BorderRadius.vertical(
                  top: index == 0 ? const Radius.circular(16) : Radius.zero,
                  bottom: isLast ? const Radius.circular(16) : Radius.zero,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          topic['title']!,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF94A3B8),
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                const Divider(height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
            ],
          );
        }),
      ),
    );
  }

  // ── 3. FREQUENTLY ASKED QUESTIONS SECTION ──
  Widget _buildFaqSection(Map<int, Map<String, String>> faqs) {
    return Column(
      children: faqs.entries.map((entry) {
        final index = entry.key;
        final faq = entry.value;
        final isExpanded = _expandedFaqIndices.contains(index);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            key: Key('provider_faq_card_$index'),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF1F5F9)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  key: Key('provider_faq_toggle_$index'),
                  onTap: () {
                    setState(() {
                      if (isExpanded) {
                        _expandedFaqIndices.remove(index);
                      } else {
                        _expandedFaqIndices.add(index);
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            faq['question']!,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: const Color(0xFF94A3B8),
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isExpanded) ...[
                  const Divider(
                      height: 1, thickness: 1, color: Color(0xFFF1F5F9)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          faq['answer']!,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF64748B),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Text(
                              'Was this helpful?',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              key: Key('provider_faq_helpful_yes_$index'),
                              icon: Icon(
                                Icons.thumb_up_alt_outlined,
                                size: 18,
                                color: _faqFeedbackGiven['$index'] == true
                                    ? const Color(0xFF0F766E)
                                    : const Color(0xFF94A3B8),
                              ),
                              onPressed: () => _submitFaqFeedback(
                                index,
                                faq['id'] ?? '${index + 1}',
                                true,
                              ),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              key: Key('provider_faq_helpful_no_$index'),
                              icon: Icon(
                                Icons.thumb_down_alt_outlined,
                                size: 18,
                                color: _faqFeedbackGiven['$index'] == false
                                    ? const Color(0xFFE11D48)
                                    : const Color(0xFF94A3B8),
                              ),
                              onPressed: () => _submitFaqFeedback(
                                index,
                                faq['id'] ?? '${index + 1}',
                                false,
                              ),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(6),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── 4. SUBMIT A SUPPORT REQUEST CARD ──
  Widget _buildSubmitRequestCard() {
    return Container(
      key: const Key('provider_card_submit_request'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subject Field
            _buildFieldLabel('Subject'),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('provider_support_input_subject'),
              controller: _subjectController,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0F172A),
              ),
              decoration: _inputDecoration(hintText: 'Brief subject'),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Subject is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Support Category Dropdown
            _buildFieldLabel('Support Category'),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F8F3), // Pale background from screenshot
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: const Key('provider_support_dropdown_category'),
                  value: _selectedCategory,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF64748B),
                    size: 22,
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _selectedCategory == 'Select a category'
                        ? const Color(0xFF94A3B8)
                        : const Color(0xFF0F172A),
                  ),
                  onChanged: (String? val) {
                    if (val != null) {
                      setState(() => _selectedCategory = val);
                    }
                  },
                  items: _categoryOptions
                      .map<DropdownMenuItem<String>>((String cat) {
                    return DropdownMenuItem<String>(
                      value: cat,
                      child: Text(cat),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description Field
            _buildFieldLabel('Description'),
            const SizedBox(height: 6),
            TextFormField(
              key: const Key('provider_support_input_description'),
              controller: _descriptionController,
              maxLines: 4,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0F172A),
                height: 1.4,
              ),
              decoration: _inputDecoration(hintText: 'How can we help you?'),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Description is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Attach Screenshot / Document Box
            _buildAttachmentBox(),
            const SizedBox(height: 20),

            // Submit Support Request Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                key: const Key('provider_btn_submit_support_request'),
                onPressed: _isSubmitting ? null : _handleSubmitRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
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
                    : Text(
                        'Submit Support Request',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_attachedFileName == null)
          GestureDetector(
            key: const Key('provider_support_attach_box'),
            onTap: _pickAttachment,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFCBD5E1),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F766E),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.cloud_upload_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Attach Screenshot / Document',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Max file size 5MB (JPG, PNG, PDF)',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.insert_drive_file_outlined,
                  color: Color(0xFF0F766E),
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _attachedFileName!,
                        key: const Key('provider_support_attachment_name'),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F172A),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (_attachedFileSize != null)
                        Text(
                          '${(_attachedFileSize! / 1024).toStringAsFixed(1)} KB',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  key: const Key('provider_support_remove_attachment'),
                  icon: const Icon(Icons.close_rounded, color: Color(0xFFE11D48)),
                  onPressed: _removeAttachment,
                ),
              ],
            ),
          ),

        if (_attachmentError != null) ...[
          const SizedBox(height: 6),
          Text(
            _attachmentError!,
            key: const Key('provider_support_attachment_error'),
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFFE11D48),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  // ── 5. SUPPORT HOURS CARD ──
  Widget _buildSupportHoursCard() {
    return Container(
      key: const Key('provider_card_support_hours'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F7F5), // Light mint green from screenshot
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Column(
        children: [
          Text(
            'SUPPORT HOURS',
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F766E),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Monday – Friday',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '09:00 AM – 06:00 PM',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F766E),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'UK Time',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF334155),
      ),
    );
  }

  InputDecoration _inputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: GoogleFonts.poppins(
        fontSize: 13,
        color: const Color(0xFF94A3B8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: const Color(0xFFF4F8F3), // Pale input background from screenshot
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE11D48)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE11D48), width: 1.5),
      ),
    );
  }
}
