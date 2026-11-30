import 'dart:async';
import 'package:flutter/foundation.dart';
import '../config/app_config.dart';
import 'api_client.dart';

/// Singleton connectivity & server health monitor.
/// Polls /healthz every [pollInterval] and broadcasts the result via [statusStream].
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;

  ConnectivityService._internal();

  static const Duration pollInterval = Duration(seconds: 30);

  final _statusController = StreamController<bool>.broadcast();
  Timer? _timer;
  bool _isHealthy = false;
  bool _hasCheckedOnce = false;

  /// Whether the server was healthy on last check.
  bool get isHealthy => _isHealthy;

  /// Whether the first health check has completed.
  bool get hasCheckedOnce => _hasCheckedOnce;

  /// Live server status stream.
  Stream<bool> get statusStream => _statusController.stream;

  /// Starts periodic polling. Safe to call multiple times.
  void startPolling() {
    if (_timer != null && _timer!.isActive) return;
    checkNow(); // immediate first check
    _timer = Timer.periodic(pollInterval, (_) => checkNow());
  }

  /// Stops polling (call when app backgrounds or disposes).
  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  /// Performs a one-off health check and updates [isHealthy].
  Future<bool> checkNow() async {
    try {
      final response = await ApiClient().get(
        '/healthz',
        options: null,
      );
      _isHealthy = response.statusCode == 200 &&
          response.data is Map &&
          response.data['status'] == 'ok';
    } catch (e) {
      _isHealthy = false;
      if (kDebugMode) {
        debugPrint('[Connectivity] Server unreachable: $e');
      }
    }
    _hasCheckedOnce = true;
    _statusController.add(_isHealthy);
    return _isHealthy;
  }

  void dispose() {
    stopPolling();
    _statusController.close();
  }
}

/// Wraps a network call with retry logic.
/// Retries [maxRetries] times with exponential backoff.
Future<T> withRetry<T>(
  Future<T> Function() call, {
  int maxRetries = 2,
  Duration initialDelay = const Duration(seconds: 1),
}) async {
  int attempt = 0;
  Duration delay = initialDelay;
  while (true) {
    try {
      return await call();
    } catch (e) {
      attempt++;
      if (attempt > maxRetries) rethrow;
      if (kDebugMode) {
        debugPrint('[Retry] Attempt $attempt failed. Retrying in ${delay.inSeconds}s...');
      }
      await Future.delayed(delay);
      delay *= 2;
    }
  }
}

/// Formats the base URL correctly (strip trailing slash, default port).
String normalizeBaseUrl(String url) {
  var trimmed = url.trim();
  if (trimmed.isEmpty) return AppConfig.defaultBaseUrl;
  if (trimmed.endsWith('/')) {
    trimmed = trimmed.substring(0, trimmed.length - 1);
  }
  return trimmed;
}
