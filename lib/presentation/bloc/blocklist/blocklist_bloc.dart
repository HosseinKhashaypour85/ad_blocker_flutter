import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/preferences_service.dart';
import '../../../core/services/sms_notification_access.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/network/api_result.dart';
import '../../../core/utils/persian_utils.dart';
import '../../../data/models/sender_item.dart';
import '../../../data/repositories/adblocker_repository.dart';
import 'blocklist_event.dart';
import 'blocklist_state.dart';

class BlocklistBloc extends Bloc<BlocklistEvent, BlocklistState> {
  final AdBlockerRepository _repository;
  final PreferencesService _preferences;

  BlocklistBloc(this._repository, this._preferences) : super(const BlocklistState()) {
    on<LoadBlocklistEvent>(_onLoadBlocklist);
    on<SearchBlocklistEvent>(_onSearchBlocklist);
    on<FilterBlocklistByTypeEvent>(_onFilterBlocklistByType);
    on<AddSenderToBlocklistEvent>(_onAddSenderToBlocklist);
    on<AddSmsSendersToBlocklistEvent>(_onAddSmsSendersToBlocklist);
    on<RemoveSenderFromBlocklistEvent>(_onRemoveSenderFromBlocklist);
    on<DismissToastEvent>(_onDismissToast);
  }

  Future<void> _onLoadBlocklist(
    LoadBlocklistEvent event,
    Emitter<BlocklistState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    final result = await _repository.getBlocklist();

    switch (result) {
      case ApiSuccess<List<SenderItem>>(:final data):
        final senders = _mergeSenders(data, _readCachedSenders());
        await _saveCachedSenders(senders);
        await SmsNotificationAccess.syncBlockedSenders(
          senders.map((item) => item.address),
        );
        final filtered = _applyFilters(senders, state.selectedType, state.searchQuery);
        emit(state.copyWith(
          allSenders: senders,
          filteredSenders: filtered,
          isLoading: false,
        ));

      case ApiError<List<SenderItem>>(:final message, :final isConnectionError):
        final fallback = _readCachedSenders();
        await SmsNotificationAccess.syncBlockedSenders(
          fallback.map((item) => item.address),
        );
        final filtered = _applyFilters(fallback, state.selectedType, state.searchQuery);
        emit(state.copyWith(
          allSenders: fallback,
          filteredSenders: filtered,
          isLoading: false,
          errorMessage: isConnectionError
              ? 'سرور در دسترس نیست. فهرست ذخیره‌شده محلی نمایش داده می‌شود.'
              : message,
        ));
    }
  }

  void _onSearchBlocklist(
    SearchBlocklistEvent event,
    Emitter<BlocklistState> emit,
  ) {
    final filtered = _applyFilters(state.allSenders, state.selectedType, event.query);
    emit(state.copyWith(searchQuery: event.query, filteredSenders: filtered));
  }

  void _onFilterBlocklistByType(
    FilterBlocklistByTypeEvent event,
    Emitter<BlocklistState> emit,
  ) {
    final filtered = _applyFilters(state.allSenders, event.type, state.searchQuery);
    emit(state.copyWith(selectedType: event.type, filteredSenders: filtered));
  }

  Future<void> _onAddSenderToBlocklist(
    AddSenderToBlocklistEvent event,
    Emitter<BlocklistState> emit,
  ) async {
    final newItem = SenderItem(
      address: event.sender.trim(),
      reason: (event.reason?.trim().isNotEmpty == true)
          ? event.reason!.trim()
          : 'مسدودسازی دستی توسط کاربر',
      createdAt: DateTime.now(),
    );

    final adminResult = await _repository.adminAddBlockedSender(event.sender, event.reason);
    final String toastMessage;
    if (adminResult is ApiSuccess) {
      toastMessage = 'شماره ${PersianUtils.formatSenderAddress(event.sender)} به فهرست سراسری اضافه شد.';
    } else {
      final reportResult = await _repository.reportSender(
        sender: event.sender,
        reason: event.reason,
      );
      toastMessage = reportResult is ApiSuccess
          ? 'گزارش ${PersianUtils.formatSenderAddress(event.sender)} برای بررسی و افزودن به فهرست سراسری ارسال شد.'
          : 'شماره به فهرست محلی اضافه شد؛ ارسال گزارش به سرور ناموفق بود.';
    }

    final updated = [
      newItem,
      ...state.allSenders.where((item) => item.address != newItem.address),
    ];
    await _saveCachedSenders(updated);
    await SmsNotificationAccess.syncBlockedSenders(
      updated.map((item) => item.address),
    );
    final filtered = _applyFilters(updated, state.selectedType, state.searchQuery);
    emit(state.copyWith(
      allSenders: updated,
      filteredSenders: filtered,
      toastMessage: toastMessage,
    ));
  }

