pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("com.android.library") version "9.3.1" apply false
    // Version catalog for Flutter's KGP check; app uses AGP built-in Kotlin (no kotlin-android plugin).
    id("org.jetbrains.kotlin.android") version "2.4.21" apply false
    id("com.vanniktech.maven.publish") version "0.37.0" apply false
}

include(":app")

// Maintainer / example only: optional local lens24a via lens24_include.gradle.
// Customer host apps must NOT copy this — the plugin resolves Maven Central by default.
extra["lens24PluginAndroidDir"] = file("../../android")
apply(from = file("../../android/lens24_include.gradle"))
