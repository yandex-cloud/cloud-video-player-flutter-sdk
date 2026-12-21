// Copyright 2026 Yandex LLC. All rights reserved.

enableFeaturePreview("TYPESAFE_PROJECT_ACCESSORS")
enableFeaturePreview("STABLE_CONFIGURATION_CACHE")

pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        apply(from = "repositories.gradle.kts")
        val projectRepositories: (RepositoryHandler) -> Unit by extra
        google()
        mavenCentral()
        gradlePluginPortal()
        projectRepositories(this)
    }
}

dependencyResolutionManagement {
    repositories {
        apply(from = "repositories.gradle.kts")
        val projectRepositories: (RepositoryHandler) -> Unit by extra
        projectRepositories(this)
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0" apply true
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
}

include(":app")
