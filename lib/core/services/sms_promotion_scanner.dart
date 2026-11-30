import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SmsPromotionScanner {
  static const MethodChannel _channel = MethodChannel('com.payamban/sms_scan');
  static const String _lastScanKey = 'sms_promotion_last_scan_at';
  static const Duration _initialLookback = Duration(days: 7);

  static const List<String> _promotionTerms = [
    'تخفیف',
    'فروش ویژه',
    'حراج',
    'کد تخفیف',
    'جشنواره فروش',
    'پیشنهاد ویژه',
    'خرید با تخفیف',
    'همین حالا خرید',
    'discount',
    'sale',
    'special offer',
    'promo code',
    'promotion',
  ];

  static const List<String> _nonPromotionTerms = [
    'رمز یکبار مصرف',
    'رمز یک بار مصرف',
    'رمز پویا',
    'کد تایید',
    'کد تأیید',
    'کد ورود',
    'رمز ورود',
    'کد امنیتی',
    'verification code',
    'one-time password',
    'one time password',
    'security code',
    'login code',
    'otp',
    'مانده حساب',
    'تراکنش',
    'واریز',
    'برداشت',
    'صورتحساب',
    'قبض',
    'پرداخت موفق',
    'خرید موفق',
    'حساب شما',
    'بسته اینترنت',
    'بسته شما',
    'شارژ شما',
    'فعال شد',
    'درخواست شما',
    'ثبت شد',
    'پیگیری',
    'تحویل',
    'اطلاع رسانی',
    'اطلاع‌رسانی',
    'اخطار',
    'یادآوری',
    'مصرف اینترنت',
    'بانک',
  ];

  Future<List<String>> scanPromotionalSenders() async {
    final preferences = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    final since = preferences.getInt(_lastScanKey) ??
        now - _initialLookback.inMilliseconds;

    final messages = await _channel.invokeListMethod<dynamic>(
      'scanRecentSms',
      {'sinceMillis': since},
    );

    final senders = <String>{};
    for (final message in messages ?? const []) {
      if (message is! Map) continue;
      final sender = message['sender']?.toString().trim() ?? '';
      final body = _normalize(message['body']?.toString() ?? '');
      if (sender.isNotEmpty && _isPromotional(body)) {
        senders.add(sender);
      }
    }

    await preferences.setInt(_lastScanKey, now);
    return senders.toList();
  }

  bool _isPromotional(String body) {
    if (body.isEmpty || _nonPromotionTerms.any(body.contains)) return false;
    return _promotionTerms.any(body.contains);
  }

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp(r'[\u200c\u200f\u202a-\u202e\s]+'), ' ')
      .trim();
}
