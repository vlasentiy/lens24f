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
            LicenseStatus.BAD_SIGNATURE -> "License signature is invalid."
            LicenseStatus.MALFORMED -> "License string is malformed."
        }
    }

    fun resolveScanAccess(
        storedLicense: String?,
        applicationId: String,
        nowMs: Long = System.currentTimeMillis(),
    ): Lens24ScanAccess {
        if (storedLicense != null) {
            return when (Lens24LicenseVerifier.verify(storedLicense, applicationId, nowMs / 1000L)) {
                LicenseStatus.VALID -> Lens24ScanAccess.Licensed
                LicenseStatus.EXPIRED ->
                    Lens24ScanAccess.Denied("License has expired. Contact the seller for a new key.")
                LicenseStatus.APP_ID_MISMATCH ->
                    Lens24ScanAccess.Denied("License is not valid for this application.")
                else ->
                    Lens24ScanAccess.Denied("License is invalid. Check your key or contact support.")
            }
        }

        val trialStartMs = ensureTrialStarted(nowMs)
        val elapsedMs = nowMs - trialStartMs
        if (elapsedMs > TRIAL_DURATION_MS) {
            return Lens24ScanAccess.Denied(
                "Lens24 evaluation period ended. Purchase a license and call Lens24f.init(license: ...).",
            )
        }
        return Lens24ScanAccess.Trial
    }

    private fun ensureTrialStarted(nowMs: Long): Long {
        if (!prefs.contains(KEY_TRIAL_START_MS)) {
            prefs.edit().putLong(KEY_TRIAL_START_MS, nowMs).apply()
            return nowMs
        }
        return prefs.getLong(KEY_TRIAL_START_MS, nowMs)
    }

    companion object {
        private const val PREFS_NAME = "com.vlasentiy.lens24f.license"
        private const val KEY_TRIAL_START_MS = "trial_start_ms"
        private val TRIAL_DURATION_MS = 30L * 24L * 60L * 60L * 1000L
    }
}
