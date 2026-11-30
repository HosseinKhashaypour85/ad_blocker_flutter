import 'package:dio/dio.dart';

/// Standardized API Exception handling responses from AdBlocker Service
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic originalError;

  ApiException({
    required this.message,
    this.statusCode,
    this.originalError,
  });

  factory ApiException.fromDioException(DioException error) {
    String message = 'خطای ارتباط با سرور رخ داده است';
    int? code = error.response?.statusCode;

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      message = 'مهلت اتصال به سرور به پایان رسید. لطفاً اتصال اینترنت را بررسی کنید.';
    } else if (error.type == DioExceptionType.connectionError) {
      message = 'امکان برقراری ارتباط با سرور وجود ندارد. از در دسترس بودن سرویس مطمئن شوید.';
    } else if (error.response != null) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        if (data.containsKey('error')) {
          message = _translateErrorMessage(data['error'].toString());
        } else if (data.containsKey('status')) {
          message = _translateStatusMessage(data['status'].toString());
        }
      } else {
        message = _defaultMessageForStatusCode(code);
      }
    }

    return ApiException(
      message: message,
      statusCode: code,
      originalError: error,
    );
  }

  static String _translateErrorMessage(String serverError) {
    final lower = serverError.toLowerCase();
    if (lower.contains('invalid sender or reason')) {
      return 'فرستنده یا دلیل وارد شده نامعتبر است (شناسه فرستنده نباید خالی یا بیش از ۶۴ بایت باشد).';
    }
    if (lower.contains('unauthorized') || lower.contains('invalid api key')) {
      return 'کلید دسترسی ادمین نامعتبر است یا ارسال نشده است.';
    }
    if (lower.contains('not found')) {
      return 'مورد درخواستی در سرور یافت نشد.';
    }
    return serverError;
  }

  static String _translateStatusMessage(String status) {
    if (status.toLowerCase().contains('database unavailable')) {
      return 'پایگاه‌داده سرویس در دسترس نیست.';
    }
    return status;
  }

  static String _defaultMessageForStatusCode(int? code) {
    switch (code) {
      case 400:
        return 'درخواست ارسالی نامعتبر است (۴۰۰).';
      case 401:
        return 'نیاز به کلید دسترسی مدیر سیستم (۴۰۱).';
      case 404:
        return 'منبع مورد نظر در سرور یافت نشد (۴۰۴).';
      case 500:
        return 'خطای داخلی سرور رخ داده است (۵۰۰).';
      case 503:
        return 'سرویس موقتاً در دسترس نیست (۵۰۳).';
      default:
        return 'خطای غیرمنتظره ($code).';
    }
  }

  @override
  String toString() => message;
}
