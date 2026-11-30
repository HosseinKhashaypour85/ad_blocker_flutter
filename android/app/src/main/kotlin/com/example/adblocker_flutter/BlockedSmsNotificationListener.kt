package com.example.adblocker_flutter

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.provider.Telephony
import android.os.Bundle

class BlockedSmsNotificationListener : NotificationListenerService() {
    companion object {
        const val PREFERENCES_NAME = "payamban_notification_filter"
        const val KEY_BLOCKED_SENDERS = "blocked_senders"
        const val KEY_SHIELD_ENABLED = "shield_enabled"
        private const val SMS_LOOKBACK_MILLIS = 2 * 60 * 1000L
        private const val MAX_RECENT_MESSAGES = 30
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val preferences = getSharedPreferences(PREFERENCES_NAME, MODE_PRIVATE)
        if (!preferences.getBoolean(KEY_SHIELD_ENABLED, false)) return

        val defaultSmsPackage = Telephony.Sms.getDefaultSmsPackage(this) ?: return
        if (sbn.packageName != defaultSmsPackage) return

        val notification = sbn.notification ?: return
        val extras = notification.extras ?: Bundle.EMPTY
        val isMessageNotification =
            notification.category == Notification.CATEGORY_MESSAGE ||
                extras.containsKey("android.messages")
        if (!isMessageNotification) return

        val blockedSenders = preferences
            .getStringSet(KEY_BLOCKED_SENDERS, emptySet())
            .orEmpty()
            .map(::normalizeAddress)
            .filter(String::isNotEmpty)
            .toSet()
        if (blockedSenders.isEmpty()) return

        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        if (normalizeAddress(title) in blockedSenders) {
            cancelNotification(sbn.key)
            return
        }

        val messageText = listOf(
            extras.getCharSequence(Notification.EXTRA_TEXT)?.toString().orEmpty(),
            extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString().orEmpty()
        ).firstOrNull { it.isNotBlank() }.orEmpty()

        val sender = findSenderForNotification(messageText)
        if (sender != null && normalizeAddress(sender) in blockedSenders) {
            cancelNotification(sbn.key)
        }
    }

    private fun findSenderForNotification(messageText: String): String? {
        val normalizedText = normalizeText(messageText)
        if (normalizedText.length < 10) return null

        val since = System.currentTimeMillis() - SMS_LOOKBACK_MILLIS
        val cursor = try {
            contentResolver.query(
                Telephony.Sms.Inbox.CONTENT_URI,
                arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY),
                "${Telephony.Sms.DATE} >= ?",
                arrayOf(since.toString()),
                "${Telephony.Sms.DATE} DESC"
            )
        } catch (_: SecurityException) {
            null
        } ?: return null

        val matches = linkedSetOf<String>()
        cursor.use {
            val addressIndex = it.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIndex = it.getColumnIndex(Telephony.Sms.BODY)
            var inspected = 0
            while (it.moveToNext() && inspected < MAX_RECENT_MESSAGES) {
                inspected++
                val address = it.getString(addressIndex)?.trim().orEmpty()
                val body = normalizeText(it.getString(bodyIndex).orEmpty())
                if (address.isNotEmpty() && body.length >= 10 &&
                    (body.contains(normalizedText) || normalizedText.contains(body))
                ) {
                    matches.add(address)
                }
            }
        }
        return matches.singleOrNull()
    }

    private fun normalizeAddress(value: String): String =
        value.trim().lowercase().filter { it.isLetterOrDigit() || it == '+' }

    private fun normalizeText(value: String): String =
        value.lowercase()
            .replace('ي', 'ی')
            .replace('ك', 'ک')
            .replace(Regex("\\s+"), " ")
            .trim()
}
