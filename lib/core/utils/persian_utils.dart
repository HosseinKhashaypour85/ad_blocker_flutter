/// Utility class for Persian digits, date formatting, and text helpers
class PersianUtils {
  PersianUtils._();

  static const List<String> _latinDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  static const List<String> _persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

  /// Converts Latin digits to Persian digits
  static String toPersianDigits(dynamic input) {
    if (input == null) return '';
    String text = input.toString();
    for (int i = 0; i < 10; i++) {
      text = text.replaceAll(_latinDigits[i], _persianDigits[i]);
    }
    return text;
  }

  /// Formats phone number or header with spacing for better legibility
  /// e.g. 09904128841 -> ۰۹۹۰ ۴۱۲ ۸۸۴۱
  static String formatSenderAddress(String address) {
    final clean = address.trim();
    if (clean.length == 11 && clean.startsWith('09')) {
      final formatted = '${clean.substring(0, 4)} ${clean.substring(4, 7)} ${clean.substring(7)}';
      return toPersianDigits(formatted);
    }
    return toPersianDigits(clean);
  }

  /// Categorizes a sender address for filtering
  static String detectSenderType(String address) {
    final trimmed = address.trim();
    if (trimmed.startsWith('09') || trimmed.startsWith('+989') || trimmed.startsWith('9')) {
      return 'سیم‌کارت شخصی';
    }
    if (RegExp(r'^(1000|2000|3000|5000|021|9000)').hasMatch(trimmed)) {
      return 'سرشماره تجاری';
    }
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'متنی و بدون شماره';
    }
    return 'سایر سرشماره‌ها';
  }
}
