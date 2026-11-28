package com.vlasentiy.lens24f.license

import kotlin.test.Test
import kotlin.test.assertEquals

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
}
