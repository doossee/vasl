package uz.vasl.app

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.security.KeyStore
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

internal class PrayerJournalProtection {
    fun handle(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "seal" && call.method != "open") {
            result.notImplemented()
            return
        }
        val bytes = call.arguments as? ByteArray
        if (bytes == null) {
            result.error("journal_protection", "Invalid journal payload", null)
            return
        }
        try {
            val keyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
            if (call.method == "seal") {
                val alias = keyStore.aliases().toList().firstOrNull { it.startsWith(keyPrefix) }
                    ?: (keyPrefix + UUID.randomUUID())
                val key = keyStore.getKey(alias, null) as? SecretKey ?: generateKey(alias)
                cipher.init(Cipher.ENCRYPT_MODE, key)
                check(cipher.iv.size == nonceBytes)
                val identifier = alias.removePrefix(keyPrefix).toByteArray(Charsets.US_ASCII)
                result.success(identifier + cipher.iv + cipher.doFinal(bytes))
            } else {
                require(bytes.size >= identifierBytes + nonceBytes + tagBits / 8)
                val identifier = String(bytes, 0, identifierBytes, Charsets.US_ASCII)
                require(UUID.fromString(identifier).toString() == identifier)
                val key = keyStore.getKey(keyPrefix + identifier, null) as? SecretKey
                if (key == null) {
                    result.success(null)
                    return
                }
                val nonce = GCMParameterSpec(tagBits, bytes, identifierBytes, nonceBytes)
                val offset = identifierBytes + nonceBytes
                cipher.init(Cipher.DECRYPT_MODE, key, nonce)
                result.success(cipher.doFinal(bytes, offset, bytes.size - offset))
            }
        } catch (_: Exception) {
            result.error("journal_protection", "Could not access the protected journal", null)
        }
    }

    private fun generateKey(alias: String): SecretKey = KeyGenerator.getInstance(
        KeyProperties.KEY_ALGORITHM_AES,
        "AndroidKeyStore",
    ).apply {
        init(
            KeyGenParameterSpec.Builder(
                alias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build(),
        )
    }.generateKey()

    private companion object {
        const val keyPrefix = "vasl.prayerJournal.v1."
        const val identifierBytes = 36
        const val nonceBytes = 12
        const val tagBits = 128
    }
}
