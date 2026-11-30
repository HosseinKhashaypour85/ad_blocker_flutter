package com.example.adblocker_flutter

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.provider.Telephony
import android.util.Log

class SmsDeliveryReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_DELIVER_ACTION) return

        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
        if (messages.isEmpty()) return

        val sender = messages.firstOrNull()?.originatingAddress?.trim().orEmpty()
        if (sender.isEmpty()) return
        val body = messages.joinToString(separator = "") { it.messageBody.orEmpty() }
        val receivedAt = messages.minOfOrNull { it.timestampMillis } ?: System.currentTimeMillis()

        val saved = try {
            saveIncomingSms(context, sender, body, receivedAt)
        } catch (error: Exception) {
            Log.e(TAG, "Could not save incoming SMS", error)
            false
        }

        val prefs = context.getSharedPreferences(
            BlockedSmsNotificationListener.PREFERENCES_NAME,
            Context.MODE_PRIVATE
        )
        val shieldOn = prefs.getBoolean(BlockedSmsNotificationListener.KEY_SHIELD_ENABLED, false)
        val blockedSenders = prefs
            .getStringSet(BlockedSmsNotificationListener.KEY_BLOCKED_SENDERS, emptySet())
            .orEmpty()
            .map(::normalizeAddress)
            .filter(String::isNotEmpty)
            .toSet()
        val isBlocked = normalizeAddress(sender) in blockedSenders

        // Fail open if Android did not let us persist the SMS; do not silently lose a message.
        if (!saved || !shieldOn || !isBlocked) {
            showIncomingSmsNotification(context, sender, body, receivedAt)
        }
    }

    private fun saveIncomingSms(
        context: Context,
        sender: String,
        body: String,
        receivedAt: Long
    ): Boolean {
        val threadId = Telephony.Threads.getOrCreateThreadId(context, sender)
        val values = ContentValues().apply {
            put(Telephony.Sms.ADDRESS, sender)
            put(Telephony.Sms.BODY, body)
            put(Telephony.Sms.DATE, receivedAt)
            put(Telephony.Sms.DATE_SENT, 0L)
            put(Telephony.Sms.TYPE, Telephony.Sms.MESSAGE_TYPE_INBOX)
            put(Telephony.Sms.READ, 0)
            put(Telephony.Sms.SEEN, 0)
            put(Telephony.Sms.THREAD_ID, threadId)
            put(Telephony.Sms.CREATOR, context.packageName)
        }
        return context.contentResolver.insert(Telephony.Sms.Inbox.CONTENT_URI, values) != null
    }

    private fun showIncomingSmsNotification(
        context: Context,
        sender: String,
        body: String,
        receivedAt: Long
    ) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "پیامک‌های دریافتی",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "اعلان پیامک‌های جدید"
                enableVibration(true)
                setSound(
                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION),
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_NOTIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
            }
            manager.createNotificationChannel(channel)
        }

        val openApp = Intent(context, MainActivity::class.java).apply {
            action = ACTION_OPEN_SMS
            putExtra(EXTRA_SMS_SENDER, sender)
            putExtra(EXTRA_SMS_BODY, body)
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            (sender + receivedAt).hashCode(),
            openApp,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context).setDefaults(Notification.DEFAULT_ALL)
        }
        val notification = builder
            .setSmallIcon(android.R.drawable.sym_action_chat)
            .setContentTitle(sender)
            .setContentText(body.ifBlank { "پیامک جدید" })
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setCategory(Notification.CATEGORY_MESSAGE)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()
        try {
            manager.notify((sender + receivedAt).hashCode(), notification)
        } catch (error: SecurityException) {
            Log.w(TAG, "Notification permission is not granted", error)
        }
    }

    private fun normalizeAddress(value: String): String =
        value.trim()
            .lowercase()
            .map { char ->
                when (char) {
                    in '۰'..'۹' -> ('0'.code + (char.code - '۰'.code)).toChar()
                    in '٠'..'٩' -> ('0'.code + (char.code - '٠'.code)).toChar()
                    else -> char
                }
            }
            .filter { it.isLetterOrDigit() || it == '+' }
            .joinToString(separator = "")

    companion object {
        private const val TAG = "SmsDeliveryReceiver"
        private const val CHANNEL_ID = "incoming_sms"
        const val ACTION_OPEN_SMS = "com.example.adblocker_flutter.OPEN_SMS"
        const val EXTRA_SMS_SENDER = "sms_sender"
        const val EXTRA_SMS_BODY = "sms_body"
    }
}
