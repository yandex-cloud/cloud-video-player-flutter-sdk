// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.PlayerErrorDTO
import ru.yandex.video.cloud_video_player.pigeon.PlayerErrorStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultPlayerErrorStreamHandler : PlayerErrorStreamHandler() {
    private var eventSink: PigeonEventSink<PlayerErrorDTO>? = null

    override fun onListen(arguments: Any?, sink: PigeonEventSink<PlayerErrorDTO>) {
        this.eventSink = sink
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(error: PlayerErrorDTO) {
        eventSink?.success(error)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultPlayerErrorStreamHandler) {
            PlayerErrorStreamHandler.register(messenger, handler, playerId)
        }
    }
}
