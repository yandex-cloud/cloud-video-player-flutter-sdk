// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.CurrentTimeStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultCurrentTimeStreamHandler : CurrentTimeStreamHandler() {
    private var eventSink: PigeonEventSink<Long>? = null

    override fun onListen(arguments: Any?, sink: PigeonEventSink<Long>) {
        this.eventSink = sink
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(positionMs: Long) {
        eventSink?.success(positionMs)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultCurrentTimeStreamHandler) {
            CurrentTimeStreamHandler.register(messenger, handler, playerId)
        }
    }
}
