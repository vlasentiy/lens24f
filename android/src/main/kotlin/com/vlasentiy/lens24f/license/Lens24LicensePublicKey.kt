package com.vlasentiy.lens24f.license

/** Ed25519 public key for Lens24 license strings (matches [tool/keys/license_public_key.dart]). */
internal object Lens24LicensePublicKey {
    private const val HEX =
        "eb62329a41ac2f6f969d07c95e442d24b3ef53d322d2de425faf8765166f1f61"

    val bytes: ByteArray =
        HEX.chunked(2).map { it.toInt(16).toByte() }.toByteArray()
}
