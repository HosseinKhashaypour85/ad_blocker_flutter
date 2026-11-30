import '../../core/config/app_constants.dart';

/// Request payload for POST /v1/reports
class CreateReportRequest {
  final String sender;
  final String? reason;

  const CreateReportRequest({
    required this.sender,
    this.reason,
  });

  Map<String, dynamic> toJson() {
    return {
      'sender': sender.trim(),
      if (reason != null && reason!.trim().isNotEmpty) 'reason': reason!.trim(),
    };
  }
}

/// Report item returned from API (POST /v1/reports, GET /v1/admin/reports, PATCH /v1/admin/reports/{id})
class ReportModel {
  final int id;
  final String sender;
  final String? reason;
  final DateTime? createdAt;
  final ReportStatus status;

  const ReportModel({
    required this.id,
    required this.sender,
    this.reason,
    this.createdAt,
    this.status = ReportStatus.newReport,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'] as int? ?? 0,
      sender: json['sender'] as String? ?? '',
      reason: json['reason'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      status: json['status'] != null
          ? ReportStatus.fromString(json['status'] as String)
          : ReportStatus.newReport,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      'status': status.value,
    };
  }
}
