import 'sender_item.dart';

/// Response model for GET /v1/rules
/// Client must prioritize protected senders over blocked senders.
class RulesModel {
  final List<SenderItem> blockedSenders;
  final List<SenderItem> protectedSenders;

  const RulesModel({
    required this.blockedSenders,
    required this.protectedSenders,
  });

  factory RulesModel.fromJson(Map<String, dynamic> json) {
    return RulesModel(
      blockedSenders: (json['blocked_senders'] as List<dynamic>?)
              ?.map((e) => SenderItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      protectedSenders: (json['protected_senders'] as List<dynamic>?)
              ?.map((e) => SenderItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'blocked_senders': blockedSenders.map((e) => e.toJson()).toList(),
      'protected_senders': protectedSenders.map((e) => e.toJson()).toList(),
    };
  }
}
