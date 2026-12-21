// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.IsFullScreenStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultFullScreenStreamHandler : IsFullScreenStreamHandler() {
    private var eventSink: PigeonEventSink<Boolean>? = null

    override fun onListen(arguments: Any?, sink: PigeonEventSink<Boolean>) {
        this.eventSink = sink
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(isFullscreen: Boolean) {
        eventSink?.success(isFullscreen)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultFullScreenStreamHandler) {
            IsFullScreenStreamHandler.register(messenger, handler, playerId)
        }
    }
}
