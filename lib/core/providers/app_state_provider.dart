import 'package:adblocker_flutter/core/network/api_result.dart';
import 'package:flutter/material.dart';
import '../../data/models/admin_summary_model.dart';
import '../../data/models/report_model.dart';
import '../../data/models/rules_model.dart';
import '../../data/models/sender_item.dart';
import '../../data/repositories/adblocker_repository.dart';
import '../network/api_client.dart';
import '../storage/preferences_service.dart';

/// Central State Provider for PayamBan Application
class AppStateProvider extends ChangeNotifier {
  final PreferencesService _prefs;
  final AdBlockerRepository _repository;

  bool _isShieldEnabled = true;
  String _filterStrategy = 'auto_block';
  double _sensitivity = 0.75;
  bool _isNotificationsEnabled = true;
  bool _isServerHealthy = false;
  bool _isLoading = false;
  String? _errorMessage;

  RulesModel _rules = const RulesModel(blockedSenders: [], protectedSenders: []);
  AdminSummaryModel? _adminSummary;
  final List<ReportModel> _adminReports = [];

  AppStateProvider(
    this._prefs,
    this._repository,
  ) {
    _loadFromPreferences();
  }

  // Getters
  bool get isShieldEnabled => _isShieldEnabled;
  String get filterStrategy => _filterStrategy;
  double get sensitivity => _sensitivity;
  bool get isNotificationsEnabled => _isNotificationsEnabled;
  bool get isServerHealthy => _isServerHealthy;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RulesModel get rules => _rules;
  List<SenderItem> get blockedSenders => _rules.blockedSenders;
  List<SenderItem> get protectedSenders => _rules.protectedSenders;
  AdminSummaryModel? get adminSummary => _adminSummary;
  List<ReportModel> get adminReports => _adminReports;

  void _loadFromPreferences() {
    _isShieldEnabled = _prefs.isShieldEnabled;
    _filterStrategy = _prefs.filterStrategy;
    _sensitivity = _prefs.sensitivity;
    _isNotificationsEnabled = _prefs.isNotificationsEnabled;

    // Configure ApiClient with stored values
    ApiClient().setBaseUrl(_prefs.apiBaseUrl);
    if (_prefs.adminApiKey != null) {
      ApiClient().setAdminApiKey(_prefs.adminApiKey);
    }
  }

  // --- Shield Toggle ---
  Future<void> toggleShield([bool? explicitValue]) async {
    _isShieldEnabled = explicitValue ?? !_isShieldEnabled;
    await _prefs.setShieldEnabled(_isShieldEnabled);
    notifyListeners();
  }

  // --- Filter Strategy Change ---
  Future<void> setFilterStrategy(String strategy) async {
    _filterStrategy = strategy;
    await _prefs.setFilterStrategy(strategy);
    notifyListeners();
  }

  // --- Sensitivity Change ---
  Future<void> setSensitivity(double value) async {
    _sensitivity = value;
    await _prefs.setSensitivity(value);
    notifyListeners();
  }

  // --- Notifications Toggle ---
  Future<void> toggleNotifications([bool? explicitValue]) async {
    _isNotificationsEnabled = explicitValue ?? !_isNotificationsEnabled;
    await _prefs.setNotificationsEnabled(_isNotificationsEnabled);
    notifyListeners();
  }

  // --- Sync with Backend Server ---
  Future<void> syncRulesAndHealth() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _isServerHealthy = await _repository.checkHealth();
      if (_isServerHealthy) {
        final result = await _repository.getRules();
        if (result case ApiSuccess<RulesModel>(:final data)) {
          _rules = data;
        } else if (result case ApiError<RulesModel>(:final message)) {
          _errorMessage = message;
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Submit Report ---
  Future<ApiResult<ReportModel>> submitReport({
    required String sender,
    String? reason,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final report = await _repository.reportSender(
        sender: sender,
        reason: reason,
      );
      // Refresh rules afterwards
      await syncRulesAndHealth();
      return report;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- Admin Remove Blocked Sender ---
  Future<void> removeBlockedSender(String address) async {
    try {
      await _repository.adminRemoveBlockedSender(address);
      // Optimistically update local list
      final updatedList = _rules.blockedSenders
          .where((s) => s.address != address)
          .toList();
      _rules = RulesModel(
        blockedSenders: updatedList,
        protectedSenders: _rules.protectedSenders,
      );
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // --- Update Base URL & Admin Key ---
  Future<void> updateNetworkConfig({String? baseUrl, String? adminKey}) async {
    if (baseUrl != null) {
      await _prefs.setApiBaseUrl(baseUrl);
      ApiClient().setBaseUrl(baseUrl);
    }
    if (adminKey != null) {
      await _prefs.setAdminApiKey(adminKey);
      ApiClient().setAdminApiKey(adminKey);
    }
    await syncRulesAndHealth();
  }
}
