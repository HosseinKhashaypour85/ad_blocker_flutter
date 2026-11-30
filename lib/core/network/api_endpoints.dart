/// AdBlocker API Endpoints
/// According to the official API specification at:
/// https://github.com/HosseinKhashaypour85/ad_blocker_api_docs
class ApiEndpoints {
  ApiEndpoints._();

  // Public Endpoints (No Admin Key Required)
  static const String healthz = '/healthz';
  static const String blocklist = '/v1/blocklist';
  static const String rules = '/v1/rules';
  static const String reports = '/v1/reports';

  // Admin Endpoints (Require Authorization: Bearer <ADMIN_API_KEY>)
  static const String adminSummary = '/v1/admin/summary';
  static const String adminReports = '/v1/admin/reports';

  static String adminReport(int id) => '/v1/admin/reports/$id';

  static const String adminAudit = '/v1/admin/audit';
  static const String adminSettings = '/v1/admin/settings';
  static const String adminBlocklist = '/v1/admin/blocklist';

  static String adminBlocklistSender(String sender) =>
      '/v1/admin/blocklist/${Uri.encodeComponent(sender.trim())}';

  static const String adminProtectedSenders = '/v1/admin/protected-senders';

  static String adminProtectedSender(String sender) =>
      '/v1/admin/protected-senders/${Uri.encodeComponent(sender.trim())}';
}
