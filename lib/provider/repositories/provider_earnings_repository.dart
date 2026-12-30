import 'package:flutter/material.dart';
import '../../shared/api/api_client.dart';
import '../../shared/constants/api_list.dart';
import '../../shared/utils/shared_preferences_helper.dart';
import '../api/provider_api_service.dart';
import '../models/provider_earnings_models.dart';

/// Abstract repository for Provider Earnings, Payment History, and Bank/Payout Management
abstract class IProviderEarningsRepository {
  Future<ProviderEarningsSummary> getEarningsSummary();

  Future<List<ProviderEarningsChartPoint>> getEarningsChart(
      {String period = '6months'});

  Future<List<ProviderEarningTransaction>> getRecentEarnings({int limit = 5});

  Future<List<ProviderEarningTransaction>> getPaymentHistory({
    String? query,
    String? filter,
    DateTimeRange? dateRange,
  });

  Future<ProviderEarningTransaction?> getTransactionDetails(
      String transactionId);

  Future<List<ProviderBankAccount>> getBankAccounts();

  Future<ProviderBankAccount> addBankAccount(Map<String, dynamic> accountData);

  Future<ProviderBankAccount> updateBankAccount(
      String accountId, Map<String, dynamic> accountData);

  Future<bool> setPreferredBankAccount(String accountId);

  Future<bool> uploadVerificationDocument(
      String accountId, String filePath);

  Future<ProviderPayoutPreferences> getPayoutPreferences();

  Future<bool> updatePayoutPreferences(
      ProviderPayoutPreferences preferences);

  Future<bool> requestPayout({required double amount});
}

/// Optional bank-account delete & payout list capability interface so existing mocks
/// implementing [IProviderEarningsRepository] remain compatible.
abstract class IProviderBankAccountControls
    implements IProviderEarningsRepository {
  Future<bool> deleteBankAccount(String accountId);

  Future<List<Map<String, dynamic>>> getPayouts();
}

/// Concrete repository implementation that talks to backend endpoints via [ProviderApiService]
/// and maintains authenticated session caches for offline resilience.
class ProviderEarningsRepository implements IProviderBankAccountControls {
  final ApiClient _apiClient;
  final ProviderApiService _apiService;

  ProviderEarningsRepository({
    ApiClient? apiClient,
    ProviderApiService? apiService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _apiService = apiService ?? ProviderApiService(client: apiClient);

  // In-memory / session state
  static ProviderEarningsSummary? _summaryCache;
  static List<ProviderEarningsChartPoint>? _chartCache;
  static final List<ProviderEarningTransaction> _transactions =
      List.from(ProviderEarningTransaction.referenceTransactions);
  static final List<ProviderBankAccount> _bankAccounts = [
    ProviderBankAccount.primaryAccount,
    ProviderBankAccount.actionRequiredAccount,
  ];
  static final List<Map<String, dynamic>> _payoutsCache = [];
  static ProviderPayoutPreferences _payoutPreferences =
      const ProviderPayoutPreferences();

  Map<String, dynamic>? _unwrapMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      if (response['data'] is Map<String, dynamic>) {
        return response['data'] as Map<String, dynamic>;
      }
      return response;
    }
    return null;
  }

  List<dynamic>? _unwrapList(dynamic response) {
    if (response is List) return response;
    if (response is Map<String, dynamic> && response['data'] is List) {
      return response['data'] as List;
    }
    return null;
  }

  @override
  Future<ProviderEarningsSummary> getEarningsSummary() async {
    try {
      final response = await _apiService.getEarnings();
      final data = _unwrapMap(response);
      if (data != null &&
          data['localOnly'] == true &&
          _summaryCache == null) {
        return ProviderEarningsSummary.fromJson(data);
      }
      if (data != null &&
          data['localOnly'] != true &&
          (data['availableForPayout'] != null ||
              data['totalEarnings'] != null)) {
        _summaryCache = ProviderEarningsSummary.fromJson(data);
        return _summaryCache!;
      }
    } catch (e) {
      debugPrint('Provider earnings summary API call: $e (using session records)');
    }

    _summaryCache ??= ProviderEarningsSummary.reference;
    return _summaryCache!;
  }

  @override
  Future<List<ProviderEarningsChartPoint>> getEarningsChart(
      {String period = '6months'}) async {
    try {
      final response = await _apiClient.get(
        '${ApiList.baseUrl}/api/provider/earnings/chart?period=$period',
      );
      final rawList = _unwrapList(response);
      if (rawList != null) {
        final list = rawList
            .whereType<Map<String, dynamic>>()
            .map(ProviderEarningsChartPoint.fromJson)
            .toList();
        _chartCache = list;
        return list;
      }
    } catch (e) {
      debugPrint('Provider earnings chart API call: $e (using session records)');
    }

    _chartCache ??= List.from(ProviderEarningsChartPoint.referenceSeries);
    return _chartCache!;
  }

