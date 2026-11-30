package com.example.adblocker_flutter

/**
 * Reads the sender from an MMS M-Notification.ind PDU.
 *
 * The telephony WAP_PUSH_DELIVER broadcast carries this PDU in its "data" extra.
 * Parsing is intentionally limited to the From header; MMS download/rendering is separate.
 */
internal object MmsNotificationPdu {
    private const val HEADER_FROM = 0x89
    private const val FROM_ADDRESS_PRESENT = 0x80

    fun senderAddress(pdu: ByteArray?): String? {
        if (pdu == null || pdu.size < 5) return null
        // An M-Notification.ind starts with X-Mms-Message-Type (0x8C), value 0x82.
        if ((pdu[0].toInt() and 0xff) != 0x8c ||
            (pdu[1].toInt() and 0xff) != 0x82
        ) return null

        // Search only after the message-type prefix. Validate the complete From value
        // so arbitrary bytes in a carrier PDU cannot be treated as a sender.
        for (index in 2 until pdu.size - 3) {
            if ((pdu[index].toInt() and 0xff) != HEADER_FROM) continue
            val parsed = parseFromValue(pdu, index + 1) ?: continue
            val address = parsed.substringBefore("/TYPE=", parsed).trim()
            if (address.length in 3..320 &&
                address.all { it.isLetterOrDigit() || it in "+._%@-/ " }
            ) {
                return address
            }
        }
        return null
    }

    private fun parseFromValue(data: ByteArray, start: Int): String? {
        var cursor = start
        val valueLength = readValueLength(data, cursor) ?: return null
        cursor = valueLength.second
        val valueEnd = cursor + valueLength.first
        if (valueEnd > data.size || cursor >= valueEnd) return null

        val token = data[cursor++].toInt() and 0xff
        if (token != FROM_ADDRESS_PRESENT) return null

        var charsetName = Charsets.UTF_8
        if (cursor >= valueEnd) return null
        val first = data[cursor].toInt() and 0xff
        if (first < 0x20) {
            val encodedLength = readValueLength(data, cursor) ?: return null
            cursor = encodedLength.second
            if (cursor >= valueEnd) return null
            val charset = data[cursor++].toInt() and 0xff
            charsetName = when (charset and 0x7f) {
                3 -> Charsets.US_ASCII
                4 -> Charsets.ISO_8859_1
                106 -> Charsets.UTF_8
                else -> Charsets.UTF_8
            }
        }

        if (cursor < valueEnd && (data[cursor].toInt() and 0xff) == 0x7f) cursor++
        val textStart = cursor
        while (cursor < valueEnd && data[cursor] != 0.toByte()) cursor++
        if (cursor <= textStart) return null
        return String(data, textStart, cursor - textStart, charsetName)
    }

    private fun readValueLength(data: ByteArray, start: Int): Pair<Int, Int>? {
        if (start !in data.indices) return null
        val first = data[start].toInt() and 0xff
        if (first <= 30) return first to start + 1
        if (first != 31) return null

        var cursor = start + 1
        var value = 0
        var count = 0
        while (cursor < data.size && count < 5) {
            val octet = data[cursor++].toInt() and 0xff
            value = (value shl 7) or (octet and 0x7f)
            count++
            if (octet and 0x80 == 0) {
                return value to cursor
            }
        }
        return null
    }
}
