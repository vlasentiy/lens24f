package com.vlasentiy.lens24f

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.util.Base64
import com.vlasentiy.lens24f.license.Lens24LicenseGate
import com.vlasentiy.lens24f.license.Lens24ScanAccess
import java.io.File
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry
import lens24.intent.Card
import lens24.intent.ScanCardIntent
import lens24.ui.ScanCardRequest
import lens24.utils.IntentUtils

/** Lens24fPlugin */
class Lens24fPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware,
    PluginRegistry.ActivityResultListener {
    private lateinit var channel: MethodChannel
    private lateinit var applicationContext: Context
    private lateinit var licenseGate: Lens24LicenseGate
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var pendingResult: Result? = null
    private var storedLicense: String? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        licenseGate = Lens24LicenseGate(applicationContext)
        sweepStaleCardImages(applicationContext.cacheDir)
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "lens24f")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(
        call: MethodCall,
        result: Result
    ) {
        when (call.method) {
            "initLicense" -> initLicense(call, result)
            "scanCard" -> scanCard(call, result)
            else -> result.notImplemented()
        }
    }

    private fun initLicense(
        call: MethodCall,
        result: Result
    ) {
        val raw = call.argument<Any?>("license")
        val applicationId = applicationContext.packageName
        storedLicense =
            when (raw) {
                null -> null
                is String -> {
                    val trimmed = raw.trim().ifEmpty { null }
                    if (trimmed != null) {
                        val error = licenseGate.validateInitLicense(trimmed, applicationId)
                        if (error != null) {
                            result.error("invalid_license", error, null)
                            return
                        }
                    }
                    trimmed
                }
                else -> {
                    result.error("invalid_license", "License must be a string.", null)
                    return
                }
            }
        result.success(null)
    }

    private fun scanCard(
        call: MethodCall,
        result: Result
    ) {
        val activity = activity
        if (activity == null) {
            result.error("no_activity", "Plugin is not attached to an Activity.", null)
            return
        }
        if (pendingResult != null) {
            result.error("already_scanning", "A card scan is already in progress.", null)
            return
        }

        val access = licenseGate.resolveScanAccess(storedLicense, activity.packageName)
        when (access) {
            is Lens24ScanAccess.Denied -> {
                result.error("license_required", access.message, null)
                return
            }
            Lens24ScanAccess.Licensed -> Unit
            Lens24ScanAccess.Trial -> Unit
        }

        val showWatermark = access is Lens24ScanAccess.Trial

        val vibrationEnabled =
            call.argument<Boolean>("vibrationEnabled") ?: ScanCardRequest.DEFAULT_ENABLE_VIBRATION
        val scanExpirationDate =
            call.argument<Boolean>("scanExpirationDate")
                ?: ScanCardRequest.DEFAULT_SCAN_EXPIRATION_DATE
        val scanCardHolder =
            call.argument<Boolean>("scanCardHolder") ?: ScanCardRequest.DEFAULT_SCAN_CARD_HOLDER
        val saveCard =
            call.argument<Boolean>("saveCard") ?: ScanCardRequest.DEFAULT_GRAB_CARD_IMAGE
        val hint = call.argument<String>("hint")
        val toolbarTitle = call.argument<String>("toolbarTitle")
        val manualInputButtonText = call.argument<String>("manualInputButtonText")
        val bottomHint = call.argument<String>("bottomHint")

        val builder = ScanCardIntent.Builder(activity)
        builder.setWatermarkEnabled(showWatermark)
        builder.setScanExpirationDate(scanExpirationDate)
        builder.setScanCardHolder(scanCardHolder)
        builder.setVibrationEnabled(vibrationEnabled)
        builder.setSaveCard(saveCard)
        hint?.let { builder.setHint(it) }
        toolbarTitle?.let { builder.setToolbarTitle(it) }
        manualInputButtonText?.let { builder.setManualInputButtonText(it) }
        bottomHint?.let { builder.setBottomHint(it) }

        val intent = builder.build()
        frameColorArgb(call)?.let { argb ->
            applyFrameColor(
                intent,
                argb,
                vibrationEnabled,
                scanExpirationDate,
                scanCardHolder,
                saveCard,
                hint,
                toolbarTitle,
                manualInputButtonText,
                bottomHint,
                showWatermark,
            )
        }

        sweepStaleCardImages(applicationContext.cacheDir)

        pendingResult = result
        activity.startActivityForResult(intent, SCAN_REQUEST_CODE)
    }

    private fun frameColorArgb(call: MethodCall): Int? {
        val raw = call.argument<Any>("frameColor") ?: return null
        return when (raw) {
            is Int -> raw
            is Long -> raw.toInt()
            is Number -> raw.toInt()
            else -> null
        }
    }

    @Suppress("RestrictedApi")
    private fun readScanResultCard(data: Intent): Card? =
        IntentUtils.getParcelableExtra(
            data,
            ScanCardIntent.RESULT_CARD_DATA,
            Card::class.java,
        )

    /**
     * Replaces the scan request with an ARGB frame color. Uses Flutter channel args instead of
     * reading [ScanCardRequest] from the intent so release/minified SDK builds stay compatible
     * (R8 can rename getters on obfuscated request classes).
     */
    private fun applyFrameColor(
        intent: Intent,
        argb: Int,
        vibrationEnabled: Boolean,
        scanExpirationDate: Boolean,
        scanCardHolder: Boolean,
        saveCard: Boolean,
        hint: String?,
        toolbarTitle: String?,
        manualInputButtonText: String?,
        bottomHint: String?,
        watermarkEnabled: Boolean,
    ) {
        val updated =
            ScanCardRequest(
                vibrationEnabled,
                scanExpirationDate,
                scanCardHolder,
                saveCard,
                hint,
                toolbarTitle,
                manualInputButtonText,
                argb,
                bottomHint,
                watermarkEnabled,
            )
        intent.putExtra(ScanCardIntent.KEY_SCAN_CARD_REQUEST, updated)
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ): Boolean {
        if (requestCode != SCAN_REQUEST_CODE) {
            return false
        }
        val result = pendingResult ?: return true
        pendingResult = null

        when (resultCode) {
            Activity.RESULT_OK -> {
                val card: Card? = data?.let { readScanResultCard(it) }
                if (card == null) {
                    result.error("scan_failed", "Scan succeeded but card data was missing.", null)
                } else {
                    val cardImageBase64 = encodeCardImageBase64(data)
                    result.success(
                        buildMap {
                            put("cardNumber", card.cardNumber)
                            put("cardHolderName", card.cardHolderName)
                            put("expirationDate", card.expirationDate)
                            if (cardImageBase64 != null) {
                                put("cardImageBase64", cardImageBase64)
                            }
                        }
                    )
                }
            }
            Activity.RESULT_CANCELED -> {
                val reason =
                    data?.getIntExtra(
                        ScanCardIntent.RESULT_CANCEL_REASON,
                        ScanCardIntent.BACK_PRESSED
                    ) ?: ScanCardIntent.BACK_PRESSED
                val code =
                    if (reason == ScanCardIntent.ADD_MANUALLY_PRESSED) {
                        "manual_input"
                    } else {
                        "cancelled"
                    }
                result.error(code, "Card scan was cancelled.", null)
            }
            ScanCardIntent.RESULT_CODE_ERROR ->
                result.error("scan_failed", "Card scan failed.", null)
            else ->
                result.error("scan_failed", "Unexpected scan result code: $resultCode", null)
        }
        return true
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        attachToActivity(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        detachFromActivity()
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        attachToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        detachFromActivity()
        pendingResult?.error("no_activity", "Plugin detached from Activity.", null)
        pendingResult = null
    }

    private fun attachToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    private fun detachFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
        activity = null
    }

    companion object {
        private const val SCAN_REQUEST_CODE = 24124
        private const val CARD_IMAGE_CACHE_DIR = "lens24"
        private const val CARD_IMAGE_FILE_PREFIX = "card_image_"
        private const val CARD_IMAGE_FILE_SUFFIX = ".jpg"

        /**
         * Removes leftover SDK card JPEGs under `cacheDir/lens24/` (for example
         * after a process kill before the plugin read the scan result).
         */
        internal fun sweepStaleCardImages(cacheDir: File?) {
            if (cacheDir == null) {
                return
            }
            val dir = File(cacheDir, CARD_IMAGE_CACHE_DIR)
            if (!dir.isDirectory) {
                return
            }
            dir.listFiles()?.forEach { file ->
                if (!file.isFile) {
                    return@forEach
                }
                val name = file.name
                if (
                    name.startsWith(CARD_IMAGE_FILE_PREFIX) &&
                    name.endsWith(CARD_IMAGE_FILE_SUFFIX)
                ) {
                    deleteFileQuietly(file)
                }
            }
        }

        private fun deleteFileQuietly(file: File?) {
            file?.delete()
        }

        /** Same Flutter field as iOS: base64 JPEG for `Image.memory`. */
        internal fun encodeCardImageBase64(data: Intent?): String? {
            if (data == null) {
                return null
            }
            val jpegBytes = data.getByteArrayExtra(ScanCardIntent.RESULT_CARD_IMAGE)
            if (jpegBytes != null && jpegBytes.isNotEmpty()) {
                deleteCardImageUriQuietly(data)
                return Base64.encodeToString(jpegBytes, Base64.NO_WRAP)
            }
            val imagePath = data.getStringExtra(ScanCardIntent.RESULT_CARD_IMAGE_URI)
            if (imagePath != null) {
                val file = File(imagePath)
                return try {
                    if (file.isFile) {
                        Base64.encodeToString(file.readBytes(), Base64.NO_WRAP)
                    } else {
                        null
                    }
                } finally {
                    deleteFileQuietly(file)
                }
            }
            return null
        }

        private fun deleteCardImageUriQuietly(data: Intent) {
            val imagePath = data.getStringExtra(ScanCardIntent.RESULT_CARD_IMAGE_URI) ?: return
            deleteFileQuietly(File(imagePath))
        }
    }
}
