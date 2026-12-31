class ApiList {
  static const String baseUrl = 'https://fixora-api.versalaxis.com';

  // Provider Auth Endpoints (Public)
  static const String providerLoginApi = '$baseUrl/api/provider/login';
  static const String providerSignupApi = '$baseUrl/api/provider/signup';

  // Provider Dashboard & Profile Endpoints (Protected)
  static const String providerDashboardApi = '$baseUrl/api/provider/dashboard';
  static const String providerOnlineStatusApi =
      '$baseUrl/api/provider/online-status';
  static const String providerProfileApi = '$baseUrl/api/provider/profile';
  static const String providerProfileAvatarApi =
      '$baseUrl/api/provider/profile/avatar';
  static const String providerCompanyApi = '$baseUrl/api/provider/company';

  // Provider Projects & Jobs Endpoints (Protected; requires isApproved == true)
  static const String providerProjectsApi = '$baseUrl/api/provider/projects';
  static String providerProjectDetailsApi(String projectId) =>
      '$providerProjectsApi/$projectId';
  static String providerProjectLiveApi(String projectId) =>
      '$providerProjectsApi/$projectId/live';
  static String providerStartWorkApi(String projectId) =>
      '$providerProjectsApi/$projectId/start';
  static String providerPauseWorkApi(String projectId) =>
      '$providerProjectsApi/$projectId/pause';
  static String providerResumeWorkApi(String projectId) =>
      '$providerProjectsApi/$projectId/resume';
  static String providerWorkPhotosApi(String projectId) =>
      '$providerProjectsApi/$projectId/photos';
  static String providerWorkNotesApi(String projectId) =>
      '$providerProjectsApi/$projectId/notes';
  static String providerWorkMaterialsApi(String projectId) =>
      '$providerProjectsApi/$projectId/materials';
  static String providerWorkIssuesApi(String projectId) =>
      '$providerProjectsApi/$projectId/issues';
  static String providerCompleteWorkApi(String projectId) =>
      '$providerProjectsApi/$projectId/complete';

  // Provider Earnings & Payment History
  static const String providerEarningsApi = '$baseUrl/api/provider/earnings';
  static const String providerPaymentHistoryApi =
      '$baseUrl/api/provider/payment-history';

  static const String providerJobsApi = '$baseUrl/api/provider/jobs';
  static String providerJobDetailsApi(String jobId) => '$providerJobsApi/$jobId';
  static String providerAcceptJobApi(String jobId) =>
      '$providerJobsApi/$jobId/accept';
  static String providerDeclineJobApi(String jobId) =>
      '$providerJobsApi/$jobId/decline';

  // Provider Verification, Services & Support Endpoints (Protected)
  static const String providerServicesApi = '$baseUrl/api/provider/services';
  static const String providerServiceAreaApi =
      '$baseUrl/api/provider/service-area';
  static const String providerVerificationApi =
      '$baseUrl/api/provider/verification';
  static const String providerVerificationDocumentsApi =
      '$baseUrl/api/provider/verification/documents';

  // Notifications
  static const String notificationsApi = '$baseUrl/api/notifications';
  static const String unreadNotificationsCountApi =
      '$notificationsApi/unread-count';
  static String markNotificationAsReadApi(String notificationId) =>
      '$notificationsApi/$notificationId/read';
  static const String markAllNotificationsAsReadApi =
      '$notificationsApi/read-all';
  static const String fcmTokenApi = '$baseUrl/api/notifications/fcm-token';
  static const String registerFcmTokenApi =
      '$baseUrl/api/notifications/register-token';
}
