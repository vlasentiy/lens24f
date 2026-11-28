package com.vlasentiy.lens24f

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import lens24.intent.ScanCardIntent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.mockito.Mockito
import kotlin.test.Test

/*
 * Unit tests for the Kotlin portion of this plugin's implementation.
 *
 * Run from the example app: `./gradlew :lens24f:testDebugUnitTest` in
 * `example/android/`, or from IDEs that support JUnit.
 */

internal class Lens24fPluginTest {
    @Test
    fun onMethodCall_unknownMethod_isNotImplemented() {
        val plugin = Lens24fPlugin()

        val call = MethodCall("unknownMethod", null)
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)

        Mockito.verify(mockResult).notImplemented()
    }

    @Test
    fun scanCard_withoutActivity_returnsNoActivity() {
        val plugin = attachPluginToEngine()

        val call = MethodCall("scanCard", null)
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)

        Mockito.verify(mockResult).error(
            "no_activity",
            "Plugin is not attached to an Activity.",
            null,
        )
    }

    @Test
    fun initLicense_null_succeeds() {
        val plugin = attachPluginToEngine()

        val call = MethodCall("initLicense", mapOf("license" to null))
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)

        Mockito.verify(mockResult).success(null)
    }

    @Test
    fun initLicense_nonString_returnsInvalidLicense() {
        val plugin = attachPluginToEngine()

        val call = MethodCall("initLicense", mapOf("license" to 42))
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)

        Mockito.verify(mockResult).error(
            "invalid_license",
            "License must be a string.",
            null,
        )
    }

    @Test
    fun onActivityResult_errorWithoutCameraPermission_returnsCameraPermissionDenied() {
        val context = Mockito.mock(Context::class.java)
        Mockito.`when`(context.packageName).thenReturn("com.vlasentiy.lens24f.test")
        Mockito.`when`(context.checkSelfPermission(Manifest.permission.CAMERA))
            .thenReturn(PackageManager.PERMISSION_DENIED)

        val plugin = Lens24fPlugin()
        val binding = Mockito.mock(FlutterPlugin.FlutterPluginBinding::class.java)
        Mockito.`when`(binding.applicationContext).thenReturn(context)
        Mockito.`when`(binding.binaryMessenger).thenReturn(
            Mockito.mock(BinaryMessenger::class.java),
        )
        plugin.onAttachedToEngine(binding)

        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        val pendingField = Lens24fPlugin::class.java.getDeclaredField("pendingResult")
        pendingField.isAccessible = true
        pendingField.set(plugin, mockResult)

        plugin.onActivityResult(24124, ScanCardIntent.RESULT_CODE_ERROR, null)

        Mockito.verify(mockResult).error(
            "camera_permission_denied",
            "Camera permission denied.",
            null,
        )
    }

    private fun attachPluginToEngine(): Lens24fPlugin {
        val plugin = Lens24fPlugin()
        val binding = Mockito.mock(FlutterPlugin.FlutterPluginBinding::class.java)
        val context = Mockito.mock(Context::class.java)
        Mockito.`when`(binding.applicationContext).thenReturn(context)
        Mockito.`when`(context.packageName).thenReturn("com.vlasentiy.lens24f.test")
        Mockito.`when`(binding.binaryMessenger).thenReturn(
            Mockito.mock(BinaryMessenger::class.java),
        )
        plugin.onAttachedToEngine(binding)
        return plugin
    }
}
