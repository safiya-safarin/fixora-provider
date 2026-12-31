import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fixora_provider/provider/api/provider_api_service.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/models/provider_rfq_models.dart';
import 'package:fixora_provider/provider/repositories/provider_earnings_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_execution_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_jobs_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_profile_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_project_repository.dart';
import 'package:fixora_provider/provider/repositories/provider_rfq_repository.dart';
import 'package:fixora_provider/provider/services/provider_project_preview_data.dart';
import 'package:fixora_provider/provider/services/provider_rfq_preview_data.dart';
import 'package:fixora_provider/shared/api/api_client.dart';
import 'package:fixora_provider/shared/api/api_exception.dart';
import 'package:fixora_provider/shared/constants/api_list.dart';

class RecordingApiClient implements ApiClient {
  final List<String> getPaths = [];
  final List<String> postPaths = [];
  final List<String> patchPaths = [];
  final Map<String, dynamic> getResponses;
  final Set<String> notFoundPaths;
  final Set<String> forbiddenPaths;

  RecordingApiClient({
    Map<String, dynamic>? getResponses,
    Set<String>? notFoundPaths,
    Set<String>? forbiddenPaths,
  })  : getResponses = getResponses ?? {},
        notFoundPaths = notFoundPaths ?? {},
        forbiddenPaths = forbiddenPaths ?? {};

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool returnFullResponse = false,
    dynamic options,
  }) async {
    getPaths.add(path);
    if (forbiddenPaths.contains(path)) {
      throw ApiException('Account pending approval', 403);
    }
    if (notFoundPaths.contains(path)) {
      throw ApiException('Not Found', 404);
    }
    if (getResponses.containsKey(path)) {
      return getResponses[path];
    }
    return {'success': true, 'data': []};
  }

  @override
  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool returnFullResponse = false,
    dynamic onSendProgress,
    dynamic options,
  }) async {
    postPaths.add(path);
    if (notFoundPaths.contains(path)) {
      throw ApiException('Not Found', 404);
    }
    return {
      'success': true,
      'data': {
        'projectId': 'PROJ-1',
        'projectName': 'Office Cleaning',
        'clientName': 'ABC Corp',
        'startDate': '15 Aug 2026',
        'estimatedCompletion': '5 Days',
      },
    };
  }

  @override
  Future<dynamic> put(
    String path, {
    dynamic data,
    bool returnFullResponse = false,
  }) async {
    postPaths.add('PUT:$path');
    return {'success': true, 'data': data ?? {}};
  }

  @override
  Future<dynamic> patch(String path, {dynamic data}) async {
    patchPaths.add(path);
    if (notFoundPaths.contains(path)) {
      throw ApiException('Not Found', 404);
    }
    return {'success': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ProviderProjectRepository.clearSession();
    ProviderExecutionRepository.clearSession();
    ProviderRfqRepository.clearSession();
    ProviderProjectPreviewData.isPreviewEnabled = false;
    ProviderRfqPreviewData.isPreviewEnabled = false;
  });

  tearDown(() {
    ProviderProjectRepository.clearSession();
    ProviderExecutionRepository.clearSession();
    ProviderRfqRepository.clearSession();
    ProviderProjectPreviewData.isPreviewEnabled = true;
    ProviderRfqPreviewData.isPreviewEnabled = true;
  });

  group('Provider Backend API Contract & 403/404 handling tests', () {
    test('getDashboard uses /api/provider/dashboard', () async {
      final client = RecordingApiClient(
        getResponses: {
          ApiList.providerDashboardApi: {
            'success': true,
            'data': {
              'companyName': 'VersalAxis Ltd',
              'city': 'London',
              'unreadNotificationsCount': 4,
            }
          },
        },
      );
      final api = ProviderApiService(client: client);

      final res = await api.getDashboard() as Map<String, dynamic>;
      expect(client.getPaths, [ApiList.providerDashboardApi]);
      expect(res['data']['companyName'], 'VersalAxis Ltd');
      expect(res['data']['unreadNotificationsCount'], 4);
    });

    test('getJobs, getJobDetails, acceptJob & declineJob use /api/provider/jobs endpoints',
        () async {
      final client = RecordingApiClient(
        getResponses: {
          ApiList.providerJobsApi: {
            'success': true,
            'data': [
              {'id': 'job-1', 'title': 'Pipe Repair'}
            ],
          },
          ApiList.providerJobDetailsApi('job-1'): {
            'success': true,
            'data': {'id': 'job-1', 'title': 'Pipe Repair'}
          },
        },
      );
      final api = ProviderApiService(client: client);

      final jobs = await api.getJobs();
      final detail = await api.getJobDetails('job-1');
      await api.acceptJob('job-1', {'notes': 'ok'});
      await api.declineJob('job-1', reason: 'Busy');

      expect(client.getPaths, [
        ApiList.providerJobsApi,
        ApiList.providerJobDetailsApi('job-1'),
      ]);
      expect((jobs['data'] as List).first['id'], 'job-1');
      expect(detail['data']['title'], 'Pipe Repair');
      expect(client.postPaths, [
        ApiList.providerAcceptJobApi('job-1'),
        ApiList.providerDeclineJobApi('job-1'),
      ]);
    });

    test('ProviderProjectRepository uses /api/provider/projects and rethrows 403',
        () async {
      final client = RecordingApiClient(
        getResponses: {
          ApiList.providerProjectsApi: {
            'success': true,
            'data': [
              {'id': 'p-1', 'title': 'Upcoming Job', 'status': 'upcoming'},
            ],
          },
        },
      );
      final repo = ProviderProjectRepository(apiClient: client);

      final upcoming = await repo.getProjects(tab: ProviderProjectTab.upcoming);
      expect(client.getPaths, [ApiList.providerProjectsApi]);
      expect(upcoming.length, 1);
      expect(upcoming.first.id, 'p-1');

      final pendingClient = RecordingApiClient(
        forbiddenPaths: {ApiList.providerProjectsApi},
      );
      final pendingRepo = ProviderProjectRepository(apiClient: pendingClient);
      await expectLater(
        () => pendingRepo.getProjects(tab: ProviderProjectTab.all),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('ProviderJobsRepository uses /api/provider/jobs and rethrows 403',
        () async {
      final client = RecordingApiClient(
        getResponses: {
          ApiList.providerJobsApi: {
            'success': true,
            'data': [
              {'id': 'job-2', 'title': 'Plumbing Fix', 'category': 'Plumbing'},
            ],
          },
        },
      );
      final repo = ProviderJobsRepository(
        apiService: ProviderApiService(client: client),
      );
      final jobs = await repo.getAvailableJobs();
      expect(client.getPaths, [ApiList.providerJobsApi]);
      expect(jobs.length, 1);
      expect(jobs.first.id, 'job-2');

      final pendingClient = RecordingApiClient(
        forbiddenPaths: {ApiList.providerJobsApi},
      );
      final pendingRepo = ProviderJobsRepository(
        apiService: ProviderApiService(client: pendingClient),
      );
      await expectLater(
        () => pendingRepo.getAvailableJobs(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('ProviderRfqRepository uses /api/provider/jobs endpoints', () async {
      final client = RecordingApiClient(
        getResponses: {
          ApiList.providerJobsApi: {
            'success': true,
            'data': [
              {'id': 'rfq-10', 'title': 'HVAC Check', 'status': 'new'},
            ],
          },
        },
      );
      final repo = ProviderRfqRepository(apiClient: client);

      final rfqs = await repo.getProviderRfqs();
      expect(client.getPaths, [ApiList.providerJobsApi]);
      expect(rfqs.length, 1);
      expect(rfqs.first.id, 'rfq-10');

      await repo.confirmAvailability(
        ProviderAvailabilitySubmission(
          rfqId: 'rfq-10',
          startDate: DateTime(2026, 8, 15),
          estimatedCompletion: '5 Days',
          isAvailableConfirmed: true,
        ),
      );
      await repo.declineRfq('rfq-10', reason: 'Full');

      expect(client.postPaths, [
        ApiList.providerAcceptJobApi('rfq-10'),
        ApiList.providerDeclineJobApi('rfq-10'),
      ]);
    });

    test('404 on /api/provider/earnings and /api/provider/online-status falls back gracefully',
        () async {
      final client = RecordingApiClient(
        notFoundPaths: {
          '${ApiList.baseUrl}/api/provider/earnings',
          '${ApiList.baseUrl}/api/provider/online-status',
        },
      );
      final api = ProviderApiService(client: client);
      final earningsRepo = ProviderEarningsRepository(apiService: api);

      final onlineRes = await api.updateOnlineStatus(false);
      expect(onlineRes['localOnly'], isTrue);
      expect(onlineRes['isOnline'], isFalse);

      final summary = await earningsRepo.getEarningsSummary();
      expect(summary.availableForPayout, 0.0);
    });

    test('ProviderProjectRepository.startJob prevents duplicate POST /projects/:id/start in startWork',
        () async {
      final client = RecordingApiClient(
        getResponses: {
          ApiList.providerProjectsApi: {
            'success': true,
            'data': [
              {'id': 'p-99', 'title': 'Boiler Install', 'status': 'upcoming'},
            ],
          },
        },
      );
      final api = ProviderApiService(client: client);
      final projectRepo = ProviderProjectRepository(apiService: api);
      final execRepo = ProviderExecutionRepository(
        apiService: api,
        projectRepo: projectRepo,
      );

      await projectRepo.startJob('p-99');
      await execRepo.startWork('p-99');

      final startCalls = client.postPaths
          .where((p) => p == ApiList.providerStartWorkApi('p-99'))
          .length;
      expect(startCalls, 1);
    });

    test('Live work & profile endpoints map to exact ApiList paths and HTTP methods',
        () async {
      final client = RecordingApiClient(
        getResponses: {
          ApiList.providerProfileApi: {
            'success': true,
            'data': {'companyName': 'MasonBees Test Ltd'},
          },
          ApiList.providerProjectLiveApi('p-1'): {
            'success': true,
            'data': {'sessionId': 'S1', 'startedAt': '2026-08-01T08:00:00Z'},
          },
          ApiList.providerPaymentHistoryApi: {'success': true, 'data': []},
        },
      );
      final api = ProviderApiService(client: client);
      final profileRepo = ProviderProfileRepository(apiService: api);

      await api.getLiveWork('p-1');
      await api.pauseWork('p-1');
      await api.resumeWork('p-1');
      await api.addWorkNote('p-1', 'Check passed');
      await api.addWorkMaterials('p-1', {'name': 'Pipe', 'quantity': 2});
      await api.reportWorkIssue('p-1', {'title': 'Leak', 'description': 'Minor'});
      await api.completeWork('p-1');
      await api.getPaymentHistory();
      final profile = await profileRepo.getProfile();
      await profileRepo.updateProfile({'companyName': 'MasonBees Updated'});

      expect(profile['companyName'], 'MasonBees Test Ltd');
      expect(client.getPaths, containsAll([
        ApiList.providerProjectLiveApi('p-1'),
        ApiList.providerPaymentHistoryApi,
        ApiList.providerProfileApi,
      ]));
      expect(client.postPaths, containsAll([
        ApiList.providerPauseWorkApi('p-1'),
        ApiList.providerResumeWorkApi('p-1'),
        ApiList.providerWorkNotesApi('p-1'),
        ApiList.providerWorkMaterialsApi('p-1'),
        ApiList.providerWorkIssuesApi('p-1'),
        ApiList.providerCompleteWorkApi('p-1'),
        'PUT:${ApiList.providerProfileApi}',
      ]));
    });

    test('ProviderRfqRepository.getProviderRfqs and ProviderJobsRepository.getJobDetails rethrow 403',
        () async {
      final forbiddenClient = RecordingApiClient(
        forbiddenPaths: {
          ApiList.providerJobsApi,
          ApiList.providerJobDetailsApi('job-403'),
        },
      );
      final rfqRepo = ProviderRfqRepository(apiClient: forbiddenClient);
      final jobsRepo = ProviderJobsRepository(
        apiService: ProviderApiService(client: forbiddenClient),
      );

      await expectLater(
        () => rfqRepo.getProviderRfqs(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 403)),
      );
      await expectLater(
        () => jobsRepo.getJobDetails('job-403'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 403)),
      );
    });
  });
}
