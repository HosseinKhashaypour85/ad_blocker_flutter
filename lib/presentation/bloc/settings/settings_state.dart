import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final String filterStrategy;
  final double sensitivity;
  final bool isNotificationsEnabled;
  final String apiBaseUrl;
  final String? adminApiKey;
  final bool isSyncing;
  final bool syncSuccess;
  final String? message;

  const SettingsState({
    this.filterStrategy = 'auto_block',
    this.sensitivity = 0.75,
    this.isNotificationsEnabled = true,
    this.apiBaseUrl = '',
    this.adminApiKey,
    this.isSyncing = false,
    this.syncSuccess = false,
    this.message,
  });

  SettingsState copyWith({
    String? filterStrategy,
    double? sensitivity,
    bool? isNotificationsEnabled,
    String? apiBaseUrl,
    String? adminApiKey,
    bool? isSyncing,
    bool? syncSuccess,
    String? message,
    bool clearMessage = false,
  }) {
    return SettingsState(
      filterStrategy: filterStrategy ?? this.filterStrategy,
      sensitivity: sensitivity ?? this.sensitivity,
      isNotificationsEnabled: isNotificationsEnabled ?? this.isNotificationsEnabled,
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      adminApiKey: adminApiKey ?? this.adminApiKey,
      isSyncing: isSyncing ?? this.isSyncing,
      syncSuccess: syncSuccess ?? this.syncSuccess,
      message: clearMessage ? null : (message ?? this.message),
    );
  }

  @override
  List<Object?> get props => [
        filterStrategy,
        sensitivity,
        isNotificationsEnabled,
        apiBaseUrl,
        adminApiKey,
        isSyncing,
        syncSuccess,
        message,
      ];
}
