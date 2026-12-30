import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../shared/api/api_exception.dart';
import '../../../shared/utils/shared_preferences_helper.dart';
import '../../models/provider_job_item_model.dart';
import '../../repositories/provider_jobs_repository.dart';
import '../../widgets/amazon_promo_banner.dart';
import '../../widgets/provider_bottom_nav_widget.dart';
import 'provider_job_details_screen.dart';

/// Screen 1 — Jobs Listing Screen (image_45afe2.png)
/// Top Bar with circular back button and "Jobs" title.
/// Horizontally scrollable category filter chips (All, Plumbing, Cleaning, Electrician, Painter...).
/// Pastel-tinted job cards (BorderRadius.circular(24)) rotating through:
/// Mint #E6F7F2, Peach #FDF1E2, Soft Blue #EAF2FD, Blush #FCECE8.
class ProviderJobsScreen extends StatefulWidget {
  final IProviderJobsRepository? repository;
  final String? initialCategory;

  const ProviderJobsScreen({super.key, this.repository, this.initialCategory});

  @override
  State<ProviderJobsScreen> createState() => _ProviderJobsScreenState();
}

class _ProviderJobsScreenState extends State<ProviderJobsScreen> {
  late final IProviderJobsRepository _repository;
  String _selectedCategory = 'All';
  bool _isLoading = true;
  List<ProviderJobItemModel> _jobs = [];
  bool _isPendingApproval = false;
  String? _errorMessage;

  static const Color _canvasColor = Color(0xFFFAF6F0);
  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF1E293B);

  final List<String> _categories = [
    'All',
    'Plumbing',
    'Cleaning',
    'Electrician',
    'Painting',
  ];

  // Rotating pastel background card colors matching screenshot
  static const List<Color> _cardColors = [
    Color(0xFFE6F7F2), // Mint
    Color(0xFFFDF1E2), // Warm Peach
    Color(0xFFEAF2FD), // Soft Blue
    Color(0xFFFCECE8), // Blush
  ];

  static const List<Color> _tagColors = [
    Color(0xFFFFDBC8), // Plumber tag
    Color(0xFFFFDFD3), // Electrician tag
    Color(0xFFFFDFD3), // Cleaner tag
    Color(0xFFFFE0D6), // Painter tag
  ];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? ProviderJobsRepository();
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
    }
    _fetchJobs();
  }

  Future<void> _fetchJobs() async {
    if (widget.repository == null) {
      final token = await SharedPreferencesHelper.getToken();
      if (token == null || token.trim().isEmpty) {
        if (mounted) {
          setState(() {
            _jobs = [];
            _isLoading = false;
            _errorMessage = null;
          });
        }
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _isPendingApproval = false;
      _errorMessage = null;
    });

    try {
      final list = await _repository.getAvailableJobs(
        category: _selectedCategory == 'All' ? null : _selectedCategory,
      );
      if (mounted) {
        setState(() {
          _jobs = list;
          _isLoading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          if (e.statusCode == 403) {
            _isPendingApproval = true;
            _errorMessage =
                'Account pending approval. Available jobs will unlock once approved.';
          } else {
            _errorMessage = e.message;
          }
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

  void _onCategorySelected(String category) {
    if (_selectedCategory == category) return;
    setState(() {
      _selectedCategory = category;
    });
    _fetchJobs();
  }

  void _navigateToDetails(ProviderJobItemModel job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderJobDetailsScreen(
          jobId: job.id,
          jobModel: job,
          repository: _repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _canvasColor,
      bottomNavigationBar: ProviderBottomNavWidget(
        currentIndex: 1, // Jobs tab highlighted
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Container(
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
                    child: IconButton(
                      key: const Key('provider_jobs_back_button'),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: _darkNavy,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Jobs',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _darkNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Filter Chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => _onCategorySelected(cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? _tealColor : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: AmazonPromoBanner(),
            ),
            const SizedBox(height: 14),

            // Job Cards List or Empty State
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: _tealColor),
                    )
                  : _errorMessage != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isPendingApproval) ...[
                              const Icon(
                                Icons.hourglass_top_rounded,
                                size: 40,
                                color: _tealColor,
                              ),
                              const SizedBox(height: 12),
                            ],
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _jobs.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _fetchJobs,
                      color: _tealColor,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: _jobs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final job = _jobs[index];
                          final cardBg =
                              _cardColors[index % _cardColors.length];
                          final tagBg = _tagColors[index % _tagColors.length];
                          return _buildJobCard(
                            job: job,
                            backgroundColor: cardBg,
                            tagColor: tagBg,
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.work_outline_rounded,
              color: Color(0xFF94A3B8),
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No jobs available',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: _darkNavy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'There are currently no active requests in this category.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard({
    required ProviderJobItemModel job,
    required Color backgroundColor,
    required Color tagColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.6),
          width: 1.5,
        ),
        boxShadow: [
          // Ambient soft spread
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
          // Directional bottom elevation shadow matching reference
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Avatar + Title/Sub + Category Tag
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with verified badge
              Stack(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Center(
                      child: Text(
                        job.clientInitials,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _tealColor,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: _darkNavy,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Title, Rate, Rating
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _darkNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      job.rateText,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _darkNavy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFF59E0B),
                          size: 15,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          job.rating.toStringAsFixed(1),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: _darkNavy,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '(${job.reviewsCount} reviews)',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: const Color(0xFF64748B),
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

              // Category Tag
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: tagColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  job.categoryTag,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF9A3412),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // EST. VALUE Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'EST. VALUE',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: const Color(0xFF64748B),
                ),
              ),
              Text(
                job.formattedEstValue,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _darkNavy,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // CTA: Book Now Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => _navigateToDetails(job),
              style: ElevatedButton.styleFrom(
                backgroundColor: _tealColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Book Now',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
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
    );
  }
}
