package com.vlasentiy.lens24f

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Base64
import com.vlasentiy.lens24f.license.Lens24LicenseGate
import com.vlasentiy.lens24f.license.Lens24ScanAccess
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
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "lens24f")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(
        call: MethodCall,
        result: Result
    ) {
        when (call.method) {
            "getPlatformVersion" ->
                result.success("Android ${android.os.Build.VERSION.RELEASE}")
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

        val builder = ScanCardIntent.Builder(activity)
        builder.setWatermarkEnabled(showWatermark)
        call.argument<Boolean>("scanExpirationDate")?.let { builder.setScanExpirationDate(it) }
        call.argument<Boolean>("scanCardHolder")?.let { builder.setScanCardHolder(it) }
        call.argument<Boolean>("vibrationEnabled")?.let { builder.setVibrationEnabled(it) }
        call.argument<Boolean>("saveCard")?.let { builder.setSaveCard(it) }
        call.argument<String>("hint")?.let { builder.setHint(it) }
        call.argument<String>("toolbarTitle")?.let { builder.setToolbarTitle(it) }
        call.argument<String>("manualInputButtonText")?.let { builder.setManualInputButtonText(it) }
        call.argument<String>("bottomHint")?.let { builder.setBottomHint(it) }

        val intent = builder.build()
        frameColorArgb(call)?.let { applyFrameColor(intent, it) }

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
    private fun applyFrameColor(intent: Intent, argb: Int) {
        val existing =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(
                    ScanCardIntent.KEY_SCAN_CARD_REQUEST,
                    ScanCardRequest::class.java
                )
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra(ScanCardIntent.KEY_SCAN_CARD_REQUEST)
            } ?: return

        val updated =
            ScanCardRequest(
                existing.isVibrationEnabled,
                existing.isScanExpirationDateEnabled,
                existing.isScanCardHolderEnabled,
                existing.isGrabCardImageEnabled,
                existing.hint,
                existing.title,
                existing.manualInputButtonLabel,
                argb,
                existing.bottomHint,
                existing.isWatermarkEnabled,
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
                @Suppress("DEPRECATION")
                val card: Card? = data?.getParcelableExtra(ScanCardIntent.RESULT_CARD_DATA)
                if (card == null) {
                    result.error("scan_failed", "Scan succeeded but card data was missing.", null)
                } else {
                    val cardImageBase64 =
                        data
                            ?.getByteArrayExtra(ScanCardIntent.RESULT_CARD_IMAGE)
                            ?.let { Base64.encodeToString(it, Base64.NO_WRAP) }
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
    }
}
