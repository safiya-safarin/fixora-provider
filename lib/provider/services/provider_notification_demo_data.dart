import '../../shared/models/notification_model.dart';
import 'provider_demo_mode.dart';

/// Provider Notification Demo Data Source
/// Supplies rich frontend-only mock notifications across all 10 provider notification categories
/// without calling backend APIs or creating fake tokens.
class ProviderNotificationDemoData {
  /// Global toggle tied to [ProviderDemoMode.isEnabled].
  static bool get isDemoEnabled => ProviderDemoMode.isEnabled;
  static set isDemoEnabled(bool val) => ProviderDemoMode.isEnabled = val;

  static final List<NotificationModel> _defaultNotifications = [
    NotificationModel(
      notificationId: 'notif-demo-001',
      title: 'New RFQ Received',
      message:
          'New RFQ received for Office Cleaning from ABC Hotel Group. Review requirements and submit your quotation.',
      type: 'NEW_RFQ',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      referenceId: 'rfq-preview-001',
      referenceType: 'RFQ',
      serviceName: 'Office Cleaning',
      providerName: 'ABC Hotel Group',
      location: '124 Victoria St, London, SW1E 5JL',
      metadata: {
        'rfqId': 'rfq-preview-001',
        'clientName': 'ABC Hotel Group',
        'estimatedValue': '£1,200',
        'urgency': 'High Priority',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-002',
      title: 'Quote Accepted',
      message:
          'Global Property Management accepted your quote of £3,500 for HVAC System Maintenance.',
      type: 'RFQ_ACCEPTED',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      referenceId: 'proj-preview-001',
      referenceType: 'PROJECT',
      serviceName: 'HVAC System Maintenance',
      providerName: 'Global Property Management',
      location: 'Building 4, Global Tech Park, East Business District',
      metadata: {
        'projectId': 'proj-preview-001',
        'clientName': 'Global Property Management',
        'agreedValue': '£3,500.00',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-003',
      title: 'Job Confirmed!',
      message:
          'The client has approved your availability. HVAC System Maintenance is now officially on your schedule for Oct 26, 2026.',
      type: 'JOB_CONFIRMED',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      referenceId: 'proj-preview-001',
      referenceType: 'PROJECT',
      serviceName: 'HVAC System Maintenance',
      providerName: 'Global Property Management',
      location: 'Building 4, Global Tech Park, East Business District',
      scheduledDate: DateTime(2026, 10, 26),
      scheduledTime: '09:00 AM',
      metadata: {
        'projectId': 'proj-preview-001',
        'clientName': 'Global Property Management',
        'agreedValue': '£1,250.00',
        'status': 'SCHEDULED',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-004',
      title: 'Upcoming Scheduled Job',
      message:
          'Commercial Plumbing Repair at Grand Hotel is scheduled for tomorrow at 09:30 AM.',
      type: 'UPCOMING_JOB',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
      referenceId: 'proj-preview-003',
      referenceType: 'PROJECT',
      serviceName: 'Commercial Plumbing Repair',
      providerName: 'Grand Hotel',
      location: 'Manchester Centre, M1 4BT',
      scheduledDate: DateTime(2026, 10, 26),
      scheduledTime: '09:30 AM',
      metadata: {
        'projectId': 'proj-preview-003',
        'clientName': 'Grand Hotel',
        'scheduledDate': '26 Oct 2026',
        'scheduledTime': '09:30 AM',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-005',
      title: 'Job Rescheduled',
      message:
          'Retail Lighting Install with Westfield Properties was rescheduled to Oct 27, 2026 at 10:00 AM.',
      type: 'JOB_RESCHEDULED',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      referenceId: 'proj-preview-004',
      referenceType: 'SCHEDULE',
      serviceName: 'Retail Lighting Install',
      providerName: 'Westfield Properties',
      location: 'Westfield Mall, London',
      scheduledDate: DateTime(2026, 10, 27),
      scheduledTime: '10:00 AM',
      metadata: {
        'projectId': 'proj-preview-004',
        'clientName': 'Westfield Properties',
        'scheduledDate': '27 Oct 2026',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-006',
      title: 'Live Work Session Active',
      message:
          'Live work session is in progress for Office HVAC Maintenance. Tap to view timer and log activities.',
      type: 'WORK_STARTED',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      referenceId: 'proj-preview-001',
      referenceType: 'PROJECT',
      serviceName: 'Office HVAC Maintenance',
      providerName: 'London Business Centre',
      location: '124 Victoria St, London, SW1E 5JL',
      metadata: {
        'projectId': 'proj-preview-001',
        'status': 'IN_PROGRESS',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-007',
      title: 'Work Completion Reminder',
      message:
          'Your work checklist for Office HVAC Maintenance is 100% complete. Please generate and submit your completion report.',
      type: 'COMPLETION_REMINDER',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      referenceId: 'proj-preview-001',
      referenceType: 'PROJECT',
      serviceName: 'Office HVAC Maintenance',
      providerName: 'London Business Centre',
      location: '124 Victoria St, London, SW1E 5JL',
      metadata: {
        'projectId': 'proj-preview-001',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-008',
      title: 'Completion Report Submitted',
      message:
          'Verification pending for ABC Business Centre completion report. Evaluation team is reviewing photos and notes.',
      type: 'COMPLETION_SUBMITTED',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
      referenceId: 'proj-preview-001',
      referenceType: 'PROJECT',
      serviceName: 'ABC Business Centre',
      providerName: 'ABC Business Centre Ltd',
      location: '124 Victoria St, London, SW1E 5JL',
      metadata: {
        'projectId': 'proj-preview-001',
        'status': 'PENDING_VERIFICATION',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-009',
      title: 'Payment Request Ready',
      message:
          'Evaluation approved for ABC Business Centre. Submit your remaining invoice request for £600.00.',
      type: 'PAYMENT_REQUESTED',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      referenceId: 'proj-preview-001',
      referenceType: 'PAYMENT',
      serviceName: 'ABC Business Centre',
      providerName: 'ABC Business Centre Ltd',
      location: '124 Victoria St, London, SW1E 5JL',
      metadata: {
        'projectId': 'proj-preview-001',
        'remainingBalance': '£600.00',
        'totalAmount': '£1,500.00',
      },
    ),
    NotificationModel(
      notificationId: 'notif-demo-010',
      title: 'Payment Status Updated',
      message:
          'Invoice INV-2026-001 for £600.00 is currently processing with treasury. Payout scheduled shortly.',
      type: 'PAYMENT_UPDATED',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      referenceId: 'proj-preview-001',
      referenceType: 'PAYMENT',
      serviceName: 'ABC Business Centre',
      providerName: 'ABC Business Centre Ltd',
      location: '124 Victoria St, London, SW1E 5JL',
      metadata: {
        'projectId': 'proj-preview-001',
        'invoiceNumber': 'INV-2026-001',
        'status': 'PAYMENT_REQUESTED',
        'amount': '£600.00',
      },
    ),
  ];

  static List<NotificationModel> _sessionNotifications =
      List.from(_defaultNotifications);

  /// Returns current list of notifications based on tab filter ('All', 'Jobs', 'RFQs', 'Payments')
  static List<NotificationModel> getNotifications({String filter = 'All'}) {
    if (filter == 'All') {
      return List.unmodifiable(_sessionNotifications);
    }
    if (filter == 'RFQs') {
      return _sessionNotifications.where((n) {
        final t = n.type?.toUpperCase() ?? '';
        return t == 'NEW_RFQ' || t == 'RFQ_ACCEPTED';
      }).toList();
    }
    if (filter == 'Jobs') {
      return _sessionNotifications.where((n) {
        final t = n.type?.toUpperCase() ?? '';
        return t == 'JOB_CONFIRMED' ||
            t == 'UPCOMING_JOB' ||
            t == 'JOB_RESCHEDULED' ||
            t == 'WORK_STARTED' ||
            t == 'COMPLETION_REMINDER' ||
            t == 'COMPLETION_SUBMITTED';
      }).toList();
    }
    if (filter == 'Payments') {
      return _sessionNotifications.where((n) {
        final t = n.type?.toUpperCase() ?? '';
        return t == 'PAYMENT_REQUESTED' || t == 'PAYMENT_UPDATED';
      }).toList();
    }
    return List.unmodifiable(_sessionNotifications);
  }

  /// Marks a specific demo notification as read
  static void markAsRead(String notificationId) {
    final idx = _sessionNotifications
        .indexWhere((n) => n.notificationId == notificationId);
    if (idx != -1) {
      _sessionNotifications[idx] =
          _sessionNotifications[idx].copyWith(isRead: true);
    }
  }

  /// Marks all demo notifications as read
  static void markAllAsRead() {
    for (int i = 0; i < _sessionNotifications.length; i++) {
      _sessionNotifications[i] = _sessionNotifications[i].copyWith(isRead: true);
    }
  }

  /// Returns current unread count
  static int getUnreadCount() {
    return _sessionNotifications.where((n) => !n.isRead).length;
  }

  /// Resets demo notifications back to default initial state
  static void resetDemoData() {
    _sessionNotifications = List.from(_defaultNotifications);
  }

  /// Clears all demo notifications (for empty state testing)
  static void clearAllNotifications() {
    _sessionNotifications.clear();
  }
}
