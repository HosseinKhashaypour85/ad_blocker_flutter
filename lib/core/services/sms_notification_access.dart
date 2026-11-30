import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SmsNotificationAccess {
  static const MethodChannel _channel = MethodChannel('com.payamban/sms_scan');

  static bool get _isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<bool> isDefaultSmsApp() async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('isDefaultSmsApp') ?? false;
    } on PlatformException {
      return false;
    }
  }

  static Future<bool> requestDefaultSmsAppRole() async {
    if (!_isAndroid) return false;
    return await _channel.invokeMethod<bool>('requestDefaultSmsRole') ?? false;
  }

  static Future<List<Map<String, dynamic>>> readSmsInbox() async {
    if (!_isAndroid) return const [];
    final rows = await _channel.invokeListMethod<Map<dynamic, dynamic>>('readSmsInbox');
    return (rows ?? const [])
        .map((row) => row.map((key, value) => MapEntry(key.toString(), value)))
        .toList();
  }

  static Future<void> markConversationRead({required int threadId}) async {
    if (!_isAndroid) return;
    await _channel.invokeMethod<void>('markConversationRead', {'threadId': threadId});
  }

  static Future<void> sendSms({required String address, required String body}) async {
    if (!_isAndroid) throw UnsupportedError('ارسال پیامک فقط در اندروید در دسترس است.');
    await _channel.invokeMethod<void>('sendSms', {'address': address, 'body': body});
  }

  static Future<void> syncBlockedSenders(Iterable<String> senders) async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod<void>(
        'syncBlockedSenders',
        senders.toSet().toList(),
      );
    } on PlatformException {
      // Notification access is optional until the user enables the shield.
    }
  }

  static Future<void> setShieldEnabled(bool enabled) async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setShieldEnabled', enabled);
    } on PlatformException {
      // The next foreground activation will synchronize the state again.
    }
  }
}
