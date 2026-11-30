/// Centralized Application Configuration
/// Handles environment settings, API URLs, timeouts, and system defaults.
class AppConfig {
  AppConfig._();

  static const String appName = 'پیام‌بان';
  static const String appNameEn = 'PayamBan';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String engineVersion = '3.2'; // AI Engine version shown in designs

  /// Default API Base URL for all platforms.
  static const String defaultBaseUrl = 'https://payamban.jorluma.ir';

  /// Network Timeouts (milliseconds)
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  /// API Payload Constraints (as documented in API Specs)
  static const int maxSenderByteLength = 64;
  static const int maxReasonByteLength = 500;
  static const int maxSettingsSizeBytes = 16 * 1024; // 16 KB

  /// Default Filter Strategy Settings
  static const double defaultSensitivity = 0.75;
  static const bool defaultShieldEnabled = false;
  static const bool defaultNotificationsEnabled = true;
  static const String defaultFilterMode = 'auto_block'; // auto_block, notify, report_only
}