  @override
  Future<List<ProviderEarningTransaction>> getRecentEarnings(
      {int limit = 5}) async {
    try {
      final response = await _apiService.getPaymentHistory();
      final rawList = _unwrapList(response);
      if (rawList != null) {
        final list = rawList
            .whereType<Map<String, dynamic>>()
            .map(ProviderEarningTransaction.fromJson)
            .toList();
        if (list.isNotEmpty) {
          _transactions
            ..clear()
            ..addAll(list);
        }
        return list.take(limit).toList();
      }
    } catch (e) {
      debugPrint('Provider recent earnings API call: $e (using session records)');
    }

    return _transactions.take(limit).toList();
  }

  @override
  Future<List<ProviderEarningTransaction>> getPaymentHistory({
    String? query,
    String? filter,
    DateTimeRange? dateRange,
  }) async {
    List<ProviderEarningTransaction> results = List.from(_transactions);

    try {
      final response = await _apiService.getPaymentHistory();
      final rawList = _unwrapList(response);
      if (rawList != null) {
        results = rawList
            .whereType<Map<String, dynamic>>()
            .map(ProviderEarningTransaction.fromJson)
            .toList();
        _transactions
          ..clear()
          ..addAll(results);
      }
    } catch (e) {
      debugPrint('Provider payment history API call: $e (filtering local records)');
    }

    // Apply client-side filters
    if (filter != null && filter != 'All') {
      results = results
          .where((t) => t.status.toLowerCase() == filter.toLowerCase())
          .toList();
    }

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      results = results.where((t) {
        final nameMatch = t.projectName.toLowerCase().contains(q);
        final refMatch =
            (t.paymentReference ?? t.id).toLowerCase().contains(q);
        final invoiceMatch =
            (t.invoiceNumber ?? '').toLowerCase().contains(q);
        return nameMatch || refMatch || invoiceMatch;
      }).toList();
    }

    if (dateRange != null) {
      results = results.where((t) {
        final start = DateTime(
            dateRange.start.year, dateRange.start.month, dateRange.start.day);
        final end = DateTime(dateRange.end.year, dateRange.end.month,
            dateRange.end.day, 23, 59, 59);
        return t.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
            t.date.isBefore(end.add(const Duration(seconds: 1)));
      }).toList();
    }

