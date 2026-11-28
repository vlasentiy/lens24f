package com.vlasentiy.lens24f.license

import com.google.crypto.tink.subtle.Base64
import com.google.crypto.tink.subtle.Ed25519Verify
import org.json.JSONObject
import java.nio.charset.StandardCharsets
import java.security.GeneralSecurityException

internal enum class LicenseStatus {
    VALID,
    MALFORMED,
    BAD_SIGNATURE,
    EXPIRED,
    APP_ID_MISMATCH,
    WRONG_PLATFORM,
}

internal data class LicenseClaims(
    val androidApplicationId: String?,
    val issuedAtSeconds: Long,
    val expiresAtSeconds: Long?,
)

internal object Lens24LicenseVerifier {
    private const val TOKEN_PREFIX = "L24.1"
    private val androidAppIdPattern =
        Regex("^[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z0-9_]+)+$")

    fun verify(
        token: String,
        androidApplicationId: String,
        nowSeconds: Long = System.currentTimeMillis() / 1000L,
        publicKeyBytes: ByteArray = Lens24LicensePublicKey.bytes,
    ): LicenseStatus {
        val parts = token.split('.')
        if (parts.size != 4 || "${parts[0]}.${parts[1]}" != TOKEN_PREFIX) {
            return LicenseStatus.MALFORMED
        }

        val payload =
            try {
                base64UrlDecode(parts[2])
            } catch (_: IllegalArgumentException) {
                return LicenseStatus.MALFORMED
            }
        val signature =
            try {
                base64UrlDecode(parts[3])
            } catch (_: IllegalArgumentException) {
                return LicenseStatus.MALFORMED
            }
        if (signature.size != 64) {
            return LicenseStatus.MALFORMED
        }

        val verifier = Ed25519Verify(publicKeyBytes)
        try {
            verifier.verify(signature, payload)
        } catch (_: GeneralSecurityException) {
            return LicenseStatus.BAD_SIGNATURE
        }

        val canonicalJson = String(payload, StandardCharsets.UTF_8)
        val claims =
            try {
                parseClaims(canonicalJson)
            } catch (_: Exception) {
                return LicenseStatus.MALFORMED
            }

        val expiresAt = claims.expiresAtSeconds
        if (expiresAt != null && nowSeconds >= expiresAt) {
            return LicenseStatus.EXPIRED
        }

        val licensedAndroid = claims.androidApplicationId
        if (licensedAndroid == null) {
            return LicenseStatus.WRONG_PLATFORM
        }
        if (licensedAndroid != androidApplicationId) {
            return LicenseStatus.APP_ID_MISMATCH
        }

        return LicenseStatus.VALID
    }

    private fun parseClaims(canonicalJson: String): LicenseClaims {
        val json = JSONObject(canonicalJson)
        val android =
            if (json.has("android") && !json.isNull("android")) {
                json.getString("android")
            } else {
                null
            }
        if (android != null && !androidAppIdPattern.matches(android)) {
            throw IllegalArgumentException("invalid android id")
        }
        if (!json.has("iat")) {
            throw IllegalArgumentException("missing iat")
        }
        val issuedAt = json.getLong("iat")
        val expiresAt =
            if (json.has("exp") && !json.isNull("exp")) {
                json.getLong("exp")
            } else {
                null
            }
        if (rebuildCanonicalJson(json) != canonicalJson) {
            throw IllegalArgumentException("non-canonical payload")
        }
        return LicenseClaims(
            androidApplicationId = android,
            issuedAtSeconds = issuedAt,
            expiresAtSeconds = expiresAt,
        )
    }

    private fun rebuildCanonicalJson(json: JSONObject): String {
        val fields = mutableListOf<String>()
        if (json.has("ios") && !json.isNull("ios")) {
            fields.add("\"ios\":${JSONObject.quote(json.getString("ios"))}")
        }
        if (json.has("android") && !json.isNull("android")) {
            fields.add("\"android\":${JSONObject.quote(json.getString("android"))}")
        }
        fields.add("\"iat\":${json.getLong("iat")}")
        if (json.has("exp") && !json.isNull("exp")) {
            fields.add("\"exp\":${json.getLong("exp")}")
        }
        return "{${fields.joinToString(",")}}"
    }

    private fun base64UrlDecode(value: String): ByteArray {
        val padding = (4 - value.length % 4) % 4
        val padded = value + "=".repeat(padding)
        return Base64.urlSafeDecode(padded)
    }
}
