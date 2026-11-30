import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {
  const LoadSettingsEvent();
}

class ChangeFilterStrategyEvent extends SettingsEvent {
  final String strategy;

  const ChangeFilterStrategyEvent(this.strategy);

  @override
  List<Object?> get props => [strategy];
}

class ChangeSensitivityEvent extends SettingsEvent {
  final double sensitivity;

  const ChangeSensitivityEvent(this.sensitivity);

  @override
  List<Object?> get props => [sensitivity];
}

class ToggleNotificationsSettingEvent extends SettingsEvent {
  final bool enabled;

  const ToggleNotificationsSettingEvent(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

class UpdateApiConfigEvent extends SettingsEvent {
  final String? baseUrl;
  final String? adminKey;

  const UpdateApiConfigEvent({this.baseUrl, this.adminKey});

  @override
  List<Object?> get props => [baseUrl, adminKey];
}

class SyncRulesWithServerEvent extends SettingsEvent {
  const SyncRulesWithServerEvent();
}
