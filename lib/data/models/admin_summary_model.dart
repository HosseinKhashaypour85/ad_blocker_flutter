/// Response model for GET /v1/admin/summary
class AdminSummaryModel {
  final int totalReports;
  final int newReports;
  final int blockedSenders;
  final int protectedSenders;

  const AdminSummaryModel({
    required this.totalReports,
    required this.newReports,
    required this.blockedSenders,
    required this.protectedSenders,
  });

  factory AdminSummaryModel.fromJson(Map<String, dynamic> json) {
    return AdminSummaryModel(
      totalReports: json['total_reports'] as int? ?? 0,
      newReports: json['new_reports'] as int? ?? 0,
      blockedSenders: json['blocked_senders'] as int? ?? 0,
      protectedSenders: json['protected_senders'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_reports': totalReports,
      'new_reports': newReports,
      'blocked_senders': blockedSenders,
      'protected_senders': protectedSenders,
    };
  }
}
