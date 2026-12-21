// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.IsInPipStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultPipStreamHandler : IsInPipStreamHandler() {
    private var eventSink: PigeonEventSink<Boolean>? = null

    // Последнее значение, чтобы новый подписчик сразу получил актуальное
    // состояние PiP (базовое `false`, либо `true`, если PiP уже активен —
    // например, при пересоздании вью внутри PiP).
    private var lastValue: Boolean = false

    override fun onListen(arguments: Any?, sink: PigeonEventSink<Boolean>) {
        this.eventSink = sink
        sink.success(lastValue)
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(isInPip: Boolean) {
        if (isInPip == lastValue) return
        lastValue = isInPip
        eventSink?.success(isInPip)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultPipStreamHandler) {
            IsInPipStreamHandler.register(messenger, handler, playerId)
        }
    }
}
