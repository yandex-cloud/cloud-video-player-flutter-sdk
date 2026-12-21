// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.PlayerStateDTO
import ru.yandex.video.cloud_video_player.pigeon.PlayerStateStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultPlayerStateStreamHandler : PlayerStateStreamHandler() {
    private var eventSink: PigeonEventSink<PlayerStateDTO>? = null

    override fun onListen(arguments: Any?, sink: PigeonEventSink<PlayerStateDTO>) {
        this.eventSink = sink
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(state: PlayerStateDTO) {
        eventSink?.success(state)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultPlayerStateStreamHandler) {
            PlayerStateStreamHandler.register(messenger, handler, playerId)
        }
    }
}
