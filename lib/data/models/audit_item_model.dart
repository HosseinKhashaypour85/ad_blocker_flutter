/// Response model for GET /v1/admin/audit
class AuditItemModel {
  final int id;
  final String action;
  final String target;
  final String details;
  final DateTime? createdAt;

  const AuditItemModel({
    required this.id,
    required this.action,
    required this.target,
    required this.details,
    this.createdAt,
  });

  factory AuditItemModel.fromJson(Map<String, dynamic> json) {
    return AuditItemModel(
      id: json['id'] as int? ?? 0,
      action: json['action'] as String? ?? '',
      target: json['target'] as String? ?? '',
      details: json['details'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'action': action,
      'target': target,
      'details': details,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}
