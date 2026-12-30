import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../shared/api/api_exception.dart';
import '../../api/provider_api_service.dart';
import '../../widgets/provider_bottom_nav_widget.dart';

class ProviderReviewsScreen extends StatefulWidget {
  final ProviderApiService? apiService;

  const ProviderReviewsScreen({super.key, this.apiService});

  @override
  State<ProviderReviewsScreen> createState() => _ProviderReviewsScreenState();
}

class _ProviderReviewsScreenState extends State<ProviderReviewsScreen> {
  static const Color _bgColor = Color(0xFFFAF6F0);
  static const Color _teal = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _mutedSlate = Color(0xFF64748B);

  late final ProviderApiService _apiService;
  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _reviews = [];
  double _averageRating = 0.0;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? ProviderApiService();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final raw = await _apiService.getReviews();
      final parsed = _extractReviewsList(raw);
      double total = 0;
      for (final item in parsed) {
        total += _readRating(item);
      }
      final double serverAvg = _readServerAverage(raw);

      if (!mounted) return;
      setState(() {
        _reviews = parsed;
        _averageRating = serverAvg > 0
            ? serverAvg
            : (parsed.isEmpty ? 0.0 : total / parsed.length);
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load client reviews right now.';
      });
    }
  }

  List<Map<String, dynamic>> _extractReviewsList(dynamic raw) {
    List<dynamic> list = const [];
    if (raw is List) {
      list = raw;
    } else if (raw is Map) {
      final data = raw['data'];
      if (raw['reviews'] is List) {
        list = raw['reviews'] as List;
      } else if (data is List) {
        list = data;
      } else if (data is Map && data['reviews'] is List) {
        list = data['reviews'] as List;
      }
    }
    return list
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  double _readServerAverage(dynamic raw) {
    if (raw is Map) {
      final val = raw['averageRating'] ??
          raw['avgRating'] ??
          (raw['data'] is Map ? (raw['data'] as Map)['averageRating'] : null);
      if (val is num) return val.toDouble();
    }
    return 0.0;
  }

  double _readRating(Map<String, dynamic> review) {
    final val = review['rating'] ?? review['stars'] ?? 5;
    if (val is num) return val.toDouble().clamp(0.0, 5.0);
    return double.tryParse(val.toString())?.clamp(0.0, 5.0) ?? 5.0;
  }

  Future<void> _openReplyModal(Map<String, dynamic> review) async {
    final reviewId = (review['id'] ?? review['_id'] ?? '').toString();
    if (reviewId.isEmpty) return;

    final postedReply = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ReviewReplySheet(
        reviewerName: _reviewerName(review),
        onSend: (replyText) async {
          await _apiService.replyToReview(reviewId, replyText);
        },
      ),
    );

    if (postedReply != null && mounted) {
      setState(() {
        review['reply'] = postedReply;
      });
      await _loadReviews();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Reply posted successfully.',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: _teal,
          ),
        );
      }
    }
  }

  String _reviewerName(Map<String, dynamic> review) {
    return (review['clientName'] ??
            review['reviewerName'] ??
            review['customerName'] ??
            'Client')
        .toString();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'C';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      bottomNavigationBar: const ProviderBottomNavWidget(currentIndex: 4),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          InkWell(
            key: const Key('provider_reviews_back_button'),
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: _darkNavy,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Client Reviews',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: _darkNavy,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            key: const Key('provider_reviews_refresh_button'),
            onPressed: _loadReviews,
            icon: const Icon(Icons.refresh_rounded, color: _teal),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _teal),
      );
    }

    if (_errorMessage != null && _reviews.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.rate_review_outlined,
                size: 48,
                color: _mutedSlate,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 14, color: _mutedSlate),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('provider_reviews_retry_button'),
                style: ElevatedButton.styleFrom(backgroundColor: _teal),
                onPressed: _loadReviews,
                child: Text(
                  'Retry',
                  style: GoogleFonts.poppins(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: _teal,
      onRefresh: _loadReviews,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildSummaryCard(),
          const SizedBox(height: 16),
          if (_reviews.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.star_border_rounded,
                    size: 40,
                    color: _mutedSlate,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No client reviews yet',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _darkNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Completed project ratings and client feedback will appear here.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _mutedSlate,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._reviews.map(_buildReviewCard),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.star_rounded, color: _teal, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _averageRating > 0
                      ? _averageRating.toStringAsFixed(1)
                      : '—',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: _darkNavy,
                  ),
                ),
                Text(
                  '${_reviews.length} verified client ${_reviews.length == 1 ? 'review' : 'reviews'}',
                  style: GoogleFonts.poppins(fontSize: 13, color: _mutedSlate),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review) {
    final name = _reviewerName(review);
    final rating = _readRating(review);
    final comment = (review['comment'] ?? review['review'] ?? '').toString();
    final project =
        (review['projectTitle'] ?? review['serviceName'] ?? '').toString();
    final reply = (review['reply'] ?? review['providerReply'] ?? '').toString();
    final reviewId = (review['id'] ?? review['_id'] ?? '').toString();

    return Container(
      key: Key('provider_review_card_$reviewId'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFECFDF5),
                child: Text(
                  _initials(name),
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: _teal,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: _darkNavy,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (project.isNotEmpty)
                      Text(
                        project,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _mutedSlate,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFF59E0B),
                    size: 18,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    rating.toStringAsFixed(1),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: _darkNavy,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              comment,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: const Color(0xFF334155),
                height: 1.45,
              ),
            ),
          ],
          if (reply.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Reply',
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _teal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reply,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: _darkNavy,
                    ),
                  ),
                ],
              ),
            ),
          ] else if (reviewId.isNotEmpty) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: Key('provider_review_reply_btn_$reviewId'),
                onPressed: () => _openReplyModal(review),
                icon: const Icon(Icons.reply_rounded, size: 18, color: _teal),
                label: Text(
                  'Reply',
                  style: GoogleFonts.poppins(
                    color: _teal,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewReplySheet extends StatefulWidget {
  final String reviewerName;
  final Future<void> Function(String replyText) onSend;

  const _ReviewReplySheet({
    required this.reviewerName,
    required this.onSend,
  });

  @override
  State<_ReviewReplySheet> createState() => _ReviewReplySheetState();
}

class _ReviewReplySheetState extends State<_ReviewReplySheet> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  bool _isSending = false;
  String? _modalError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSending = true;
      _modalError = null;
    });
    final replyText = _controller.text.trim();
    try {
      await widget.onSend(replyText);
      if (mounted) Navigator.of(context).pop(replyText);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _isSending = false;
          _modalError = e.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isSending = false;
          _modalError = 'Unable to send reply.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reply to ${widget.reviewerName}',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('provider_review_reply_input'),
              controller: _controller,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Write a thoughtful response...',
                filled: true,
                fillColor: const Color(0xFFFAF6F0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter a reply'
                  : null,
            ),
            if (_modalError != null) ...[
              const SizedBox(height: 8),
              Text(
                _modalError!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFFE11D48),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                key: const Key('provider_review_reply_submit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isSending ? null : _submit,
                child: _isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Send Reply',
                        style: GoogleFonts.poppins(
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
  }
}
