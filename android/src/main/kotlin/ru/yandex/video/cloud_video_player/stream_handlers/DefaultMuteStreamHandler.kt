// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.MuteStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultMuteStreamHandler : MuteStreamHandler() {
    private var eventSink: PigeonEventSink<Boolean>? = null

    override fun onListen(arguments: Any?, sink: PigeonEventSink<Boolean>) {
        this.eventSink = sink
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(isMuted: Boolean) {
        eventSink?.success(isMuted)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultMuteStreamHandler) {
            MuteStreamHandler.register(messenger, handler, playerId)
        }
    }
}
