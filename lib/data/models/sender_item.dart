/// Represents a sender in the blocklist or protected list
class SenderItem {
  final String address;
  final String? reason;
  final DateTime? createdAt;

  const SenderItem({
    required this.address,
    this.reason,
    this.createdAt,
  });

  factory SenderItem.fromJson(Map<String, dynamic> json) {
    return SenderItem(
      address: json['address'] as String? ?? json['sender'] as String? ?? '',
      reason: json['reason'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'address': address,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  // To be used for POST /v1/admin/blocklist or POST /v1/admin/protected-senders
  Map<String, dynamic> toRequestJson() {
    return {
      'sender': address.trim(),
      if (reason != null && reason!.trim().isNotEmpty) 'reason': reason!.trim(),
    };
  }
}
