import 'package:flutter_test/flutter_test.dart';
import 'package:adblocker_flutter/core/config/app_config.dart';
import 'package:adblocker_flutter/core/config/app_constants.dart';
import 'package:adblocker_flutter/core/network/api_endpoints.dart';
import 'package:adblocker_flutter/data/models/sender_item.dart';
import 'package:adblocker_flutter/data/repositories/adblocker_repository.dart';
import 'package:adblocker_flutter/presentation/bloc/blocklist/blocklist_bloc.dart';
import 'package:adblocker_flutter/presentation/bloc/blocklist/blocklist_event.dart';
import 'package:adblocker_flutter/presentation/bloc/report/report_bloc.dart';
import 'package:adblocker_flutter/presentation/bloc/report/report_event.dart';

void main() {
  test('App configuration and model verification test', () {
    expect(AppConfig.appName, 'پیام‌بان');
    expect(ApiEndpoints.healthz, '/healthz');
    expect(ApiEndpoints.blocklist, '/v1/blocklist');
    expect(ApiEndpoints.rules, '/v1/rules');
    expect(ApiEndpoints.reports, '/v1/reports');

    final item = SenderItem.fromJson({
      'address': 'AD-SENDER',
      'reason': 'Unwanted advertising',
      'created_at': '2026-01-15T10:30:00Z',
    });

    expect(item.address, 'AD-SENDER');
    expect(item.reason, 'Unwanted advertising');
    expect(item.createdAt, isNotNull);
  });

  test('BlocklistBloc filter and search test', () async {
    final repository = AdBlockerRepository();
    final bloc = BlocklistBloc(repository);

    // Filter by type
    bloc.add(const FilterBlocklistByTypeEvent(SenderType.personal));
    await pumpEventQueue();
    expect(bloc.state.selectedType, SenderType.personal);

    // Search query update
    bloc.add(const SearchBlocklistEvent('5000'));
    await pumpEventQueue();
    expect(bloc.state.searchQuery, '5000');

    await bloc.close();
  });

  test('ReportBloc state updates test', () async {
    final repository = AdBlockerRepository();
    final bloc = ReportBloc(repository);

    bloc.add(const UpdateReportSenderEvent('09121234567'));
    bloc.add(const UpdateReportCategoryEvent(ViolationCategory.phishing));
    bloc.add(const UpdateReportReasonEvent('درخواست نامعتبر رمز پویا'));
    await pumpEventQueue();

    expect(bloc.state.sender, '09121234567');
    expect(bloc.state.selectedCategory, ViolationCategory.phishing);
    expect(bloc.state.isValidSender, isTrue);

    await bloc.close();
  });
}
