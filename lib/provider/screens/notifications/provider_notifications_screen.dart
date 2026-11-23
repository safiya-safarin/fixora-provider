import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../shared/models/notification_model.dart';
import '../../../shared/providers/notification_provider.dart';
import '../projects/provider_completion_report_screen.dart';
import '../projects/provider_live_work_screen.dart';
import '../projects/provider_project_details_screen.dart';
import '../payments/provider_payment_status_screen.dart';
import '../payments/provider_request_payment_screen.dart';
import '../rfqs/provider_rfq_details_screen.dart';
import '../schedule/provider_schedule_screen.dart';
import 'provider_job_confirmed_screen.dart';
import '../../services/provider_notification_demo_data.dart';

/// Provider Notifications List Screen
/// Accessible from Provider Home top header notification button.
/// Displays realistic demo notifications with categories, unread tracking,
/// mark-all-as-read, and deep links to corresponding Provider workflow screens.
class ProviderNotificationsScreen extends StatefulWidget {
  final List<NotificationModel>? initialNotifications;

  const ProviderNotificationsScreen({
    super.key,
    this.initialNotifications,
  });

  static const Color _tealColor = Color(0xFF0F766E);
  static const Color _darkNavy = Color(0xFF0F172A);
  static const Color _backgroundColor = Color(0xFFF8FAFC);
  static const Color _borderColor = Color(0xFFE2E8F0);
  static const Color _textGrey = Color(0xFF64748B);

  @override
  State<ProviderNotificationsScreen> createState() =>
      _ProviderNotificationsScreenState();
}

