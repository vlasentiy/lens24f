package com.vlasentiy.lens24f.license

import android.content.Context

internal sealed class Lens24ScanAccess {
    data object Licensed : Lens24ScanAccess()

    data object Trial : Lens24ScanAccess()

    data class Denied(val message: String) : Lens24ScanAccess()
}

internal class Lens24LicenseGate(
    private val context: Context,
) {
    private val prefs =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun validateInitLicense(
        license: String,
        applicationId: String,
    ): String? {
        return when (Lens24LicenseVerifier.verify(license, applicationId)) {
            LicenseStatus.VALID -> null
            LicenseStatus.EXPIRED -> "License has expired."
            LicenseStatus.APP_ID_MISMATCH ->
                "License is not valid for application id $applicationId."
            LicenseStatus.WRONG_PLATFORM ->
                "License is not issued for this Android application."
            LicenseStatus.BAD_SIGNATURE -> "License signature is invalid."
            LicenseStatus.MALFORMED -> "License string is malformed."
        }
    }

    fun resolveScanAccess(
        storedLicense: String?,
        applicationId: String,
        nowMs: Long = System.currentTimeMillis(),
    ): Lens24ScanAccess {
        val effectiveNowMs = recordAndClampClock(nowMs)

        if (storedLicense != null) {
            return when (
                Lens24LicenseVerifier.verify(
                    storedLicense,
                    applicationId,
                    effectiveNowMs / 1000L,
                )
            ) {
                LicenseStatus.VALID -> Lens24ScanAccess.Licensed
                LicenseStatus.EXPIRED ->
                    Lens24ScanAccess.Denied(
                        "License has expired. Contact the seller for a new key.",
                    )
                LicenseStatus.APP_ID_MISMATCH ->
                    Lens24ScanAccess.Denied("License is not valid for this application.")
                LicenseStatus.WRONG_PLATFORM ->
                    Lens24ScanAccess.Denied(
                        "License is not issued for this Android application.",
                    )
                else ->
                    Lens24ScanAccess.Denied(
                        "License is invalid. Check your key or contact support.",
                    )
            }
        }

        val trialStartMs = ensureTrialStarted(effectiveNowMs)
            ?: return Lens24ScanAccess.Denied(
                "Could not start Lens24 evaluation on this device.",
            )
        val elapsedMs = effectiveNowMs - trialStartMs
        if (elapsedMs < 0) {
            return Lens24ScanAccess.Denied(
                "Lens24 evaluation period ended. Purchase a license and call Lens24f.init(license: ...).",
            )
        }
        if (elapsedMs > TRIAL_DURATION_MS) {
            return Lens24ScanAccess.Denied(
                "Lens24 evaluation period ended. Purchase a license and call Lens24f.init(license: ...).",
            )
        }
        return Lens24ScanAccess.Trial
    }

    private fun recordAndClampClock(nowMs: Long): Long {
        val lastSeen = prefs.getLong(KEY_LAST_SEEN_MS, nowMs)
        val effective = maxOf(nowMs, lastSeen)
        prefs.edit().putLong(KEY_LAST_SEEN_MS, effective).apply()
        return effective
    }

    private fun ensureTrialStarted(nowMs: Long): Long? {
        if (prefs.contains(KEY_TRIAL_START_MS)) {
            return prefs.getLong(KEY_TRIAL_START_MS, nowMs)
        }
        val committed =
            prefs.edit().putLong(KEY_TRIAL_START_MS, nowMs).commit()
        return if (committed) nowMs else null
    }

    companion object {
        private const val PREFS_NAME = "com.vlasentiy.lens24f.license"
        private const val KEY_TRIAL_START_MS = "trial_start_ms"
        private const val KEY_LAST_SEEN_MS = "last_seen_ms"
        private val TRIAL_DURATION_MS = 30L * 24L * 60L * 60L * 1000L
    }
}
