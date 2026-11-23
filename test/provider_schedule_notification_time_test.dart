import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fixora_provider/shared/models/notification_model.dart';
import 'package:fixora_provider/shared/services/notification_service.dart';
import 'package:fixora_provider/shared/utils/schedule_time_helper.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Provider Time Scheduling and Notification Test Suite', () {
    // -------------------------------------------------------------
    // Test 1: Scheduling a job at 9:00 AM
    // -------------------------------------------------------------
    test('1. Scheduling a job at 9:00 AM preserves 12-hour and 24-hour formats correctly', () {
      const inputTime24 = '09:00';
      const inputTime12 = '09:00 AM';

      // Format to 12-hour
      final formatted12 = ScheduleTimeHelper.formatTime12h(inputTime24);
      expect(formatted12, equals('09:00 AM'));

      // Format to 24-hour
      final formatted24 = ScheduleTimeHelper.formatTime24h(inputTime12);
      expect(formatted24, equals('09:00'));

      // Scheduled DateTime
      final scheduledDate = DateTime(2026, 11, 15);
      final scheduledInstant = ScheduleTimeHelper.parseScheduledDateTime(scheduledDate, inputTime12);
      expect(scheduledInstant.year, equals(2026));
      expect(scheduledInstant.month, equals(11));
      expect(scheduledInstant.day, equals(15));
      expect(scheduledInstant.hour, equals(9));
      expect(scheduledInstant.minute, equals(0));

      // Trigger time at scheduled time
      final triggerTime = ScheduleTimeHelper.calculateTriggerTimestamp(
        scheduledDate: scheduledDate,
        scheduledTime: inputTime12,
      );
      expect(triggerTime, equals(DateTime(2026, 11, 15, 9, 0)));
    });

    // -------------------------------------------------------------
    // Test 2: Scheduling a job at 11:30 AM
    // -------------------------------------------------------------
    test('2. Scheduling a job at 11:30 AM formats and calculates reminder trigger timestamp accurately', () {
      const inputTime24 = '11:30';
      const inputTime12 = '11:30 AM';

      final formatted12 = ScheduleTimeHelper.formatTime12h(inputTime24);
      expect(formatted12, equals('11:30 AM'));

      final formatted24 = ScheduleTimeHelper.formatTime24h(inputTime12);
      expect(formatted24, equals('11:30'));

      final scheduledDate = DateTime(2026, 11, 15);
      final scheduledInstant = ScheduleTimeHelper.parseScheduledDateTime(scheduledDate, inputTime12);
      expect(scheduledInstant.hour, equals(11));
      expect(scheduledInstant.minute, equals(30));

      // 1-hour prior reminder trigger time
      final reminder1h = ScheduleTimeHelper.calculateTriggerTimestamp(
        scheduledDate: scheduledDate,
        scheduledTime: inputTime12,
        leadTime: const Duration(hours: 1),
      );
      expect(reminder1h, equals(DateTime(2026, 11, 15, 10, 30)));

      // 2-hour prior reminder trigger time
      final reminder2h = ScheduleTimeHelper.calculateTriggerTimestamp(
        scheduledDate: scheduledDate,
        scheduledTime: inputTime12,
        leadTime: const Duration(hours: 2),
      );
      expect(reminder2h, equals(DateTime(2026, 11, 15, 9, 30)));
    });

    // -------------------------------------------------------------
    // Test 3: Rescheduling a job to a different time
    // -------------------------------------------------------------
    test('3. Rescheduling a job updates the scheduled time and trigger timestamp correctly', () {
      final scheduledDate = DateTime(2026, 11, 15);
      const originalTime = '09:00 AM';
      const rescheduledTime = '03:15 PM';

      final originalTrigger = ScheduleTimeHelper.calculateTriggerTimestamp(
        scheduledDate: scheduledDate,
        scheduledTime: originalTime,
        leadTime: const Duration(hours: 2),
      );
      expect(originalTrigger, equals(DateTime(2026, 11, 15, 7, 0)));

      final rescheduledTrigger = ScheduleTimeHelper.calculateTriggerTimestamp(
        scheduledDate: scheduledDate,
        scheduledTime: rescheduledTime,
        leadTime: const Duration(hours: 2),
      );
      expect(rescheduledTrigger, equals(DateTime(2026, 11, 15, 13, 15)));

      // Verify reschedule notification payload formatting
      final reschedulePayload = {
        'type': 'SCHEDULE_UPDATE',
        'serviceName': 'Office Cleaning',
        'scheduledDate': '2026-11-15',
        'scheduledTime': rescheduledTime,
      };

      final title = NotificationService.formatNotificationTitle(null, reschedulePayload);
      expect(title, equals('Schedule Updated'));

      final body = NotificationService.formatNotificationBody(
        'Your job schedule has been updated.',
        reschedulePayload,
        title,
      );
      expect(body, contains('Visit: 2026-11-15 at 03:15 PM'));
      expect(body, contains('Service: Office Cleaning'));
    });

    // -------------------------------------------------------------
    // Test 4: Scheduling across midnight (Date boundary rollover)
    // -------------------------------------------------------------
    test('4. Scheduling across midnight correctly rolls over date boundary for reminders and conversions', () {
      // Job scheduled at 01:00 AM on 16 Nov
      final nextDayDate = DateTime(2026, 11, 16);
      const earlyMorningTime = '01:00 AM';

      // 2-hour lead time reminder should roll back to 11:00 PM on PREVIOUS DAY (15 Nov)
      final earlyReminder = ScheduleTimeHelper.calculateTriggerTimestamp(
        scheduledDate: nextDayDate,
        scheduledTime: earlyMorningTime,
        leadTime: const Duration(hours: 2),
      );
      expect(earlyReminder.year, equals(2026));
      expect(earlyReminder.month, equals(11));
      expect(earlyReminder.day, equals(15)); // Day shifted back across midnight
      expect(earlyReminder.hour, equals(23)); // 11:00 PM
      expect(earlyReminder.minute, equals(0));

      // Job scheduled at 11:30 PM on 15 Nov
      final lateNightDate = DateTime(2026, 11, 15);
      const lateNightTime = '11:30 PM';
      final lateScheduledInstant = ScheduleTimeHelper.parseScheduledDateTime(lateNightDate, lateNightTime);
      expect(lateScheduledInstant, equals(DateTime(2026, 11, 15, 23, 30)));

      // 24-hour reminder triggers on previous day at same time
      final reminder24h = ScheduleTimeHelper.calculateTriggerTimestamp(
        scheduledDate: lateNightDate,
        scheduledTime: lateNightTime,
        leadTime: const Duration(hours: 24),
      );
      expect(reminder24h, equals(DateTime(2026, 11, 14, 23, 30)));
    });

    // -------------------------------------------------------------
    // Test 5: UTC-to-local timezone conversion
    // -------------------------------------------------------------
    test('5. UTC-to-local timezone conversion correctly preserves the instant and avoids double conversion', () {
      const utcIsoString = '2026-11-15T09:00:00.000Z';
      final expectedLocal = DateTime.parse(utcIsoString).toLocal();

      final parsed = ScheduleTimeHelper.parseUtcIsoToLocal(utcIsoString);
      expect(parsed, equals(expectedLocal));
      expect(parsed.isUtc, isFalse);

      // Converting back to UTC matches original instant
      final backToUtc = ScheduleTimeHelper.localToUtc(parsed);
      expect(backToUtc.toIso8601String(), equals('2026-11-15T09:00:00.000Z'));

      // Date-only parsing preserves calendar date without negative timezone shift
      final dateOnly = ScheduleTimeHelper.parseDate('2026-11-15');
      expect(dateOnly?.year, equals(2026));
      expect(dateOnly?.month, equals(11));
      expect(dateOnly?.day, equals(15));
    });

    // -------------------------------------------------------------
    // Test 6: Notification display time matches scheduled job time
    // -------------------------------------------------------------
    test('6. NotificationModel extracts scheduledTime from ISO timestamp and avoids false 10:00 AM fallback', () {
      final jsonPayload = {
        'notificationId': 'notif-job-900',
        'type': 'JOB_SCHEDULED',
        'title': 'Job Scheduled',
        'message': 'Your job has been confirmed.',
        'scheduledDate': '2026-11-15T09:00:00.000Z',
        // Note: scheduledTime is intentionally omitted to verify automatic extraction
        'serviceName': 'HVAC Maintenance',
      };

      final notif = NotificationModel.fromJson(jsonPayload);
      expect(notif.scheduledDate, isNotNull);
      expect(notif.scheduledTime, isNotNull);
      // Scheduled time is successfully extracted from scheduledDate
      expect(notif.scheduledTime, isNot(equals('10:00 AM')));


    });

    // -------------------------------------------------------------
    // Test 7: Verify all 5 Notification Types (Title and Text formatting)
    // -------------------------------------------------------------
    test('7. All 5 notification types format titles and schedule details accurately', () {
      // 1. New Scheduled Job
      final newJobPayload = {
        'type': 'NEW_SCHEDULED_JOB',
        'serviceName': 'Electrical Inspection',
        'scheduledDate': '2026-11-15',
        'scheduledTime': '09:00 AM',
      };
      expect(NotificationService.formatNotificationTitle(null, newJobPayload), equals('New Scheduled Job'));
      final newJobBody = NotificationService.formatNotificationBody('You have a new job.', newJobPayload);
      expect(newJobBody, contains('Visit: 2026-11-15 at 09:00 AM'));

      // 2. Schedule Confirmation
      final confirmPayload = {
        'type': 'SCHEDULE_CONFIRMATION',
        'serviceName': 'Plumbing Repair',
        'scheduledDate': '2026-11-15',
        'scheduledTime': '11:30 AM',
      };
      expect(NotificationService.formatNotificationTitle(null, confirmPayload), equals('Schedule Confirmed'));
      final confirmBody = NotificationService.formatNotificationBody('Your schedule is confirmed.', confirmPayload);
      expect(confirmBody, contains('Visit: 2026-11-15 at 11:30 AM'));

      // 3. Upcoming Job Reminder
      final reminderPayload = {
        'type': 'UPCOMING_JOB_REMINDER',
        'serviceName': 'HVAC Maintenance',
        'scheduledDate': '2026-11-15',
        'scheduledTime': '02:00 PM',
      };
      expect(NotificationService.formatNotificationTitle(null, reminderPayload), equals('Upcoming Job Reminder'));
      final reminderBody = NotificationService.formatNotificationBody('Reminder for your job.', reminderPayload);
      expect(reminderBody, contains('Visit: 2026-11-15 at 02:00 PM'));

      // 4. Schedule Update / Reschedule
      final updatePayload = {
        'type': 'SCHEDULE_UPDATE',
        'serviceName': 'Office Cleaning',
        'scheduledDate': '2026-11-16',
        'scheduledTime': '10:00 AM',
      };
      expect(NotificationService.formatNotificationTitle(null, updatePayload), equals('Schedule Updated'));
      final updateBody = NotificationService.formatNotificationBody('Job rescheduled.', updatePayload);
      expect(updateBody, contains('Visit: 2026-11-16 at 10:00 AM'));

      // 5. Job Cancellation
      final cancelPayload = {
        'type': 'SCHEDULE_CANCELLED',
        'serviceName': 'Painting Service',
        'scheduledDate': '2026-11-15',
        'scheduledTime': '01:00 PM',
      };
      expect(NotificationService.formatNotificationTitle(null, cancelPayload), equals('Job Cancelled'));
      final cancelBody = NotificationService.formatNotificationBody('Job was cancelled.', cancelPayload);
      expect(cancelBody, contains('Visit: 2026-11-15 at 01:00 PM'));
    });

    // -------------------------------------------------------------
    // Test 8: Relative Schedule Display Text (Today, Tomorrow, Specific Date)
    // -------------------------------------------------------------
    test('8. formatDisplaySchedule displays relative and absolute schedule text accurately', () {
      final now = DateTime(2026, 11, 15, 8, 0);

      // Today
      final todayStr = ScheduleTimeHelper.formatDisplaySchedule(
        date: DateTime(2026, 11, 15),
        time: '09:00 AM',
        referenceNow: now,
      );
      expect(todayStr, equals('Today at 09:00 AM'));

      // Tomorrow
      final tomorrowStr = ScheduleTimeHelper.formatDisplaySchedule(
        date: DateTime(2026, 11, 16),
        time: '11:30 AM',
        referenceNow: now,
      );
      expect(tomorrowStr, equals('Tomorrow at 11:30 AM'));

      // Future Date
      final futureStr = ScheduleTimeHelper.formatDisplaySchedule(
        date: DateTime(2026, 11, 20),
        time: '03:00 PM',
        referenceNow: now,
      );
      expect(futureStr, equals('20 Nov at 03:00 PM'));
    });

    // -------------------------------------------------------------
    // Test 9: UI Widget Verification (SiteVisitDetailsScreen & Card)
    // -------------------------------------------------------------
      });
}
