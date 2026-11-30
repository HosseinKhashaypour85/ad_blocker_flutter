import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/services/sms_notification_access.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../data/repositories/adblocker_repository.dart';
import 'shield_event.dart';
import 'shield_state.dart';

class ShieldBloc extends Bloc<ShieldEvent, ShieldState> {
  final PreferencesService _prefs;
  final AdBlockerRepository _repository;
  StreamSubscription<bool>? _connectivitySub;

  ShieldBloc(
    this._prefs,
    this._repository,
  ) : super(ShieldState(isShieldEnabled: _prefs.isShieldEnabled)) {
    on<LoadShieldStatusEvent>(_onLoadShieldStatus);
    on<ToggleShieldEvent>(_onToggleShield);
    on<CheckServerHealthEvent>(_onCheckServerHealth);
    on<_ServerStatusChangedEvent>(_onServerStatusChanged);

    // Subscribe to live connectivity stream
    _connectivitySub = ConnectivityService().statusStream.listen((healthy) {
      if (!isClosed) add(_ServerStatusChangedEvent(healthy));
    });
  }

  Future<void> _onLoadShieldStatus(
    LoadShieldStatusEvent event,
    Emitter<ShieldState> emit,
  ) async {
    final enabled = _prefs.isShieldEnabled;
    await SmsNotificationAccess.setShieldEnabled(enabled);
    emit(state.copyWith(isShieldEnabled: enabled));
    add(const CheckServerHealthEvent());
  }

  Future<void> _onToggleShield(
    ToggleShieldEvent event,
    Emitter<ShieldState> emit,
  ) async {
    final newValue = event.explicitValue ?? !state.isShieldEnabled;
    await _prefs.setShieldEnabled(newValue);
    await SmsNotificationAccess.setShieldEnabled(newValue);
    emit(state.copyWith(isShieldEnabled: newValue));
  }

  Future<void> _onCheckServerHealth(
    CheckServerHealthEvent event,
    Emitter<ShieldState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    final healthy = await _repository.checkHealth();
    emit(state.copyWith(
      isServerHealthy: healthy,
      isLoading: false,
      errorMessage: healthy ? null : 'سرور در دسترس نیست. اتصال را بررسی کنید.',
    ));
  }

  void _onServerStatusChanged(
    _ServerStatusChangedEvent event,
    Emitter<ShieldState> emit,
  ) {
    emit(state.copyWith(
      isServerHealthy: event.healthy,
      errorMessage: event.healthy ? null : state.errorMessage,
    ));
  }

  @override
  Future<void> close() {
    _connectivitySub?.cancel();
    return super.close();
  }
}

/// Internal event for connectivity stream updates
class _ServerStatusChangedEvent extends ShieldEvent {
  final bool healthy;

  const _ServerStatusChangedEvent(this.healthy);
}
