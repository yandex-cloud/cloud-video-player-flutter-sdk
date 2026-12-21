// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.pip

import java.util.concurrent.CopyOnWriteArraySet

/**
 * Доставляет изменения режима Picture-in-Picture от Activity к плееру.
 *
 * На Android единственный достоверный сигнал о входе/выходе из PiP — это
 * `Activity.onPictureInPictureModeChanged()`. Flutter не пробрасывает его
 * плагинам (в `ActivityPluginBinding` такого колбэка нет), а сигналы вроде
 * смены фокуса окна ненадёжны: в момент потери фокуса `isInPictureInPictureMode`
 * ещё может быть `false`.
 *
 * Поэтому хост-Activity должна переопределить `onPictureInPictureModeChanged`
 * и вызвать [notifyPipModeChanged]. Объект — process-wide синглтон, что
 * корректно: в задаче одновременно активна одна Activity, и все вью плеера в ней
 * должны реагировать на смену режима.
 *
 * ```kotlin
 * class MainActivity : FlutterActivity() {
 *     override fun onPictureInPictureModeChanged(isInPictureInPictureMode: Boolean, newConfig: Configuration) {
 *         super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
 *         PipModeNotifier.notifyPipModeChanged(isInPictureInPictureMode)
 *     }
 * }
 * ```
 */
object PipModeNotifier {
    private val listeners = CopyOnWriteArraySet<(Boolean) -> Unit>()

    fun addListener(listener: (Boolean) -> Unit) {
        listeners.add(listener)
    }

    fun removeListener(listener: (Boolean) -> Unit) {
        listeners.remove(listener)
    }

    fun notifyPipModeChanged(isInPipMode: Boolean) {
        listeners.forEach { it(isInPipMode) }
    }
}
