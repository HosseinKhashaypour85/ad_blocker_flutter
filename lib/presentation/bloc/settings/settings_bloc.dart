import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../data/repositories/adblocker_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final PreferencesService _prefs;
  final AdBlockerRepository _repository;

  SettingsBloc(
    this._prefs,
    this._repository,
  ) : super(SettingsState(
          filterStrategy: _prefs.filterStrategy,
          sensitivity: _prefs.sensitivity,
          isNotificationsEnabled: _prefs.isNotificationsEnabled,
          apiBaseUrl: _prefs.apiBaseUrl,
          adminApiKey: _prefs.adminApiKey,
        )) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<ChangeFilterStrategyEvent>(_onChangeFilterStrategy);
    on<ChangeSensitivityEvent>(_onChangeSensitivity);
    on<ToggleNotificationsSettingEvent>(_onToggleNotifications);
    on<UpdateApiConfigEvent>(_onUpdateApiConfig);
    on<SyncRulesWithServerEvent>(_onSyncRules);
  }

  void _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(
      filterStrategy: _prefs.filterStrategy,
      sensitivity: _prefs.sensitivity,
      isNotificationsEnabled: _prefs.isNotificationsEnabled,
      apiBaseUrl: _prefs.apiBaseUrl,
      adminApiKey: _prefs.adminApiKey,
    ));
  }

  Future<void> _onChangeFilterStrategy(
    ChangeFilterStrategyEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await _prefs.setFilterStrategy(event.strategy);
    emit(state.copyWith(
      filterStrategy: event.strategy,
      message: 'رفتار پالایش هوشمند ذخیره شد.',
    ));
  }

  Future<void> _onChangeSensitivity(
    ChangeSensitivityEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await _prefs.setSensitivity(event.sensitivity);
    emit(state.copyWith(
      sensitivity: event.sensitivity,
      message: 'میزان حساسیت هوش مصنوعی به‌روزرسانی شد.',
    ));
  }

  Future<void> _onToggleNotifications(
    ToggleNotificationsSettingEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await _prefs.setNotificationsEnabled(event.enabled);
    emit(state.copyWith(
      isNotificationsEnabled: event.enabled,
      message: event.enabled ? 'اعلان‌ها فعال شدند.' : 'اعلان‌ها غیرفعال شدند.',
    ));
  }

  Future<void> _onUpdateApiConfig(
    UpdateApiConfigEvent event,
    Emitter<SettingsState> emit,
  ) async {
    if (event.baseUrl != null) {
      await _prefs.setApiBaseUrl(event.baseUrl);
      ApiClient().setBaseUrl(event.baseUrl!);
    }
    if (event.adminKey != null) {
      await _prefs.setAdminApiKey(event.adminKey);
      ApiClient().setAdminApiKey(event.adminKey);
    }
    emit(state.copyWith(
      apiBaseUrl: _prefs.apiBaseUrl,
      adminApiKey: _prefs.adminApiKey,
      message: 'تنظیمات اتصال به سرور ذخیره شد.',
    ));
  }

  Future<void> _onSyncRules(
    SyncRulesWithServerEvent event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isSyncing: true, clearMessage: true));
    try {
      final healthy = await _repository.checkHealth();
      if (healthy) {
        await _repository.getRules();
        emit(state.copyWith(
          isSyncing: false,
          syncSuccess: true,
          message: 'قواعد مسدودسازی با موفقیت از سرور مرکزی همگام شد.',
        ));
      } else {
        emit(state.copyWith(
          isSyncing: false,
          syncSuccess: false,
          message: 'سرور در دسترس نیست یا پایگاه‌داده موقتاً قطع است.',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isSyncing: false,
        syncSuccess: false,
        message: 'خطا در ارتباط با سرور: $e',
      ));
    }
  }
}
