import 'package:equatable/equatable.dart';

class ShieldState extends Equatable {
  final bool isShieldEnabled;
  final bool isServerHealthy;
  final bool isLoading;
  final int blockedTodayCount;
  final int activeSendersCount;
  final double accuracyPercentage;
  final String? errorMessage;

  const ShieldState({
    this.isShieldEnabled = true,
    this.isServerHealthy = false,
    this.isLoading = false,
    this.blockedTodayCount = 24,
    this.activeSendersCount = 184,
    this.accuracyPercentage = 99.8,
    this.errorMessage,
  });

  ShieldState copyWith({
    bool? isShieldEnabled,
    bool? isServerHealthy,
    bool? isLoading,
    int? blockedTodayCount,
    int? activeSendersCount,
    double? accuracyPercentage,
    String? errorMessage,
  }) {
    return ShieldState(
      isShieldEnabled: isShieldEnabled ?? this.isShieldEnabled,
      isServerHealthy: isServerHealthy ?? this.isServerHealthy,
      isLoading: isLoading ?? this.isLoading,
      blockedTodayCount: blockedTodayCount ?? this.blockedTodayCount,
      activeSendersCount: activeSendersCount ?? this.activeSendersCount,
      accuracyPercentage: accuracyPercentage ?? this.accuracyPercentage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isShieldEnabled,
        isServerHealthy,
        isLoading,
        blockedTodayCount,
        activeSendersCount,
        accuracyPercentage,
        errorMessage,
      ];
}
