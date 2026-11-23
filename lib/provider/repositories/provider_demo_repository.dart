import '../../shared/models/rfq_details_model.dart';
import '../services/provider_demo_data.dart';
import '../services/provider_demo_mode.dart';
import '../models/provider_demo_models.dart';
import '../services/provider_proposal_demo_data.dart';

/// Centralized repository facade for Provider UI Demo Mode.
///
/// When [ProviderDemoMode.isEnabled] is true, this repository supplies
/// coordinated demo records, handles interactive local mutations,
/// and prevents invalid backend calls.
class ProviderDemoRepository {
  static final Map<String, ProviderProjectModel> _modifiedProjects = {};
  static final Map<String, ProviderRfqModel> _modifiedRfqs = {};

  /// Retrieves the provider's company profile
  static ProviderDemoProfile getCompanyProfile() {
    return ProviderDemoData.profile;
  }

  /// Retrieves demo projects filtered by tab
  static List<ProviderProjectModel> getProjects({
    ProviderProjectTab tab = ProviderProjectTab.all,
  }) {
    final base = ProviderDemoData.projects.map((p) {
      return _modifiedProjects[p.id] ?? p;
    }).toList();

    switch (tab) {
      case ProviderProjectTab.all:
        return base;
      case ProviderProjectTab.active:
        return base
            .where((p) =>
                p.status == ProviderProjectStatus.inProgress ||
                p.status == ProviderProjectStatus.onHold)
            .toList();
      case ProviderProjectTab.upcoming:
        return base
            .where((p) => p.status == ProviderProjectStatus.upcoming)
            .toList();
      case ProviderProjectTab.completed:
        return base
            .where((p) => p.status == ProviderProjectStatus.completed)
            .toList();
    }
  }

  /// Retrieves a specific demo project by ID, falling back to primary demo project
  static ProviderProjectModel getProject(String projectId) {
    if (_modifiedProjects.containsKey(projectId)) {
      return _modifiedProjects[projectId]!;
    }
    return ProviderDemoData.projects.firstWhere(
      (p) => p.id == projectId,
      orElse: () => ProviderDemoData.projects.first,
    );
  }

  /// Simulates starting a job in demo mode
  static ProviderProjectModel startJob(String projectId) {
    final current = getProject(projectId);
    final updated = current.copyWith(
      status: ProviderProjectStatus.inProgress,
      startDate: DateTime.now(),
      progressPercentage: 10,
    );
    _modifiedProjects[projectId] = updated;
    return updated;
  }

  /// Retrieves demo RFQs filtered by tab ('new' or 'pending')
  static List<ProviderRfqModel> getRfqs({String tab = 'new'}) {
    final base = ProviderDemoData.rfqs.map((r) {
      return _modifiedRfqs[r.id] ?? r;
    }).toList();

    if (tab == 'new') {
      return base.where((r) => r.status == ProviderRfqStatus.newRfq).toList();
    } else {
      return base
          .where((r) =>
              r.status == ProviderRfqStatus.pending ||
              r.status == ProviderRfqStatus.accepted)
          .toList();
    }
  }

  /// Retrieves a specific demo RFQ by ID, falling back to primary demo RFQ
  static ProviderRfqModel getRfq(String rfqId) {
    if (_modifiedRfqs.containsKey(rfqId)) {
      return _modifiedRfqs[rfqId]!;
    }
    return ProviderDemoData.rfqs.firstWhere(
      (r) => r.id == rfqId,
      orElse: () => ProviderDemoData.rfqs.first,
    );
  }

  /// Simulates accepting an RFQ in demo mode
  static ProviderRfqModel acceptRfq(String rfqId) {
    final current = getRfq(rfqId);
    final updated = current.copyWith(
      status: ProviderRfqStatus.accepted,
    );
    _modifiedRfqs[rfqId] = updated;
    return updated;
  }

  /// Simulates declining an RFQ in demo mode
  static ProviderRfqModel declineRfq(String rfqId) {
    final current = getRfq(rfqId);
    final updated = current.copyWith(
      status: ProviderRfqStatus.declined,
    );
    _modifiedRfqs[rfqId] = updated;
    return updated;
  }

  /// Retrieves the interactive checklist for a project
  static List<ProviderDemoChecklistItem> getChecklist(String projectId) {
    return ProviderDemoData.getChecklistForProject(projectId);
  }

  /// Toggles an item in the demo checklist
  static void toggleChecklistItem(String projectId, String itemId) {
    ProviderDemoData.toggleChecklistItem(projectId, itemId);
  }

  /// Retrieves the active live work session
  static ProviderWorkSessionModel getWorkSession(String projectId) {
    return ProviderDemoData.getWorkSession(projectId);
  }

  /// Retrieves project activities
  static List<ProviderProjectActivityModel> getActivities(String projectId) {
    return ProviderDemoData.getActivities(projectId);
  }

  /// Retrieves completion report
  static ProviderCompletionReportModel getCompletionReport(String projectId) {
    return ProviderDemoData.getCompletionReport(projectId);
  }

  /// Retrieves payment status
  static ProviderPaymentStatusModel getPaymentStatus(String projectId) {
    return ProviderDemoData.getPaymentStatus(projectId);
  }

  /// Retrieves earnings summary
  static ProviderEarningsSummary getEarningsSummary() {
    return ProviderDemoData.earningsSummary;
  }

  /// Retrieves bank accounts
  static List<ProviderBankAccount> getBankAccounts() {
    return ProviderDemoData.bankAccounts;
  }

  /// Retrieves pre-populated verification draft
  static ProviderVerificationDraft getVerificationDraft() {
    return ProviderDemoData.prefilledVerificationDraft;
  }

  /// Retrieves coordinated demo proposal details
  static RfqDetailsModel getProposalDetail(String rfqId) {
    return ProviderProposalDemoData.getProposalDetail(rfqId);
  }

  /// Resets all local modifications
  static void resetAll() {
    _modifiedProjects.clear();
    _modifiedRfqs.clear();
    ProviderDemoData.resetChecklists();
  }
}

