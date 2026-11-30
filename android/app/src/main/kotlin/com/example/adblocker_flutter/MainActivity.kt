package com.example.adblocker_flutter

import android.provider.Telephony
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.payamban/sms_scan"
    private val maxMessagesPerScan = 300

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "scanRecentSms") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val sinceMillis = call.argument<Number>("sinceMillis")?.toLong() ?: 0L
                try {
                    result.success(readRecentSms(sinceMillis))
                } catch (error: SecurityException) {
                    result.error("SMS_PERMISSION_DENIED", "اجازه خواندن پیامک داده نشده است.", null)
                } catch (error: Exception) {
                    result.error("SMS_SCAN_FAILED", error.localizedMessage, null)
                }
            }
    }

    private fun readRecentSms(sinceMillis: Long): List<Map<String, String>> {
        val cursor = contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY),
            "${Telephony.Sms.DATE} > ?",
            arrayOf(sinceMillis.toString()),
            "${Telephony.Sms.DATE} DESC"
        ) ?: return emptyList()

        val messages = mutableListOf<Map<String, String>>()
        cursor.use {
            val addressIndex = it.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIndex = it.getColumnIndex(Telephony.Sms.BODY)
            var inspected = 0
            while (it.moveToNext() && inspected < maxMessagesPerScan) {
                inspected++
                val sender = it.getString(addressIndex)?.trim().orEmpty()
                val body = it.getString(bodyIndex).orEmpty()
                if (sender.isNotEmpty() && body.isNotEmpty()) {
                    messages.add(mapOf("sender" to sender, "body" to body))
                }
            }
        }
        return messages
    }
}
