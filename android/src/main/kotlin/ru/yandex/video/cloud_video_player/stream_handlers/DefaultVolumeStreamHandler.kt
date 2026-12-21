// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.VolumeStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultVolumeStreamHandler : VolumeStreamHandler() {
    private var eventSink: PigeonEventSink<Double>? = null

    override fun onListen(arguments: Any?, sink: PigeonEventSink<Double>) {
        this.eventSink = sink
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(volume: Double) {
        eventSink?.success(volume)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultVolumeStreamHandler) {
            VolumeStreamHandler.register(messenger, handler, playerId)
        }
    }
}
