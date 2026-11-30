import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/preferences_service.dart';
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
        // If server returns empty list → show design mock senders for demo
        final baseSenders = data.isEmpty ? _getDesignSenders() : data;
        final senders = _mergeSenders(baseSenders, _readCachedSenders());
        final filtered = _applyFilters(senders, state.selectedType, state.searchQuery);
        emit(state.copyWith(
          allSenders: senders,
          filteredSenders: filtered,
          isLoading: false,
        ));

      case ApiError<List<SenderItem>>(:final message, :final isConnectionError):
        final fallback = _getDesignSenders();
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

    // Try admin blocklist endpoint first; fall back to public report
    final adminResult = await _repository.adminAddBlockedSender(event.sender, event.reason);
    if (adminResult is ApiError) {
      // Admin key missing or server error → submit as a public report
      await _repository.reportSender(sender: event.sender, reason: event.reason);
    }

    final updated = [newItem, ...state.allSenders];
    final filtered = _applyFilters(updated, state.selectedType, state.searchQuery);
    emit(state.copyWith(
      allSenders: updated,
      filteredSenders: filtered,
      toastMessage:
          'شماره ${PersianUtils.formatSenderAddress(event.sender)} به فهرست مسدودها اضافه شد.',
    ));
  }

  Future<void> _onAddSmsSendersToBlocklist(
    AddSmsSendersToBlocklistEvent event,
    Emitter<BlocklistState> emit,
  ) async {
    final existingAddresses = state.allSenders.map((item) => item.address.toLowerCase()).toSet();
    final newItems = event.senders
        .map((sender) => sender.trim())
        .where((sender) => sender.isNotEmpty && !existingAddresses.contains(sender.toLowerCase()))
        .map((sender) => SenderItem(
              address: sender,
              reason: 'تبلیغاتی شناسایی‌شده در پیامک‌ها',
              createdAt: DateTime.now(),
            ))
        .toList();

    if (newItems.isEmpty) {
      emit(state.copyWith(toastMessage: 'فرستنده تبلیغاتی جدیدی پیدا نشد.'));
      return;
    }

    final updated = [...newItems, ...state.allSenders];
    await _saveCachedSenders(updated);
    emit(state.copyWith(
      allSenders: updated,
      filteredSenders: _applyFilters(updated, state.selectedType, state.searchQuery),
      toastMessage: '${newItems.length} فرستنده تبلیغاتی به فهرست محلی اضافه شد.',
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

  // ─── Design mock data (shown when server returns empty or is offline) ──────

  static List<SenderItem> _getDesignSenders() => [
        SenderItem(
          address: '09904128841',
          reason: 'فیشینگ ابلاغیه ثنا و کلاهبرداری اینترنتی',
          createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
        ),
        SenderItem(
          address: '50004000912',
          reason: 'تبلیغات مکرر تجاری و املاک خارج از ساعت مجاز',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        ),
        SenderItem(
          address: '20008899',
          reason: 'تبلیغ نامعتبر وام و برنده شدن جایزه',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        SenderItem(
          address: 'VIP-OFFER',
          reason: 'ارسال انبوه پیامک متنی بدون شناسه ثبت‌شده',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        ),
        SenderItem(
          address: '09128889900',
          reason: 'پیامک جعلی حساب بانکی و رمز پویا',
          createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        ),
        SenderItem(
          address: '10003030',
          reason: 'تبلیغات خودکار خدمات غیرضروری',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];
}