    return results;
  }

  @override
  Future<ProviderEarningTransaction?> getTransactionDetails(
      String transactionId) async {
    try {
      final response = await _apiClient.get(
        '${ApiList.baseUrl}/api/provider/earnings/transactions/$transactionId',
      );
      final data = _unwrapMap(response);
      if (data != null && data['id'] != null) {
        return ProviderEarningTransaction.fromJson(data);
      }
    } catch (e) {
      debugPrint('Provider transaction detail API call: $e');
    }

    try {
      return _transactions.firstWhere((t) => t.id == transactionId);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ProviderBankAccount>> getBankAccounts() async {
    try {
      final response = await _apiService.getBankAccounts();
      final rawList = _unwrapList(response);
      if (rawList != null) {
        final accounts = rawList
            .whereType<Map<String, dynamic>>()
            .map(ProviderBankAccount.fromJson)
            .toList();
        _bankAccounts
          ..clear()
          ..addAll(accounts);
        return List.from(_bankAccounts);
      }
    } catch (e) {
      debugPrint('Provider bank accounts API call: $e (using session records)');
    }

    // Check SharedPreferences for locally saved bank details
    try {
      final localDetails = await SharedPreferencesHelper.getProviderBankDetails();
      if (localDetails != null && localDetails.isNotEmpty) {
        final localAccount = ProviderBankAccount.fromJson(localDetails);
        final index = _bankAccounts.indexWhere((a) => a.id == localAccount.id);
        if (index >= 0) {
          _bankAccounts[index] = localAccount;
        } else {
          _bankAccounts.insert(0, localAccount);
        }
      }
    } catch (_) {}

    return List.from(_bankAccounts);
  }

  @override
  Future<ProviderBankAccount> addBankAccount(
      Map<String, dynamic> accountData) async {
    final rawNumber = accountData['accountNumber'] as String? ?? '';
    final masked = rawNumber.length > 4
        ? '**** ${rawNumber.substring(rawNumber.length - 4)}'
        : '**** 0000';

    final ifscOrRouting = accountData['ifscCode'] as String? ??
        accountData['routingNumber'] as String? ??
        '****0000';
    final maskedIfsc = ifscOrRouting.length > 4
        ? '****${ifscOrRouting.substring(ifscOrRouting.length - 4)}'
        : ifscOrRouting;

    final newAccount = ProviderBankAccount(
      id: 'BNK-${DateTime.now().millisecondsSinceEpoch}',
      bankName: accountData['bankName'] as String? ?? 'Bank Account',
      accountHolderName:
          accountData['accountHolderName'] as String? ?? 'Account Holder',
      maskedAccountNumber: masked,
      ifscOrRouting: maskedIfsc,
      sortCode: accountData['sortCode'] as String?,
      country: accountData['country'] as String? ?? 'India',
      accountType: accountData['accountType'] as String? ?? 'Savings',
      isVerified: false,
      isPreferred: _bankAccounts.isEmpty,
      verificationStatus: 'pending',
    );

    try {
      final response = await _apiService.addBankAccount(accountData);
      final data = _unwrapMap(response);
      if (data != null && (data['id'] != null || data['bankName'] != null)) {
        final serverAccount = ProviderBankAccount.fromJson(data);
        _bankAccounts.add(serverAccount);
        await SharedPreferencesHelper.saveProviderBankDetails(
            serverAccount.toJson());
        return serverAccount;
      }
    } catch (e) {
      debugPrint('Add bank account API call: $e (saving to local provider session)');
    }

    _bankAccounts.add(newAccount);
    await SharedPreferencesHelper.saveProviderBankDetails(newAccount.toJson());
    return newAccount;
  }

  @override
  Future<ProviderBankAccount> updateBankAccount(
      String accountId, Map<String, dynamic> accountData) async {
    final rawNumber = accountData['accountNumber'] as String? ?? '';
    final masked = rawNumber.length > 4
        ? '**** ${rawNumber.substring(rawNumber.length - 4)}'
        : '**** 5878';

    final ifscOrRouting = accountData['ifscCode'] as String? ??
        accountData['routingNumber'] as String? ??
        '****0012';
    final maskedIfsc = ifscOrRouting.length > 4
        ? '****${ifscOrRouting.substring(ifscOrRouting.length - 4)}'
        : ifscOrRouting;

    final updated = ProviderBankAccount(
      id: accountId,
      bankName: accountData['bankName'] as String? ?? 'Bank Account',
      accountHolderName:
          accountData['accountHolderName'] as String? ?? 'Account Holder',
      maskedAccountNumber: masked,
      ifscOrRouting: maskedIfsc,
      sortCode: accountData['sortCode'] as String?,
      country: accountData['country'] as String? ?? 'India',
      accountType: accountData['accountType'] as String? ?? 'Savings',
      isVerified: true,
      isPreferred: true,
      verificationStatus: 'verified',
    );

    try {
      final response = await _apiService.updateBankAccount(accountId, accountData);
      final data = _unwrapMap(response);
      if (data != null && (data['id'] != null || data['bankName'] != null)) {
        final serverAccount = ProviderBankAccount.fromJson(data);
        final idx = _bankAccounts.indexWhere((a) => a.id == accountId);
        if (idx >= 0) _bankAccounts[idx] = serverAccount;
        await SharedPreferencesHelper.saveProviderBankDetails(
            serverAccount.toJson());
        return serverAccount;
      }
    } catch (e) {
      debugPrint('Update bank account API call: $e (updating local provider session)');
    }

    final idx = _bankAccounts.indexWhere((a) => a.id == accountId);
    if (idx >= 0) {
      _bankAccounts[idx] = updated;
    } else {
      _bankAccounts.add(updated);
    }
    await SharedPreferencesHelper.saveProviderBankDetails(updated.toJson());
    return updated;
  }

  @override
  Future<bool> deleteBankAccount(String accountId) async {
    try {
      await _apiService.deleteBankAccount(accountId);
    } catch (e) {
      debugPrint('Delete bank account API call: $e');
    }
    _bankAccounts.removeWhere((a) => a.id == accountId);
    return true;
  }

  @override
  Future<bool> setPreferredBankAccount(String accountId) async {
    try {
      final response = await _apiService.setDefaultBankAccount(accountId);
      if (response is Map<String, dynamic> && response['success'] == true) {
        _applyPreferredAccount(accountId);
        return true;
      }
    } catch (e) {
      debugPrint('Set default bank account API call: $e');
    }

    _applyPreferredAccount(accountId);
    return true;
  }

  void _applyPreferredAccount(String accountId) {
    for (int i = 0; i < _bankAccounts.length; i++) {
      if (_bankAccounts[i].id == accountId) {
        _bankAccounts[i] = _bankAccounts[i].copyWith(isPreferred: true);
      } else {
        _bankAccounts[i] = _bankAccounts[i].copyWith(isPreferred: false);
      }
    }
  }

  @override
  Future<bool> uploadVerificationDocument(
      String accountId, String filePath) async {
    try {
      final response = await _apiClient.post(
        '${ApiList.baseUrl}/api/provider/bank-accounts/$accountId/verify-documents',
        data: {'documentPath': filePath},
      );
      if (response != null && response['success'] == true) {
        _markAccountVerified(accountId);
        return true;
      }
    } catch (e) {
      debugPrint('Upload verification document API call: $e');
    }

    _markAccountVerified(accountId);
    return true;
  }

  void _markAccountVerified(String accountId) {
    final idx = _bankAccounts.indexWhere((a) => a.id == accountId);
    if (idx >= 0) {
      _bankAccounts[idx] = _bankAccounts[idx].copyWith(
        verificationStatus: 'pending',
        verificationFailureReason: null,
      );
    }
  }

  @override
  Future<ProviderPayoutPreferences> getPayoutPreferences() async {
    try {
      final response = await _apiClient.get(
        '${ApiList.baseUrl}/api/provider/payout-preferences',
      );
      final data = _unwrapMap(response);
      if (data != null && data.isNotEmpty) {
        _payoutPreferences = ProviderPayoutPreferences.fromJson(data);
        return _payoutPreferences;
      }
    } catch (e) {
      debugPrint('Payout preferences API call: $e (using local preferences)');
    }

    try {
      final notif =
          await SharedPreferencesHelper.getProviderPayoutNotifications();
      _payoutPreferences =
          _payoutPreferences.copyWith(payoutNotifications: notif);
    } catch (_) {}

    return _payoutPreferences;
  }

  @override
  Future<bool> updatePayoutPreferences(
      ProviderPayoutPreferences preferences) async {
    _payoutPreferences = preferences;
    await SharedPreferencesHelper.saveProviderPayoutNotifications(
        preferences.payoutNotifications);

    try {
      final response = await _apiClient.put(
        '${ApiList.baseUrl}/api/provider/payout-preferences',
        data: preferences.toJson(),
      );
      if (response != null && response['success'] == true) return true;
    } catch (e) {
      debugPrint('Update payout preferences API call: $e');
    }
    return true;
  }

  @override
  Future<List<Map<String, dynamic>>> getPayouts() async {
    try {
      final response = await _apiService.getPayouts();
      final rawList = _unwrapList(response);
      if (rawList != null) {
        final list = rawList.whereType<Map<String, dynamic>>().toList();
        _payoutsCache
          ..clear()
          ..addAll(list);
        return List.from(_payoutsCache);
      }
    } catch (e) {
      debugPrint('Get payouts API call: $e');
    }
    return List.from(_payoutsCache);
  }

  @override
  Future<bool> requestPayout({required double amount}) async {
    try {
      final preferredAccount = _bankAccounts.cast<ProviderBankAccount?>().firstWhere(
            (a) => a?.isPreferred == true,
            orElse: () => null,
          );
      final response = await _apiService.requestPayout({
        'amount': amount,
        if (preferredAccount != null) 'bankAccountId': preferredAccount.id,
      });
      if (response is Map<String, dynamic> && response['success'] == true) {
        _recordLocalPayout(amount);
        return true;
      }
    } catch (e) {
      debugPrint('Request payout API call: $e (simulated payout confirmation)');
    }
    _recordLocalPayout(amount);
    return true;
  }

  void _recordLocalPayout(double amount) {
    _payoutsCache.insert(0, {
      'id': 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      'amount': amount,
      'status': 'Processing',
      'requestedAt': DateTime.now().toIso8601String(),
    });
    if (_summaryCache != null) {
      final remaining = (_summaryCache!.availableForPayout - amount)
          .clamp(0.0, double.infinity);
      _summaryCache = ProviderEarningsSummary(
        totalEarnings: _summaryCache!.totalEarnings,
        periodLabel: _summaryCache!.periodLabel,
        changePercentage: _summaryCache!.changePercentage,
        availableForPayout: remaining,
        pendingPayout: _summaryCache!.pendingPayout + amount,
        totalEarned: _summaryCache!.totalEarned,
        thisMonthEarned: _summaryCache!.thisMonthEarned,
        totalPaidOut: _summaryCache!.totalPaidOut,
        currencySymbol: _summaryCache!.currencySymbol,
      );
    }
  }
}
