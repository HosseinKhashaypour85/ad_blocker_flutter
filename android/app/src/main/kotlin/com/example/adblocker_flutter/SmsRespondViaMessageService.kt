package com.example.adblocker_flutter

import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.telephony.SmsManager
import android.telephony.TelephonyManager
import android.util.Log
import android.provider.Telephony

class SmsRespondViaMessageService : Service() {
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val address = intent?.data?.schemeSpecificPart?.trim().orEmpty()
        val body = intent?.getStringExtra(Intent.EXTRA_TEXT)?.trim().orEmpty()
        if (intent?.action == TelephonyManager.ACTION_RESPOND_VIA_MESSAGE &&
            address.isNotEmpty() && body.isNotEmpty()
        ) {
            try {
                val smsManager = getSystemService(SmsManager::class.java)
                val parts = smsManager.divideMessage(body)
                if (parts.size > 1) {
                    smsManager.sendMultipartTextMessage(address, null, parts, null, null)
                } else {
                    smsManager.sendTextMessage(address, null, body, null, null)
                }
                saveSentSms(address, body)
            } catch (error: Exception) {
                Log.e(TAG, "Could not send response SMS", error)
            }
        }
        stopSelf(startId)
        return START_NOT_STICKY
    }

    private fun saveSentSms(address: String, body: String) {
        val values = android.content.ContentValues().apply {
            put(Telephony.Sms.ADDRESS, address)
            put(Telephony.Sms.BODY, body)
            put(Telephony.Sms.DATE, System.currentTimeMillis())
            put(Telephony.Sms.TYPE, Telephony.Sms.MESSAGE_TYPE_SENT)
            put(Telephony.Sms.READ, 1)
            put(Telephony.Sms.SEEN, 1)
            put(Telephony.Sms.CREATOR, packageName)
            put(Telephony.Sms.THREAD_ID, Telephony.Threads.getOrCreateThreadId(this@SmsRespondViaMessageService, address))
        }
        contentResolver.insert(Telephony.Sms.Sent.CONTENT_URI, values)
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val TAG = "SmsRespondViaMessage"
    }
}