  Future<void> _onAddSmsSendersToBlocklist(
    AddSmsSendersToBlocklistEvent event,
    Emitter<BlocklistState> emit,
  ) async {
    final cached = _readCachedSenders();
    final existingAddresses = [
      ...state.allSenders,
      ...cached,
    ].map((item) => item.address.toLowerCase()).toSet();
    final newItems = event.senders
        .map((sender) => sender.trim())
        .where((sender) => sender.isNotEmpty && !existingAddresses.contains(sender.toLowerCase()))
        .map((sender) => SenderItem(
              address: sender,
              reason: 'تبلیغاتی شناسایی‌شده در پیامک‌ها',
              createdAt: DateTime.now(),
            ))
        .toList();

    final updated = _mergeSenders([...newItems, ...state.allSenders], cached);
    final pendingLocalReports = updated
        .where((item) => item.reason == 'تبلیغاتی شناسایی‌شده در پیامک‌ها')
        .where((item) => !_preferences.reportedSmsSenders.contains(item.address.toLowerCase()))
        .toList();
    final reports = await Future.wait(
      pendingLocalReports.map((item) => _repository.reportSender(
            sender: item.address,
            reason: 'تبلیغات مزاحم؛ گزارش‌شده با رضایت کاربر پیام‌بان',
          )),
    );

    final reported = _preferences.reportedSmsSenders;
    var sentCount = 0;
    for (var index = 0; index < reports.length; index++) {
      if (reports[index] is ApiSuccess) {
        reported.add(pendingLocalReports[index].address.toLowerCase());
        sentCount++;
      }
    }
    await _preferences.setReportedSmsSenders(reported);
    await _saveCachedSenders(updated);
    await SmsNotificationAccess.syncBlockedSenders(
      updated.map((item) => item.address),
    );

    final toastMessage = pendingLocalReports.isNotEmpty && sentCount == 0
        ? '${newItems.length} سرشماره به فهرست محلی افزوده شد؛ ارسال گزارش به API ناموفق بود و در فعال‌سازی بعدی دوباره تلاش می‌شود.'
        : sentCount > 0
            ? '$sentCount گزارش به API ارسال شد؛ پس از تأیید مدیر، سرشماره‌ها در فهرست سراسری همهٔ کاربران قرار می‌گیرند.'
            : newItems.isNotEmpty
                ? '${newItems.length} سرشماره به فهرست محلی افزوده شد.'
                : 'فرستنده تبلیغاتی جدیدی پیدا نشد.';

    emit(state.copyWith(
      allSenders: updated,
      filteredSenders: _applyFilters(updated, state.selectedType, state.searchQuery),
      toastMessage: toastMessage,
    ));
  }

  List<SenderItem> _readCachedSenders() {
    final json = _preferences.cachedBlockedSendersJson;
    if (json == null) return const [];
    try {
      final decoded = jsonDecode(json) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(SenderItem.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  List<SenderItem> _mergeSenders(
    List<SenderItem> primary,
    List<SenderItem> cached,
  ) {
    final byAddress = <String, SenderItem>{
      for (final item in primary) item.address.toLowerCase(): item,
      for (final item in cached) item.address.toLowerCase(): item,
    };
    return byAddress.values.toList();
  }

  Future<void> _saveCachedSenders(List<SenderItem> senders) {
    return _preferences.setCachedBlockedSendersJson(
      jsonEncode(senders.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _onRemoveSenderFromBlocklist(
    RemoveSenderFromBlocklistEvent event,
    Emitter<BlocklistState> emit,
  ) async {
    // Optimistic update first
    SenderItem? removedItem;
    for (final item in state.allSenders) {
      if (item.address == event.sender) {
        removedItem = item;
        break;
      }
    }
    final updated = state.allSenders.where((s) => s.address != event.sender).toList();
    final filtered = _applyFilters(updated, state.selectedType, state.searchQuery);
    await _saveCachedSenders(updated);
    await SmsNotificationAccess.syncBlockedSenders(
      updated.map((item) => item.address),
    );
    emit(state.copyWith(
      allSenders: updated,
      filteredSenders: filtered,
      toastMessage:
          'شماره ${PersianUtils.formatSenderAddress(event.sender)} با موفقیت از فهرست مسدودها حذف شد.',
    ));

    // SMS-discovered senders are local-only and are never sent to the server.
    if (removedItem?.reason != 'تبلیغاتی شناسایی‌شده در پیامک‌ها') {
      await _repository.adminRemoveBlockedSender(event.sender);
    }
  }

  void _onDismissToast(DismissToastEvent event, Emitter<BlocklistState> emit) {
    emit(state.copyWith(clearToast: true));
  }

  // ─── Filter logic ──────────────────────────────────────────────────────────

  List<SenderItem> _applyFilters(
    List<SenderItem> list,
    SenderType type,
    String query,
  ) {
    var result = list;

    switch (type) {
      case SenderType.all:
        break;
      case SenderType.personal:
        result = result
            .where((s) =>
                s.address.startsWith('09') ||
                s.address.startsWith('+989') ||
                s.address.startsWith('9'))
            .toList();
      case SenderType.commercial:
        result = result
            .where((s) => RegExp(r'^(1000|2000|3000|5000|021|9000)').hasMatch(s.address))
            .toList();
      case SenderType.text:
        result = result
            .where((s) => !RegExp(r'^\d+$').hasMatch(s.address.replaceAll(' ', '')))
            .toList();
    }

    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      result = result.where((s) {
        final addr = s.address.toLowerCase();
        final reason = (s.reason ?? '').toLowerCase();
        return addr.contains(q) || reason.contains(q);
      }).toList();
    }

    return result;
  }


}
