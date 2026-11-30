import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../config/app_constants.dart';

/// Centralized Preferences Service for persistent app configurations
class PreferencesService {
  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  // --- Shield Status ---
  bool get isShieldEnabled =>
      _prefs.getBool(AppConstants.keyShieldEnabled) ?? AppConfig.defaultShieldEnabled;

  Future<bool> setShieldEnabled(bool value) =>
      _prefs.setBool(AppConstants.keyShieldEnabled, value);

  // --- Filter Strategy (auto_block, notify, report_only) ---
  String get filterStrategy =>
      _prefs.getString(AppConstants.keyFilterStrategy) ?? AppConfig.defaultFilterMode;

  Future<bool> setFilterStrategy(String strategy) =>
      _prefs.setString(AppConstants.keyFilterStrategy, strategy);

  // --- Sensitivity (0.0 to 1.0) ---
  double get sensitivity =>
      _prefs.getDouble(AppConstants.keySensitivity) ?? AppConfig.defaultSensitivity;

  Future<bool> setSensitivity(double value) =>
      _prefs.setDouble(AppConstants.keySensitivity, value);

  // --- Notifications Toggle ---
  bool get isNotificationsEnabled =>
      _prefs.getBool(AppConstants.keyNotificationsEnabled) ??
      AppConfig.defaultNotificationsEnabled;

  Future<bool> setNotificationsEnabled(bool value) =>
      _prefs.setBool(AppConstants.keyNotificationsEnabled, value);

  // --- Admin API Key ---
  String? get adminApiKey => _prefs.getString(AppConstants.keyAdminApiKey);

  Future<bool> setAdminApiKey(String? key) {
    if (key == null || key.trim().isEmpty) {
      return _prefs.remove(AppConstants.keyAdminApiKey);
    }
    return _prefs.setString(AppConstants.keyAdminApiKey, key.trim());
  }

  // --- Custom API Base URL ---
  String get apiBaseUrl {
    final savedUrl = _prefs.getString(AppConstants.keyCustomBaseUrl)?.trim();
    if (savedUrl == null || savedUrl.isEmpty) return AppConfig.defaultBaseUrl;

    // Upgrade installations that still have the old emulator/local default saved.
    final normalizedUrl = savedUrl.replaceAll(RegExp(r'/+$'), '');
    if (normalizedUrl == 'http://10.0.2.2:8080' ||
        normalizedUrl == 'http://localhost:8080') {
      return AppConfig.defaultBaseUrl;
    }
    return savedUrl;
  }

  Future<bool> setApiBaseUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return _prefs.remove(AppConstants.keyCustomBaseUrl);
    }
    return _prefs.setString(AppConstants.keyCustomBaseUrl, url.trim());
  }

  // --- Onboarding Completed ---
  bool get isOnboardingCompleted =>
      _prefs.getBool(AppConstants.keyOnboardingCompleted) ?? false;

  Future<bool> setOnboardingCompleted(bool value) =>
      _prefs.setBool(AppConstants.keyOnboardingCompleted, value);

  // --- Cached Rules / Senders (JSON string cache) ---
  String? get cachedBlockedSendersJson =>
      _prefs.getString(AppConstants.keyCachedBlockedSenders);

  Future<bool> setCachedBlockedSendersJson(String jsonStr) =>
      _prefs.setString(AppConstants.keyCachedBlockedSenders, jsonStr);

  String? get cachedProtectedSendersJson =>
      _prefs.getString(AppConstants.keyCachedProtectedSenders);

  Future<bool> setCachedProtectedSendersJson(String jsonStr) =>
      _prefs.setString(AppConstants.keyCachedProtectedSenders, jsonStr);

  Set<String> get reportedSmsSenders =>
      _prefs.getStringList(AppConstants.keyReportedSmsSenders)?.toSet() ?? <String>{};

  Future<bool> setReportedSmsSenders(Set<String> senders) =>
      _prefs.setStringList(AppConstants.keyReportedSmsSenders, senders.toList());
}
