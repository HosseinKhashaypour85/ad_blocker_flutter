/// Application Constants and Enums
class AppConstants {
  AppConstants._();

  // Storage Keys for SharedPreferences
  static const String keyShieldEnabled = 'shield_enabled';
  static const String keyFilterStrategy = 'filter_strategy';
  static const String keySensitivity = 'filter_sensitivity';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyAdminApiKey = 'admin_api_key';
  static const String keyCustomBaseUrl = 'custom_base_url';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  static const String keyCachedBlockedSenders = 'cached_blocked_senders';
  static const String keyCachedProtectedSenders = 'cached_protected_senders';
  static const String keyReportedSmsSenders = 'reported_sms_senders';

  // Iranian Phone & Header Regular Expressions
  static final RegExp personalMobileRegex = RegExp(r'^(\+98|0)?9\d{9}$');
  static final RegExp commercialHeaderRegex = RegExp(r'^(1000|2000|3000|5000|021|9000)\d+$');
}

/// Category types for reporting suspicious senders
enum ViolationCategory {
  phishing(
    key: 'phishing',
    titleFa: 'پیامک فیشینگ و کلاهبرداری',
    subtitleFa: 'درخواست رمز پویا، حساب ابلاغیه قضایی و ...',
  ),
  spam(
    key: 'spam',
    titleFa: 'تبلیغات انبوه مزاحم / تجاری',
    subtitleFa: 'تبلیغات مکرر خارج از چارچوب و بدون مجوز',
  ),
  nightSpam(
    key: 'night_spam',
    titleFa: 'پیام‌های شبانه و بدون مجوز',
    subtitleFa: 'ارسال پیام در ساعات غیرمجاز (۲۲ الی ۸)',
  ),
  other(
    key: 'other',
    titleFa: 'سایر تخلفات و پیامک‌های ناشناس',
    subtitleFa: 'گزارش تخلف با توضیحات تکمیلی',
  );

  final String key;
  final String titleFa;
  final String subtitleFa;

  const ViolationCategory({
    required this.key,
    required this.titleFa,
    required this.subtitleFa,
  });
}

/// Sender classification for filter tabs in Blocklist
enum SenderType {
  all(labelFa: 'همه', key: 'all'),
  personal(labelFa: 'سیم‌کارت شخصی', key: 'personal'),
  commercial(labelFa: 'سرشماره‌های تجاری', key: 'commercial'),
  text(labelFa: 'متنی و بدون شماره', key: 'text');

  final String labelFa;
  final String key;

  const SenderType({required this.labelFa, required this.key});
}

/// Report Status according to API Documentation
enum ReportStatus {
  newReport('new', 'جدید'),
  reviewing('reviewing', 'در حال بررسی'),
  blocked('blocked', 'مسدود شده'),
  rejected('rejected', 'رد شده');

  final String value;
  final String labelFa;

  const ReportStatus(this.value, this.labelFa);

  static ReportStatus fromString(String val) {
    return ReportStatus.values.firstWhere(
      (e) => e.value == val,
      orElse: () => ReportStatus.newReport,
    );
  }
}