class _ProviderNotificationsScreenState
    extends State<ProviderNotificationsScreen> {
  String _selectedTab = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<NotificationProvider>()
            .fetchNotifications()
            .catchError((_) {});
      }
    });
  }

  void _onNotificationTap(NotificationModel notif) {
    if (!notif.isRead && notif.notificationId != null) {
      final prov = context.read<NotificationProvider>();
      if (prov.allNotifications.isNotEmpty) {
        prov.markNotificationAsRead(notif.notificationId!).catchError((_) {});
      }
      if (ProviderNotificationDemoData.isDemoEnabled) {
        ProviderNotificationDemoData.markAsRead(notif.notificationId!);
        setState(() {});
      }
    }

    final rawType = notif.type ?? '';
    final normType = NotificationModel.normalizeType(rawType);

    // 1. New RFQ Received -> Provider RFQ Details Screen
    if (normType == 'NEW_RFQ' ||
        normType == 'NEW_RFQ_RECEIVED' ||
        normType == 'RFQ_NEW') {
      final rfqId = notif.referenceId ??
          notif.metadata?['rfqId']?.toString() ??
          'rfq-preview-001';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderRfqDetailsScreen(
            rfqId: rfqId,
          ),
        ),
      );
      return;
    }

    // 2. RFQ Accepted -> Provider Project Details Screen
    if (normType == 'RFQ_ACCEPTED' ||
        normType == 'QUOTE_ACCEPTED' ||
        normType == 'PROPOSAL_ACCEPTED') {
      final projectId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          'proj-preview-001';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderProjectDetailsScreen(
            projectId: projectId,
          ),
        ),
      );
      return;
    }

    // 3. Job Confirmed -> Provider Job Confirmed Screen
    if (normType == 'JOB_CONFIRMED' ||
        normType == 'JOB_CONFIRMATION' ||
        normType == 'PROVIDER_JOB_CONFIRMED' ||
        normType == 'SCHEDULE_CONFIRMED' ||
        normType == 'SCHEDULE_CONFIRMATION') {
      final prId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          notif.metadata?['rfqId']?.toString() ??
          notif.requestNumber ??
          'proj-preview-001';

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderJobConfirmedScreen(
            projectId: prId,
            notificationId: notif.notificationId,
            initialData: {
              if (notif.serviceName != null) 'projectName': notif.serviceName,
              if (notif.providerName != null) 'clientName': notif.providerName,
              if (notif.location != null) 'siteLocation': notif.location,
              if (notif.scheduledDate != null)
                'scheduledDate': notif.scheduledDate!.toIso8601String(),
              'agreedValue': notif.metadata?['agreedValue'] ?? '£1,250.00',
              ...?notif.metadata,
            },
          ),
        ),
      );
      return;
    }

    // 4. Upcoming Scheduled Job -> Provider Project Details / Schedule Screen
    if (normType == 'UPCOMING_JOB' ||
        normType == 'UPCOMING_SCHEDULED_JOB' ||
        normType == 'JOB_SCHEDULED' ||
        normType == 'UPCOMING_JOB_REMINDER') {
      final projectId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          'proj-preview-003';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderProjectDetailsScreen(
            projectId: projectId,
          ),
        ),
      );
      return;
    }

    // 5. Job Rescheduled -> Provider Schedule Screen
    if (normType == 'JOB_RESCHEDULED' ||
        normType == 'SCHEDULE_RESCHEDULED' ||
        normType == 'SCHEDULE_UPDATE' ||
        normType == 'JOB_RESCHEDULE') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderScheduleScreen(
            initialDate: notif.scheduledDate ?? DateTime(2026, 10, 27),
          ),
        ),
      );
      return;
    }

    // 6. Work Started -> Provider Live Work Session Screen
    if (normType == 'WORK_STARTED' ||
        normType == 'LIVE_WORK' ||
        normType == 'SESSION_STARTED') {
      final projectId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          'proj-preview-001';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderLiveWorkScreen(
            projectId: projectId,
          ),
        ),
      );
      return;
    }

    // 7. Work Completion Reminder -> Provider Completion Report Screen
    if (normType == 'COMPLETION_REMINDER' ||
        normType == 'WORK_COMPLETION_REMINDER' ||
        normType == 'CHECKLIST_COMPLETED') {
      final projectId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          'proj-preview-001';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderCompletionReportScreen(
            projectId: projectId,
          ),
        ),
      );
      return;
    }

    // 8. Completion Report Submitted -> Provider Completion Report Screen
    if (normType == 'COMPLETION_SUBMITTED' ||
        normType == 'REPORT_SUBMITTED' ||
        normType == 'VERIFICATION_PENDING') {
      final projectId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          'proj-preview-001';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderCompletionReportScreen(
            projectId: projectId,
          ),
        ),
      );
      return;
    }

    // 9. Payment Requested -> Provider Request Payment Screen
    if (normType == 'PAYMENT_REQUESTED' ||
        normType == 'REQUEST_PAYMENT' ||
        normType == 'PAYMENT_READY') {
      final projectId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          'proj-preview-001';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderRequestPaymentScreen(
            projectId: projectId,
          ),
        ),
      );
      return;
    }

    // 10. Payment Status Updated -> Provider Payment Status Screen
    if (normType == 'PAYMENT_UPDATED' ||
        normType == 'PAYMENT_STATUS_UPDATED' ||
        normType == 'PAYOUT_PROCESSING' ||
        normType == 'PAYMENT_PROCESSED') {
      final projectId = notif.referenceId ??
          notif.metadata?['projectId']?.toString() ??
          'proj-preview-001';
      final invoiceNumber =
          notif.metadata?['invoiceNumber']?.toString() ?? 'INV-2026-001';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProviderPaymentStatusScreen(
            projectId: projectId,
            invoiceNumber: invoiceNumber,
          ),
        ),
      );
      return;
    }

    // Fallback default routing
    final projectId = notif.referenceId ??
        notif.metadata?['projectId']?.toString() ??
        'proj-preview-001';
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProviderProjectDetailsScreen(
          projectId: projectId,
        ),
      ),
    );
  }

  void _handleMarkAllAsRead() {
    final prov = context.read<NotificationProvider>();
    if (prov.allNotifications.isNotEmpty) {
      prov.markAllNotificationsAsRead();
    }
    if (ProviderNotificationDemoData.isDemoEnabled) {
      ProviderNotificationDemoData.markAllAsRead();
      setState(() {});
    }
  }

  int _getUnreadCount() {
    if (widget.initialNotifications != null) {
      return widget.initialNotifications!.where((n) => !n.isRead).length;
    }
    final prov = context.watch<NotificationProvider>();
    if (prov.allNotifications.isNotEmpty) {
      return prov.unreadCount;
    }
    if (ProviderNotificationDemoData.isDemoEnabled) {
      return ProviderNotificationDemoData.getUnreadCount();
    }
    return 0;
  }

  List<NotificationModel> _getItems() {
    if (widget.initialNotifications != null) {
      return _filterList(widget.initialNotifications!);
    }

    final prov = context.watch<NotificationProvider>();
    if (prov.allNotifications.isNotEmpty) {
      return _filterList(prov.allNotifications);
    }

    if (ProviderNotificationDemoData.isDemoEnabled) {
      return ProviderNotificationDemoData.getNotifications(
        filter: _selectedTab,
      );
    }

    return [];
  }

  List<NotificationModel> _filterList(List<NotificationModel> list) {
    if (_selectedTab == 'All') return list;
    if (_selectedTab == 'RFQs') {
      return list.where((n) {
        final t = n.type?.toUpperCase() ?? '';
        return t.contains('RFQ');
      }).toList();
    }
    if (_selectedTab == 'Jobs') {
      return list.where((n) {
        final t = n.type?.toUpperCase() ?? '';
        return t.contains('JOB') ||
            t.contains('SCHEDULE') ||
            t.contains('WORK') ||
            t.contains('COMPLETION');
      }).toList();
    }
    if (_selectedTab == 'Payments') {
      return list.where((n) {
        final t = n.type?.toUpperCase() ?? '';
        return t.contains('PAYMENT') ||
            t.contains('INVOICE') ||
            t.contains('PAYOUT');
      }).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _getUnreadCount();
    final items = _getItems();

    return Scaffold(
      backgroundColor: ProviderNotificationsScreen._backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context, unreadCount),

            // Filter Tabs
            _buildFilterTabs(),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Notifications List
            Expanded(
              child: _buildList(context, items),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int unreadCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              InkWell(
                key: const Key('provider_btn_back_notifications_list'),
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: ProviderNotificationsScreen._borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 15,
                    color: ProviderNotificationsScreen._darkNavy,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Row(
                children: [
                  Text(
                    'Notifications',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: ProviderNotificationsScreen._darkNavy,
                    ),
                  ),
                  if (unreadCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: ProviderNotificationsScreen._tealColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$unreadCount',
                        key: const Key('provider_notifications_unread_badge'),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (unreadCount > 0)
            TextButton(
              key: const Key('provider_btn_mark_all_read'),
              onPressed: _handleMarkAllAsRead,
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Mark all as read',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: ProviderNotificationsScreen._tealColor,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          _buildFilterChip('All', key: 'provider_notif_tab_all'),
          const SizedBox(width: 8),
          _buildFilterChip('RFQs', key: 'provider_notif_tab_rfqs'),
          const SizedBox(width: 8),
          _buildFilterChip('Jobs', key: 'provider_notif_tab_jobs'),
          const SizedBox(width: 8),
          _buildFilterChip('Payments', key: 'provider_notif_tab_payments'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {required String key}) {
    final isSelected = _selectedTab == label;
    return InkWell(
      key: Key(key),
      onTap: () => setState(() => _selectedTab = label),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? ProviderNotificationsScreen._tealColor
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? ProviderNotificationsScreen._tealColor
                : ProviderNotificationsScreen._borderColor,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : ProviderNotificationsScreen._textGrey,
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<NotificationModel> items) {
    if (!ProviderNotificationDemoData.isDemoEnabled) {
      final prov = context.watch<NotificationProvider>();
      if (prov.isLoading && items.isEmpty) {
        return const Center(
          child: CircularProgressIndicator(
            color: ProviderNotificationsScreen._tealColor,
          ),
        );
      }
    }

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_off_outlined,
                  size: 34,
                  color: Color(0xFF94A3B8),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No notifications yet',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: ProviderNotificationsScreen._darkNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "You're all caught up! New job updates, RFQs, and payment notices will appear here.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: ProviderNotificationsScreen._textGrey,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final notif = items[index];
        return _buildNotificationCard(notif);
      },
    );
  }

  Widget _buildNotificationCard(NotificationModel notif) {
    final categoryInfo = _getCategoryVisuals(notif.type);
    final dateStr = _formatTimestamp(notif.createdAt);

    final effectiveServiceName = (notif.serviceName != null &&
            notif.serviceName != notif.title &&
            notif.serviceName!.isNotEmpty)
        ? notif.serviceName
        : (notif.metadata?['projectName']?.toString() ??
            notif.metadata?['serviceName']?.toString() ??
            (notif.serviceName != notif.title ? notif.serviceName : null));

    final effectiveClientName = notif.providerName ??
        notif.metadata?['clientName']?.toString() ??
        notif.metadata?['companyName']?.toString();

    final hasSubtitle =
        (effectiveServiceName != null && effectiveServiceName.isNotEmpty) ||
            (effectiveClientName != null && effectiveClientName.isNotEmpty);

    return InkWell(
      key: Key(
          'provider_notification_item_${notif.notificationId ?? notif.referenceId}'),
      onTap: () => _onNotificationTap(notif),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notif.isRead ? Colors.white : const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: notif.isRead
                ? const Color(0xFFF1F5F9)
                : const Color(0xFFBBF7D0),
            width: notif.isRead ? 1 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Themed Category Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: categoryInfo.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                categoryInfo.icon,
                color: categoryInfo.iconColor,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Category Tag Pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: categoryInfo.backgroundColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          categoryInfo.tagLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: categoryInfo.iconColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Notification Title
                      Expanded(
                        child: Text(
                          notif.title ?? 'Notification',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: notif.isRead
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: ProviderNotificationsScreen._darkNavy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Unread Indicator Dot
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 6),
                          decoration: const BoxDecoration(
                            color: ProviderNotificationsScreen._tealColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  // Message description
                  Text(
                    notif.message ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: ProviderNotificationsScreen._textGrey,
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  // Metadata footer: Client/Project & Date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (hasSubtitle)
                        Expanded(
                          child: Text(
                            [
                              if (effectiveServiceName != null &&
                                  effectiveServiceName.isNotEmpty)
                                effectiveServiceName,
                              if (effectiveClientName != null &&
                                  effectiveClientName.isNotEmpty)
                                effectiveClientName,
                            ].join(' • '),
                            style: GoogleFonts.poppins(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF475569),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      Text(
                        dateStr,
                        style: GoogleFonts.poppins(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  _CategoryVisuals _getCategoryVisuals(String? type) {
    final norm = NotificationModel.normalizeType(type);

    switch (norm) {
      case 'NEW_RFQ':
      case 'NEW_RFQ_RECEIVED':
      case 'RFQ_NEW':
        return _CategoryVisuals(
          icon: Icons.assignment_outlined,
          iconColor: const Color(0xFFD97706),
          backgroundColor: const Color(0xFFFEF3C7),
          tagLabel: 'RFQ',
        );

      case 'RFQ_ACCEPTED':
      case 'QUOTE_ACCEPTED':
      case 'PROPOSAL_ACCEPTED':
        return _CategoryVisuals(
          icon: Icons.handshake_outlined,
          iconColor: const Color(0xFF2563EB),
          backgroundColor: const Color(0xFFEFF6FF),
          tagLabel: 'Accepted',
        );

      case 'JOB_CONFIRMED':
      case 'JOB_CONFIRMATION':
      case 'PROVIDER_JOB_CONFIRMED':
      case 'SCHEDULE_CONFIRMED':
        return _CategoryVisuals(
          icon: Icons.check_circle_rounded,
          iconColor: const Color(0xFF0F766E),
          backgroundColor: const Color(0xFFE6F7F5),
          tagLabel: 'Confirmed',
        );

      case 'UPCOMING_JOB':
      case 'UPCOMING_SCHEDULED_JOB':
      case 'JOB_SCHEDULED':
      case 'UPCOMING_JOB_REMINDER':
        return _CategoryVisuals(
          icon: Icons.event_available_rounded,
          iconColor: const Color(0xFF4F46E5),
          backgroundColor: const Color(0xFFEEF2FF),
          tagLabel: 'Upcoming',
        );

      case 'JOB_RESCHEDULED':
      case 'SCHEDULE_RESCHEDULED':
      case 'SCHEDULE_UPDATE':
        return _CategoryVisuals(
          icon: Icons.schedule_rounded,
          iconColor: const Color(0xFF7C3AED),
          backgroundColor: const Color(0xFFF3E8FF),
          tagLabel: 'Rescheduled',
        );

      case 'WORK_STARTED':
      case 'LIVE_WORK':
      case 'SESSION_STARTED':
        return _CategoryVisuals(
          icon: Icons.play_circle_outline_rounded,
          iconColor: const Color(0xFF059669),
          backgroundColor: const Color(0xFFECFDF5),
          tagLabel: 'Live Work',
        );

      case 'COMPLETION_REMINDER':
      case 'WORK_COMPLETION_REMINDER':
      case 'CHECKLIST_COMPLETED':
        return _CategoryVisuals(
          icon: Icons.fact_check_outlined,
          iconColor: const Color(0xFF0891B2),
          backgroundColor: const Color(0xFFECFEFF),
          tagLabel: 'Reminder',
        );

      case 'COMPLETION_SUBMITTED':
      case 'REPORT_SUBMITTED':
      case 'VERIFICATION_PENDING':
        return _CategoryVisuals(
          icon: Icons.verified_outlined,
          iconColor: const Color(0xFF0F766E),
          backgroundColor: const Color(0xFFE6F7F5),
          tagLabel: 'Submitted',
        );

      case 'PAYMENT_REQUESTED':
      case 'REQUEST_PAYMENT':
      case 'PAYMENT_READY':
        return _CategoryVisuals(
          icon: Icons.payments_outlined,
          iconColor: const Color(0xFF059669),
          backgroundColor: const Color(0xFFECFDF5),
          tagLabel: 'Payment',
        );

      case 'PAYMENT_UPDATED':
      case 'PAYMENT_STATUS_UPDATED':
      case 'PAYOUT_PROCESSING':
      case 'PAYMENT_PROCESSED':
        return _CategoryVisuals(
          icon: Icons.account_balance_wallet_outlined,
          iconColor: const Color(0xFF6D28D9),
          backgroundColor: const Color(0xFFF5F3FF),
          tagLabel: 'Payout',
        );

      default:
        return _CategoryVisuals(
          icon: Icons.notifications_none_rounded,
          iconColor: const Color(0xFF0F766E),
          backgroundColor: const Color(0xFFE6F7F5),
          tagLabel: 'Update',
        );
    }
  }

  String _formatTimestamp(DateTime? dateTime) {
    if (dateTime == null) return 'Just now';
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 60) {
      final mins = diff.inMinutes <= 0 ? 1 : diff.inMinutes;
      return '${mins}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('d MMM, h:mm a').format(dateTime);
    }
  }
}

class _CategoryVisuals {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String tagLabel;

  _CategoryVisuals({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.tagLabel,
  });
}
