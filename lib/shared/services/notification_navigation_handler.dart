import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../../provider/screens/notifications/provider_job_confirmed_screen.dart';
import '../../provider/screens/home/provider_home_screen.dart';

typedef ProjectRequestResolver =
    Future<Map<String, dynamic>?> Function(String identifier);

class NotificationNavigationHandler {
  static ProjectRequestResolver? customProjectResolver;

  static Future<void> handleNotificationNavigation(
    GlobalKey<NavigatorState> navigatorKey,
    Map<String, dynamic> data, {
    ProjectRequestResolver? resolver,
    BuildContext? context,
  }) async {
    final navState = navigatorKey.currentState ??
        (context != null ? Navigator.maybeOf(context) : null);

    if (navState == null) {
      debugPrint('[FCM] NavigationHandler: Navigator state is null');
      return;
    }

    final String? type = data['type']?.toString();
    final String? referenceType = data['referenceType']?.toString();
    final Map<String, dynamic>? metadata =
        data['metadata'] is Map<String, dynamic>
            ? data['metadata'] as Map<String, dynamic>
            : (data['data'] is Map<String, dynamic>
                ? data['data'] as Map<String, dynamic>
                : null);

    final String rawType =
        type ?? referenceType ?? metadata?['type']?.toString() ?? '';
    final String normalizedType = rawType.trim().toUpperCase();

    if (normalizedType == 'JOB_CONFIRMED' ||
        normalizedType == 'JOB_CONFIRMATION' ||
        normalizedType == 'PROVIDER_JOB_CONFIRMED') {
      final projectId = data['projectId'] ??
          data['rfqId'] ??
          data['referenceId'] ??
          metadata?['projectId'] ??
          metadata?['rfqId'] ??
          metadata?['referenceId'];

      final notificationId = data['notificationId'] ??
          data['id'] ??
          metadata?['notificationId'];

      if (projectId != null && projectId.toString().trim().isNotEmpty) {
        navState.push(
          MaterialPageRoute(
            builder: (_) => ProviderJobConfirmedScreen(
              projectId: projectId.toString().trim(),
              notificationId: notificationId?.toString(),
              initialData: {
                ...data,
                ...?metadata,
              },
            ),
          ),
        );
        return;
      }
    }

    // Default fallback in Provider app: navigate to ProviderHomeScreen
    navState.push(
      MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
    );
  }

  static Future<void> handleNotificationTap(
    BuildContext context,
    NotificationModel notification,
  ) async {
    final rawType = notification.type ?? notification.metadata?['type'];
    final normalizedType = rawType?.toString().trim().toUpperCase();

    if (normalizedType == 'JOB_CONFIRMED' ||
        normalizedType == 'PROVIDER_JOB_CONFIRMED') {
      final meta = notification.metadata ?? {};
      final jobId = meta['jobId']?.toString() ??
          notification.referenceId ??
          'JOB-${DateTime.now().millisecondsSinceEpoch}';

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderJobConfirmedScreen(
            projectId: jobId,
            notificationId: notification.notificationId,
            initialData: meta,
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProviderHomeScreen()),
    );
  }
}
