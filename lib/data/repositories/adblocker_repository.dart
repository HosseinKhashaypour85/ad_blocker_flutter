import '../../core/config/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/api_result.dart';
import '../../core/network/connectivity_service.dart';
import '../models/admin_summary_model.dart';
import '../models/audit_item_model.dart';
import '../models/report_model.dart';
import '../models/rules_model.dart';
import '../models/sender_item.dart';

/// Repository handling all communications with the AdBlocker API service.
/// Every public method returns an [ApiResult] so callers never catch exceptions.
class AdBlockerRepository {
  final ApiClient _client;

  AdBlockerRepository({ApiClient? client}) : _client = client ?? ApiClient();

  // ─── Health ──────────────────────────────────────────────────────────────

  /// GET /healthz  –  public, no auth required.
  Future<bool> checkHealth() async {
    try {
      final response = await _client.get(ApiEndpoints.healthz);
      return response.statusCode == 200 &&
          response.data is Map &&
          response.data['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  // ─── Public API ───────────────────────────────────────────────────────────

  /// GET /v1/blocklist
  Future<ApiResult<List<SenderItem>>> getBlocklist() async {
    try {
      final response = await withRetry(() => _client.get(ApiEndpoints.blocklist));
      final data = response.data;
      if (data is Map && data.containsKey('items') && data['items'] is List) {
        final items = (data['items'] as List)
            .map((e) => SenderItem.fromJson(e as Map<String, dynamic>))
            .toList();
        return ApiSuccess(items);
      }
      return const ApiSuccess([]);
    } on ApiException catch (e) {
      return ApiError(
        message: e.message,
        statusCode: e.statusCode,
        isConnectionError: e.statusCode == null,
      );
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// GET /v1/rules  –  client rules (blocked + protected senders).
  /// Client MUST prioritise protected_senders over blocked_senders.
  Future<ApiResult<RulesModel>> getRules() async {
    try {
      final response = await withRetry(() => _client.get(ApiEndpoints.rules));
      if (response.data is Map<String, dynamic>) {
        return ApiSuccess(RulesModel.fromJson(response.data as Map<String, dynamic>));
      }
      return const ApiSuccess(RulesModel(blockedSenders: [], protectedSenders: []));
    } on ApiException catch (e) {
      return ApiError(
        message: e.message,
        statusCode: e.statusCode,
        isConnectionError: e.statusCode == null,
      );
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// POST /v1/reports  –  public, no admin key required.
  Future<ApiResult<ReportModel>> reportSender({
    required String sender,
    String? reason,
  }) async {
    try {
      final request = CreateReportRequest(sender: sender, reason: reason);
      final response = await _client.post(
        ApiEndpoints.reports,
        data: request.toJson(),
      );
      return ApiSuccess(ReportModel.fromJson(response.data as Map<String, dynamic>));
    } on ApiException catch (e) {
      return ApiError(
        message: e.message,
        statusCode: e.statusCode,
        isConnectionError: e.statusCode == null,
      );
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  // ─── Admin API  (require Authorization: Bearer <ADMIN_API_KEY>) ──────────

  /// GET /v1/admin/summary
  Future<ApiResult<AdminSummaryModel>> getAdminSummary() async {
    try {
      final response = await _client.get(ApiEndpoints.adminSummary);
      return ApiSuccess(AdminSummaryModel.fromJson(response.data as Map<String, dynamic>));
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// GET /v1/admin/reports
  Future<ApiResult<List<ReportModel>>> getAdminReports() async {
    try {
      final response = await _client.get(ApiEndpoints.adminReports);
      final data = response.data;
      if (data is Map && data.containsKey('items') && data['items'] is List) {
        final items = (data['items'] as List)
            .map((e) => ReportModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return ApiSuccess(items);
      }
      return const ApiSuccess([]);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// PATCH /v1/admin/reports/{id}
  Future<ApiResult<ReportModel>> updateReportStatus(int id, ReportStatus status) async {
    try {
      final response = await _client.patch(
        ApiEndpoints.adminReport(id),
        data: {'status': status.value},
      );
      return ApiSuccess(ReportModel.fromJson(response.data as Map<String, dynamic>));
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// GET /v1/admin/audit
  Future<ApiResult<List<AuditItemModel>>> getAdminAudit() async {
    try {
      final response = await _client.get(ApiEndpoints.adminAudit);
      final data = response.data;
      if (data is Map && data.containsKey('items') && data['items'] is List) {
        final items = (data['items'] as List)
            .map((e) => AuditItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return ApiSuccess(items);
      }
      return const ApiSuccess([]);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// GET /v1/admin/settings
  Future<ApiResult<Map<String, dynamic>?>> getAdminSettings() async {
    try {
      final response = await _client.get(ApiEndpoints.adminSettings);
      if (response.data is Map && response.data['settings'] is Map) {
        return ApiSuccess(response.data['settings'] as Map<String, dynamic>);
      }
      return const ApiSuccess(null);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// PUT /v1/admin/settings  –  body must be a JSON object ≤ 16 KB.
  Future<ApiResult<void>> saveAdminSettings(Map<String, dynamic> settings) async {
    try {
      await _client.put(ApiEndpoints.adminSettings, data: settings);
      return const ApiSuccess(null);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// POST /v1/admin/blocklist  –  upsert (adds or updates reason).
  Future<ApiResult<void>> adminAddBlockedSender(String sender, String? reason) async {
    try {
      final item = SenderItem(address: sender, reason: reason);
      await _client.post(ApiEndpoints.adminBlocklist, data: item.toRequestJson());
      return const ApiSuccess(null);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// DELETE /v1/admin/blocklist/{sender}  –  idempotent (404 → no error).
  Future<ApiResult<void>> adminRemoveBlockedSender(String sender) async {
    try {
      await _client.delete(ApiEndpoints.adminBlocklistSender(sender));
      return const ApiSuccess(null);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// POST /v1/admin/protected-senders  –  upsert.
  Future<ApiResult<void>> adminAddProtectedSender(String sender, String? reason) async {
    try {
      final item = SenderItem(address: sender, reason: reason);
      await _client.post(ApiEndpoints.adminProtectedSenders, data: item.toRequestJson());
      return const ApiSuccess(null);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }

  /// DELETE /v1/admin/protected-senders/{sender}  –  idempotent.
  Future<ApiResult<void>> adminRemoveProtectedSender(String sender) async {
    try {
      await _client.delete(ApiEndpoints.adminProtectedSender(sender));
      return const ApiSuccess(null);
    } on ApiException catch (e) {
      return ApiError(message: e.message, statusCode: e.statusCode);
    } catch (e) {
      return ApiError(message: e.toString(), isConnectionError: true);
    }
  }
}
