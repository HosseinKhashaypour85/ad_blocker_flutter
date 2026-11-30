package com.example.adblocker_flutter

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Telephony
import android.util.Log

class MmsDeliveryReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.WAP_PUSH_DELIVER_ACTION) return

        val sender = MmsNotificationPdu.senderAddress(intent.getByteArrayExtra(EXTRA_DATA))
        val preferences = context.getSharedPreferences(
            BlockedSmsNotificationListener.PREFERENCES_NAME,
            Context.MODE_PRIVATE
        )
        val shieldOn = preferences.getBoolean(
            BlockedSmsNotificationListener.KEY_SHIELD_ENABLED,
            false
        )
        val blockedSenders = preferences
            .getStringSet(BlockedSmsNotificationListener.KEY_BLOCKED_SENDERS, emptySet())
            .orEmpty()
            .map(::normalizeAddress)
            .filter(String::isNotEmpty)
            .toSet()

        // The MMS sender is read from the WAP notification PDU before any alert is posted.
        // For a blocked sender, no notification is created, so there is no sound or vibration.
        if (shieldOn && sender != null && normalizeAddress(sender) in blockedSenders) {
            Log.i(TAG, "Suppressed MMS notification from blocked sender")
            return
        }

        showMmsNotification(
            context = context,
            sender = sender,
            notificationId = notificationId(sender, intent)
        )
    }

    private fun showMmsNotification(context: Context, sender: String?, notificationId: Int) {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    "پیام چندرسانه‌ای",
                    NotificationManager.IMPORTANCE_DEFAULT
                ).apply { description = "پیام‌های تصویری و چندرسانه‌ای" }
            )
        }

        val openApp = PendingIntent.getActivity(
            context,
            notificationId,
            Intent(context, MainActivity::class.java).addFlags(
                Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            ),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context).setDefaults(Notification.DEFAULT_ALL)
        }
        try {
            manager.notify(
                notificationId,
                builder
                    .setSmallIcon(android.R.drawable.sym_action_chat)
                    .setContentTitle(sender ?: "پیام چندرسانه‌ای دریافت شد")
                    .setContentText("پیام MMS دریافت شد؛ نمایش محتوای آن در این نسخه پشتیبانی نمی‌شود.")
                    .setAutoCancel(true)
                    .setContentIntent(openApp)
                    .build()
            )
        } catch (error: SecurityException) {
            Log.w(TAG, "Notification permission is not granted", error)
        }
    }

    private fun notificationId(sender: String?, intent: Intent): Int {
        val transactionId = intent.getIntExtra("transactionId", 0)
        return "${sender.orEmpty()}-$transactionId".hashCode()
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
        private const val TAG = "MmsDeliveryReceiver"
        private const val CHANNEL_ID = "incoming_mms"
        private const val EXTRA_DATA = "data"
    }
}
