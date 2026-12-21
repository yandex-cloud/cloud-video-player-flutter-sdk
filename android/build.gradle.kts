// Copyright 2026 Yandex LLC. All rights reserved.

// `java.util.Properties` MUST be imported, not written fully-qualified. With
// `com.android.library` applied, the Kotlin DSL generates a type-safe `java` accessor
// (JavaPluginExtension) on Project, which shadows the `java.*` package inside this
// script - `java.util.Properties()` fails with "Unresolved reference: util".
// A file-level import is not subject to that shadowing. Do not "simplify" this back.
import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.library")
    id("kotlin-android")
}

group = "ru.yandex.video.cloud_video_player"
version = "1.0-SNAPSHOT"

/**
 * Build settings and dependency versions of this plugin, from `versions.properties` next to this script.
 *
 * Read relative to this project's projectDir, so the file is found when the plugin is compiled
 * inside an arbitrary consumer app. This plugin is published as source: nothing here may
 * reference a path outside `android/`.
 */
val pluginVersions: Properties = file("versions.properties").let { source ->
    if (!source.exists()) {
        error("cloud_video_player: versions.properties is missing at ${source.absolutePath}")
    }
    Properties().apply { source.inputStream().use { load(it) } }
}

fun versionOf(key: String): String = pluginVersions.getProperty(key)
    ?: error("cloud_video_player: versions.properties has no '$key'")

val jvmTargetVersion = versionOf("kotlinJvmTarget")
val cloudSdkVersion = versionOf("cloudSdkVersion")

android {
    namespace = "ru.yandex.video.cloud_video_player"
    compileSdk = versionOf("compileSdk").toInt()

    defaultConfig {
        minSdk = versionOf("minSdk").toInt()
    }

    compileOptions {
        sourceCompatibility = JavaVersion.toVersion(jvmTargetVersion)
        targetCompatibility = JavaVersion.toVersion(jvmTargetVersion)
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.fromTarget(jvmTargetVersion)
    }
}

dependencies {
    implementation("androidx.constraintlayout:constraintlayout:${versionOf("constraintlayoutVersion")}")
    implementation("com.yandex.cloud.video.player:cloud-video-player:$cloudSdkVersion")
    implementation("com.yandex.cloud.video.player:cloud-video-player-ui:$cloudSdkVersion")
}
