import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/api/api_exception.dart';
import '../api/provider_api_service.dart';
import '../models/provider_job_item_model.dart';

abstract class IProviderJobsRepository {
  Future<List<ProviderJobItemModel>> getAvailableJobs({
    String? category,
    int page = 1,
    int limit = 20,
  });
  Future<ProviderJobItemModel?> getJobDetails(String jobId);
  Future<bool> confirmJobAvailability({
    required String jobId,
    required DateTime startDate,
    required String estimatedCompletion,
    String? notes,
  });
  Future<bool> declineJob(String jobId, {String? reason}) async => true;
}

class ProviderJobsRepository implements IProviderJobsRepository {
  static const String _jobsCacheKey = 'fixora_provider_available_jobs_cache_v1';
  static const String _confirmedJobsKey = 'fixora_provider_confirmed_jobs_v1';

  final SharedPreferences? prefs;
  final ProviderApiService _apiService;

  ProviderJobsRepository({
    this.prefs,
    ProviderApiService? apiService,
  }) : _apiService = apiService ?? ProviderApiService();

  Future<SharedPreferences> _getPrefs() async {
    return prefs ?? await SharedPreferences.getInstance();
  }

  @override
  Future<List<ProviderJobItemModel>> getAvailableJobs({
    String? category,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _apiService.getJobs(
        category: category,
        page: page,
        limit: limit,
      );
      final rawList = response is List
          ? response
          : (response is Map<String, dynamic> && response['data'] is List
              ? response['data'] as List
              : (response is Map<String, dynamic> && response['jobs'] is List
                  ? response['jobs'] as List
                  : null));
      if (rawList != null) {
        final apiJobs = rawList
            .whereType<Map<String, dynamic>>()
            .map(ProviderJobItemModel.fromJson)
            .toList();
        await _cacheJobs(apiJobs);
        return _filterJobsByCategory(apiJobs, category);
      }
    } on ApiException catch (e) {
      if (e.statusCode == 403) rethrow;
      // Fall back to local cache / seed when offline or endpoint unavailable
    } catch (_) {
      // Fall back to local cache / seed when offline or endpoint unavailable
    }

    final prefs = await _getPrefs();
    final cached = prefs.getString(_jobsCacheKey);

    List<ProviderJobItemModel> jobs;
    if (cached != null && cached.isNotEmpty) {
      try {
        final decoded = jsonDecode(cached) as List<dynamic>;
        jobs = decoded
            .map((e) => ProviderJobItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        jobs = _getSeedJobs();
      }
    } else {
      jobs = _getSeedJobs();
      await _cacheJobs(jobs);
    }

    return _filterJobsByCategory(jobs, category);
  }

  List<ProviderJobItemModel> _filterJobsByCategory(
    List<ProviderJobItemModel> jobs,
    String? category,
  ) {
    if (category != null &&
        category.isNotEmpty &&
        category.toLowerCase() != 'all') {
      return jobs
          .where((j) =>
              j.serviceCategory.toLowerCase() == category.toLowerCase() ||
              j.categoryTag.toLowerCase() == category.toLowerCase())
          .toList();
    }
    return jobs;
  }

  @override
  Future<ProviderJobItemModel?> getJobDetails(String jobId) async {
    try {
      final response = await _apiService.getJobDetails(jobId);
      if (response is Map<String, dynamic>) {
        final raw = response['data'] is Map<String, dynamic>
            ? response['data'] as Map<String, dynamic>
            : response;
        if (raw.isNotEmpty && (raw['id'] != null || raw['_id'] != null)) {
          return ProviderJobItemModel.fromJson(raw);
        }
      }
    } on ApiException catch (e) {
      if (e.statusCode == 403) rethrow;
    } catch (_) {}

    final jobs = await getAvailableJobs();
    try {
      return jobs.firstWhere((j) => j.id == jobId);
    } catch (_) {
      // If not found in current list, check seed
      return _getSeedJobs().firstWhere(
        (j) => j.id == jobId,
        orElse: () => _getSeedJobs().first,
      );
    }
  }

  @override
  Future<bool> confirmJobAvailability({
    required String jobId,
    required DateTime startDate,
    required String estimatedCompletion,
    String? notes,
  }) async {
    try {
      await _apiService.acceptJob(jobId, {
        'startDate': startDate.toIso8601String(),
        'estimatedCompletion': estimatedCompletion,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      });
    } catch (_) {
      // Persist locally if offline
    }

    final prefs = await _getPrefs();
    final list = prefs.getStringList(_confirmedJobsKey) ?? [];
    list.add(jsonEncode({
      'jobId': jobId,
      'startDate': startDate.toIso8601String(),
      'estimatedCompletion': estimatedCompletion,
      'notes': notes ?? '',
      'timestamp': DateTime.now().toIso8601String(),
    }));
    await prefs.setStringList(_confirmedJobsKey, list);
    return true;
  }

  @override
  Future<bool> declineJob(String jobId, {String? reason}) async {
    try {
      await _apiService.declineJob(jobId, reason: reason);
    } on ApiException catch (e) {
      if (e.statusCode == 403) rethrow;
    } catch (_) {
      // Graceful fallback
    }
    return true;
  }

  Future<void> _cacheJobs(List<ProviderJobItemModel> jobs) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _jobsCacheKey,
      jsonEncode(jobs.map((e) => e.toJson()).toList()),
    );
  }

  List<ProviderJobItemModel> _getSeedJobs() {
    return [
      const ProviderJobItemModel(
        id: 'job_001',
        title: 'Expert Plumbing',
        categoryTag: 'Plumber',
        serviceCategory: 'Plumbing',
        rateText: '\$45 /visit',
        rating: 4.5,
        reviewsCount: 120,
        estimatedValue: 1200.0,
        currencySymbol: '£',
        clientName: 'Cavendish Court Management',
        clientInitials: 'CC',
        clientVerified: true,
        clientRating: 4.8,
        clientContractsCount: 15,
        durationText: '2 Days',
        durationSubtitle: 'Day shift',
        locationCity: 'London',
        locationDistrict: 'Richmond TW10',
        scheduleDateTimeText: '14 Aug 2026 • 09:00 BST',
        scheduleSubtitle: '2-Day Maintenance Window (Permit Granted)',
        scopeUpdatedText: 'Updated 2h ago',
        scopeDescription:
            'Comprehensive plumbing maintenance across multi-unit commercial restrooms. Pressure testing, valve replacements, and drainage check.',
        floorAreaText: '12,000 sq ft',
        recurrenceText: 'One-off',
        prerequisites: [
          JobPrerequisite(
            title: 'Commercial Plumbing Certification',
            subtitle: 'Valid city gas & water safety compliance',
          ),
          JobPrerequisite(
            title: 'Public Liability (£5M+)',
            subtitle: 'Active MasonBees verified policy',
          ),
        ],
        documents: [
          JobDocument(
            title: 'Plumbing_Riser_Schematic.pdf',
            sizeAndType: '3.2 MB • Schematic',
          ),
        ],
      ),
      const ProviderJobItemModel(
        id: 'job_002',
        title: 'Electrical Services',
        categoryTag: 'Electrician',
        serviceCategory: 'Electrician',
        rateText: '\$40 /day',
        rating: 4.9,
        reviewsCount: 210,
        estimatedValue: 1200.0,
        currencySymbol: '£',
        clientName: 'Tesco Metro Facilities',
        clientInitials: 'TM',
        clientVerified: true,
        clientRating: 4.9,
        clientContractsCount: 24,
        durationText: '3 Days',
        durationSubtitle: 'Morning shift',
        locationCity: 'London',
        locationDistrict: 'Richmond Hub',
        scheduleDateTimeText: '15 Aug 2026 • 08:30 BST',
        scheduleSubtitle: '3-Day Electrical Safety Audit',
        scopeUpdatedText: 'Updated 3h ago',
        scopeDescription:
            'Full electrical distribution board inspection, emergency lighting load test, and PAT testing across commercial store premises.',
        floorAreaText: '15,000 sq ft',
        recurrenceText: 'Quarterly',
        prerequisites: [
          JobPrerequisite(
            title: 'NICEIC / City & Guilds Certified',
            subtitle: 'Approved electrical contractor',
          ),
          JobPrerequisite(
            title: 'Public Liability (£5M+)',
            subtitle: 'Active MasonBees policy',
          ),
        ],
        documents: [
          JobDocument(
            title: 'Electrical_Distribution_Layout.pdf',
            sizeAndType: '5.1 MB • Schematic',
          ),
        ],
      ),
      const ProviderJobItemModel(
        id: 'job_003',
        title: 'Deep Home Cleaning',
        categoryTag: 'Cleaner',
        serviceCategory: 'Cleaning',
        rateText: '\$55 /session',
        rating: 4.5,
        reviewsCount: 120,
        estimatedValue: 1200.0,
        currencySymbol: '£',
        clientName: 'ABC Hotel Group & Suites',
        clientInitials: 'AH',
        clientVerified: true,
        clientRating: 4.9,
        clientContractsCount: 12,
        durationText: '5 Days',
        durationSubtitle: 'Night shift',
        locationCity: 'London',
        locationDistrict: 'E14 District',
        scheduleDateTimeText: '12 Aug 2026 • 20:00 BST',
        scheduleSubtitle: '5-Night Shift Window (Access Pass Ready)',
        scopeUpdatedText: 'Updated 1h ago',
        scopeDescription:
            'Deep cleaning of a comprehensive 5-floor commercial headquarters including executive atrium, 14 boardroom suites, sanitised washroom complexes, and open-plan team modules. High-standard finishing required for executive suites, glass partition buffering, and anti-static carpet extraction sanitization.',
        floorAreaText: '18,500 sq ft',
        recurrenceText: 'Bi-weekly',
        siteInspectionPhotos: [
          JobSitePhoto(
            label: 'Desk Hub',
            imageUrl: 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=400&q=80',
          ),
          JobSitePhoto(
            label: 'Boardroom',
            imageUrl: 'https://images.unsplash.com/photo-1517502884422-41eaead166d4?auto=format&fit=crop&w=400&q=80',
          ),
          JobSitePhoto(
            label: 'Restroom',
            imageUrl: 'https://images.unsplash.com/photo-1584622650111-993a426fbf0a?auto=format&fit=crop&w=400&q=80',
          ),
        ],
        prerequisites: [
          JobPrerequisite(
            title: 'Industrial Grade Vacuums',
            subtitle: 'HEPA dry & wet extraction',
          ),
          JobPrerequisite(
            title: 'Safety Certified Staff (COSHH)',
            subtitle: 'Chemical handling verified',
          ),
          JobPrerequisite(
            title: 'Public Liability (£5M+)',
            subtitle: 'Active MasonBees policy',
          ),
        ],
        documents: [
          JobDocument(
            title: 'FloorPlan_SanitaryZones.pdf',
            sizeAndType: '4.8 MB • Schematic',
          ),
        ],
      ),
      const ProviderJobItemModel(
        id: 'job_004',
        title: 'Furniture Painting',
        categoryTag: 'Painter',
        serviceCategory: 'Painting',
        rateText: '\$35 /day',
        rating: 4.7,
        reviewsCount: 165,
        estimatedValue: 1200.0,
        currencySymbol: '£',
        clientName: 'Mayfair Luxury Residences',
        clientInitials: 'ML',
        clientVerified: true,
        clientRating: 4.7,
        clientContractsCount: 8,
        durationText: '4 Days',
        durationSubtitle: 'Day shift',
        locationCity: 'London',
        locationDistrict: 'Mayfair W1',
        scheduleDateTimeText: '18 Aug 2026 • 10:00 BST',
        scheduleSubtitle: '4-Day Interior Finishing Window',
        scopeUpdatedText: 'Updated 4h ago',
        scopeDescription:
            'Bespoke finishing and lacquer painting for boardroom tables, luxury cabinetry, and reception partitions.',
        floorAreaText: '8,000 sq ft',
        recurrenceText: 'One-off',
        prerequisites: [
          JobPrerequisite(
            title: 'Low-VOC Certification',
            subtitle: 'Eco-friendly paint & sealant compliance',
          ),
          JobPrerequisite(
            title: 'Public Liability (£2M+)',
            subtitle: 'Active MasonBees verified policy',
          ),
        ],
        documents: [
          JobDocument(
            title: 'Wood_Finishes_SpecSheet.pdf',
            sizeAndType: '2.4 MB • Specification',
          ),
        ],
      ),
    ];
  }
}
