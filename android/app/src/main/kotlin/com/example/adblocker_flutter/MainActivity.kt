package com.example.adblocker_flutter

import android.app.role.RoleManager
import android.content.ContentValues
import android.content.Intent
import android.os.Build
import android.provider.ContactsContract
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Base64
import java.io.ByteArrayOutputStream
import android.provider.Telephony
import android.telephony.SmsManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.payamban/sms_scan"
    private val maxMessagesPerScan = 300
    private var pendingSmsRoleResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scanRecentSms" -> {
                        val sinceMillis = call.argument<Number>("sinceMillis")?.toLong() ?: 0L
                        try {
                            result.success(readRecentSms(sinceMillis))
                        } catch (error: SecurityException) {
                            result.error("SMS_PERMISSION_DENIED", "اجازه خواندن پیامک داده نشده است.", null)
                        } catch (error: Exception) {
                            result.error("SMS_SCAN_FAILED", error.localizedMessage, null)
                        }
                    }

                    "isDefaultSmsApp" -> result.success(isDefaultSmsApp())
                    "requestDefaultSmsRole" -> requestDefaultSmsRole(result)
                    "readSmsInbox" -> {
                        Thread {
                            try {
                                val messages = readSmsInbox()
                                runOnUiThread { result.success(messages) }
                            } catch (error: SecurityException) {
                                runOnUiThread { result.error("SMS_PERMISSION_DENIED", "اجازه خواندن پیامک داده نشده است.", null) }
                            } catch (error: Exception) {
                                runOnUiThread { result.error("SMS_INBOX_FAILED", error.localizedMessage, null) }
                            }
                        }.start()
                    }
                    "markConversationRead" -> {
                        val threadId = call.argument<Number>("threadId")?.toLong()
                        if (threadId == null) {
                            result.error("INVALID_THREAD", "شناسهٔ گفتگو نامعتبر است.", null)
                        } else {
                            try {
                                val values = ContentValues().apply {
                                    put(Telephony.Sms.READ, 1)
                                    put(Telephony.Sms.SEEN, 1)
                                }
                                contentResolver.update(
                                    Telephony.Sms.CONTENT_URI,
                                    values,
                                    "${Telephony.Sms.THREAD_ID} = ?",
                                    arrayOf(threadId.toString())
                                )
                                result.success(null)
                            } catch (error: Exception) {
                                result.error("MARK_READ_FAILED", error.localizedMessage, null)
                            }
                        }
                    }

                    "sendSms" -> {
                        val address = call.argument<String>("address")?.trim().orEmpty()
                        val body = call.argument<String>("body")?.trim().orEmpty()
                        if (address.isEmpty() || body.isEmpty()) {
                            result.error("INVALID_SMS", "شماره و متن پیامک الزامی است.", null)
                        } else {
                            try {
                                sendSms(address, body)
                                result.success(null)
                            } catch (error: SecurityException) {
                                result.error("SMS_PERMISSION_DENIED", "اجازه ارسال پیامک داده نشده است.", null)
                            } catch (error: Exception) {
                                result.error("SMS_SEND_FAILED", error.localizedMessage, null)
                            }
                        }
                    }

                    "syncBlockedSenders" -> {
                        val senders = call.arguments as? List<*>
                        getSharedPreferences(
                            BlockedSmsNotificationListener.PREFERENCES_NAME,
                            MODE_PRIVATE
                        ).edit()
                            .putStringSet(
                                BlockedSmsNotificationListener.KEY_BLOCKED_SENDERS,
                                senders.orEmpty().filterIsInstance<String>().toSet()
                            )
                            .apply()
                        result.success(null)
                    }

                    "setShieldEnabled" -> {
                        val enabled = call.arguments as? Boolean ?: false
                        getSharedPreferences(
                            BlockedSmsNotificationListener.PREFERENCES_NAME,
                            MODE_PRIVATE
                        ).edit()
                            .putBoolean(BlockedSmsNotificationListener.KEY_SHIELD_ENABLED, enabled)
                            .apply()
                        result.success(null)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun isDefaultSmsApp(): Boolean =
        Telephony.Sms.getDefaultSmsPackage(this) == packageName

    private fun requestDefaultSmsRole(result: MethodChannel.Result) {
        if (isDefaultSmsApp()) {
            result.success(true)
            return
        }
        if (pendingSmsRoleResult != null) {
            result.error("SMS_ROLE_REQUEST_ACTIVE", "درخواست انتخاب برنامهٔ پیامک در حال انجام است.", null)
            return
        }
        pendingSmsRoleResult = result
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val roleManager = getSystemService(RoleManager::class.java)
                if (roleManager == null || !roleManager.isRoleAvailable(RoleManager.ROLE_SMS)) {
                    pendingSmsRoleResult = null
                    result.success(false)
                    return
                }
                startActivityForResult(
                    roleManager.createRequestRoleIntent(RoleManager.ROLE_SMS),
                    REQUEST_SMS_ROLE
                )
            } else {
                @Suppress("DEPRECATION")
                val intent = Intent(Telephony.Sms.Intents.ACTION_CHANGE_DEFAULT)
                    .putExtra(Telephony.Sms.Intents.EXTRA_PACKAGE_NAME, packageName)
                @Suppress("DEPRECATION")
                startActivityForResult(intent, REQUEST_SMS_ROLE)
            }
        } catch (error: Exception) {
            pendingSmsRoleResult = null
            result.error("SMS_ROLE_REQUEST_FAILED", error.localizedMessage, null)
        }
    }

    @Deprecated("Deprecated by Android; retained for SMS role result on older APIs.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_SMS_ROLE) {
            pendingSmsRoleResult?.success(isDefaultSmsApp())
            pendingSmsRoleResult = null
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

    private fun readSmsInbox(): List<Map<String, Any?>> {
        val cursor = contentResolver.query(
            Telephony.Sms.CONTENT_URI,
            arrayOf(
                Telephony.Sms._ID,
                Telephony.Sms.ADDRESS,
                Telephony.Sms.BODY,
                Telephony.Sms.DATE,
                Telephony.Sms.TYPE,
                Telephony.Sms.THREAD_ID,
                Telephony.Sms.READ
            ),
            null,
            null,
            "${Telephony.Sms.DATE} DESC"
        ) ?: return emptyList()

        val messages = mutableListOf<Map<String, Any?>>()
        cursor.use {
            val idIndex = it.getColumnIndex(Telephony.Sms._ID)
            val addressIndex = it.getColumnIndex(Telephony.Sms.ADDRESS)
            val bodyIndex = it.getColumnIndex(Telephony.Sms.BODY)
            val dateIndex = it.getColumnIndex(Telephony.Sms.DATE)
            val typeIndex = it.getColumnIndex(Telephony.Sms.TYPE)
            val threadIndex = it.getColumnIndex(Telephony.Sms.THREAD_ID)
            val readIndex = it.getColumnIndex(Telephony.Sms.READ)
            val contactCache = mutableMapOf<String, Pair<String, String?>>()
            while (it.moveToNext() && messages.size < 500) {
                val address = it.getString(addressIndex).orEmpty()
                val contact = contactCache.getOrPut(address) { lookupContact(address) }
                messages.add(
                    mapOf(
                        "id" to it.getLong(idIndex),
                        "address" to address,
                        "body" to it.getString(bodyIndex).orEmpty(),
                        "date" to it.getLong(dateIndex),
                        "type" to it.getInt(typeIndex),
                        "threadId" to it.getLong(threadIndex),
                        "read" to (it.getInt(readIndex) != 0),
                        "contactName" to contact.first,
                        "photo" to contact.second
                    )
                )
            }
        }
        return messages
    }

    private fun lookupContact(address: String): Pair<String, String?> {
        if (checkSelfPermission(android.Manifest.permission.READ_CONTACTS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
            return address to null
        }
        return try {
            val lookupUri = android.net.Uri.withAppendedPath(
                ContactsContract.PhoneLookup.CONTENT_FILTER_URI,
                android.net.Uri.encode(address)
            )
            val cursor = contentResolver.query(
                lookupUri,
                arrayOf(ContactsContract.PhoneLookup.DISPLAY_NAME, ContactsContract.PhoneLookup._ID),
                null, null, null
            ) ?: return address to null
            cursor.use {
                if (!it.moveToFirst()) return address to null
                val name = it.getString(0)?.takeIf(String::isNotBlank) ?: address
                val contactId = it.getLong(1)
                val photoUri = ContactsContract.Contacts.CONTENT_URI.buildUpon()
                    .appendPath(contactId.toString()).build()
                val photo = ContactsContract.Contacts.openContactPhotoInputStream(
                    contentResolver, photoUri, true
                )?.use photoStream@{ stream ->
                    val bitmap = BitmapFactory.decodeStream(stream) ?: return@photoStream null
                    val scaled = Bitmap.createScaledBitmap(bitmap, 96, 96, true)
                    val bytes = ByteArrayOutputStream().also { out ->
                        scaled.compress(Bitmap.CompressFormat.JPEG, 72, out)
                    }.toByteArray()
                    if (scaled !== bitmap) scaled.recycle()
                    if (!bitmap.isRecycled) bitmap.recycle()
                    Base64.encodeToString(bytes, Base64.NO_WRAP)
                }
                name to photo
            }
        } catch (_: Exception) {
            address to null
        }
    }

    private fun sendSms(address: String, body: String) {
        val values = ContentValues().apply {
            put(Telephony.Sms.ADDRESS, address)
            put(Telephony.Sms.BODY, body)
            put(Telephony.Sms.DATE, System.currentTimeMillis())
            put(Telephony.Sms.TYPE, Telephony.Sms.MESSAGE_TYPE_SENT)
            put(Telephony.Sms.READ, 1)
            put(Telephony.Sms.SEEN, 1)
            put(Telephony.Sms.CREATOR, packageName)
            put(Telephony.Sms.THREAD_ID, Telephony.Threads.getOrCreateThreadId(this@MainActivity, address))
        }
        val smsManager = getSystemService(SmsManager::class.java)
        val parts = smsManager.divideMessage(body)
        if (parts.size > 1) {
            smsManager.sendMultipartTextMessage(address, null, parts, null, null)
        } else {
            smsManager.sendTextMessage(address, null, body, null, null)
        }
        // Persist as sent only after SmsManager accepted the send request.
        contentResolver.insert(Telephony.Sms.Sent.CONTENT_URI, values)
    }

    companion object {
        private const val REQUEST_SMS_ROLE = 8301
    }
}
