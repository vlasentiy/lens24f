package com.vlasentiy.lens24f.license

import kotlin.test.Test
import kotlin.test.assertEquals
import org.json.JSONObject
import java.nio.charset.StandardCharsets

class Lens24LicenseVerifierTest {
    @Test
    fun malformedTokenIsRejected() {
        assertEquals(
            LicenseStatus.MALFORMED,
            Lens24LicenseVerifier.verify("not-a-license", "com.example.app"),
        )
    }

    @Test
    fun badSignatureIsRejected() {
        val token =
            "L24.1.eyJhbmRyb2lkIjoiY29tLmV4YW1wbGUuYXBwIiwiaWF0IjoxNzAwMDAwMDAwfQ." +
                "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
        assertEquals(
            LicenseStatus.BAD_SIGNATURE,
            Lens24LicenseVerifier.verify(token, "com.example.app"),
        )
    }

    @Test
    fun crossPlatformVectorsFromDartIssuer() {
        val vectors = loadVectors()
        val publicKey = hexToBytes(vectors.getString("publicKeyHex"))
        val bundleId = vectors.getString("androidApplicationId")
        val now = vectors.getLong("validNowUnix")

        assertEquals(
            LicenseStatus.VALID,
            Lens24LicenseVerifier.verify(
                vectors.getString("validToken"),
                bundleId,
                now,
                publicKey,
            ),
        )
        assertEquals(
            LicenseStatus.WRONG_PLATFORM,
            Lens24LicenseVerifier.verify(
                vectors.getString("iosOnlyToken"),
                bundleId,
                now,
                publicKey,
            ),
        )
        assertEquals(
            LicenseStatus.EXPIRED,
            Lens24LicenseVerifier.verify(
                vectors.getString("expiredToken"),
                bundleId,
                vectors.getLong("expiredNowUnix"),
                publicKey,
            ),
        )
    }

    private fun loadVectors(): JSONObject {
        val stream =
            checkNotNull(
                javaClass.classLoader?.getResourceAsStream("license_vectors.json"),
            ) { "license_vectors.json missing from test resources" }
        val text = stream.readBytes().toString(StandardCharsets.UTF_8)
        return JSONObject(text)
    }

    private fun hexToBytes(hex: String): ByteArray {
        val normalized = hex.trim()
        return ByteArray(normalized.length / 2) { index ->
            normalized
                .substring(index * 2, index * 2 + 2)
                .toInt(16)
                .toByte()
        }
    }
}
