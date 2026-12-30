import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixora_provider/provider/models/provider_project_model.dart';
import 'package:fixora_provider/provider/widgets/provider_project_card.dart';

void main() {
  final activeProject = ProviderProjectModel(
    id: 'PRJ-HVAC',
    title: 'Office HVAC Maintenance',
    clientName: 'London Business Centre',
    siteLocation: 'London',
    status: ProviderProjectStatus.inProgress,
    startDate: DateTime(2023, 10, 24),
    serviceCategory: 'HVAC Services',
    progressPercentage: 65,
    assignedTeamName: 'John Doe',
  );

  final upcomingProject = ProviderProjectModel(
    id: 'PRJ-PLUMB',
    title: 'Commercial Plumbing Repair',
    clientName: 'Grand Hotel',
    siteLocation: 'Manchester',
    status: ProviderProjectStatus.upcoming,
    scheduledDateTime: DateTime(2023, 10, 26, 9, 30),
    serviceCategory: 'Plumbing',
    assignedTeamName: 'Sarah Jenkins',
  );

  final completedPaidProject = ProviderProjectModel(
    id: 'PRJ-ELEC',
    title: 'Office Electrical Inspection',
    clientName: 'Westfield Properties',
    siteLocation: 'London',
    status: ProviderProjectStatus.completed,
    completionDate: DateTime(2023, 10, 20),
    serviceCategory: 'Electrical',
    paymentStatus: ProviderPaymentStatus.paid,
  );

  final completedUnpaidProject = ProviderProjectModel(
    id: 'PRJ-PIPE',
    title: 'Emergency Pipe Repair',
    clientName: 'Hilton London',
    siteLocation: 'London',
    status: ProviderProjectStatus.completed,
    completionDate: DateTime(2023, 10, 18),
    serviceCategory: 'Plumbing',
    paymentStatus: ProviderPaymentStatus.unpaid,
  );

  testWidgets('Active project card displays title, client, progress bar, and percentage', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProviderProjectCard(
            project: activeProject,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Office HVAC Maintenance'), findsOneWidget);
    expect(find.text('London Business Centre • London'), findsOneWidget);
    expect(find.text('HVAC Services'), findsOneWidget);
    expect(find.text('IN PROGRESS'), findsOneWidget);
    expect(find.text('Due: Oct 24, 2023'), findsOneWidget);
    expect(find.text('Work Progress'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
    expect(find.text('65%'), findsOneWidget);
    expect(find.byKey(const Key('provider_project_progress_bar_PRJ-HVAC')), findsOneWidget);
  });

  testWidgets('Upcoming project card renders scheduled time and Start Job button', (tester) async {
    bool startJobCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProviderProjectCard(
            project: upcomingProject,
            onTap: () {},
            onStartJob: (p) => startJobCalled = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Commercial Plumbing Repair'), findsOneWidget);
    expect(find.text('Grand Hotel • Manchester'), findsOneWidget);
    expect(find.text('CONFIRMED'), findsOneWidget);
    expect(find.text('Oct 26, 2023 • 09:30 AM'), findsOneWidget);

    final startBtn = find.byKey(const Key('provider_btn_start_job_PRJ-PLUMB'));
    expect(startBtn, findsOneWidget);
    await tester.tap(startBtn);
    await tester.pumpAndSettle();
    expect(startJobCalled, isTrue);
  });

  testWidgets('Completed project card renders COMPLETED badge and PAID / UNPAID badge', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ProviderProjectCard(project: completedPaidProject, onTap: () {}),
              ProviderProjectCard(project: completedUnpaidProject, onTap: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('COMPLETED'), findsNWidgets(2));
    expect(find.text('PAID'), findsOneWidget);
    expect(find.text('UNPAID'), findsOneWidget);
    expect(find.text('Westfield Properties • London'), findsOneWidget);
    expect(find.text('Completed on Oct 20, 2023'), findsOneWidget);
    expect(find.text('Completed on Oct 18, 2023'), findsOneWidget);
  });
}

