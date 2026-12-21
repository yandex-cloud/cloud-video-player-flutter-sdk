// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.stream_handlers

import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.DurationRangeDTO
import ru.yandex.video.cloud_video_player.pigeon.SeekableTimeStreamHandler
import ru.yandex.video.cloud_video_player.pigeon.PigeonEventSink

internal class DefaultSeekableTimeStreamHandler : SeekableTimeStreamHandler() {
    private var eventSink: PigeonEventSink<List<DurationRangeDTO>>? = null

    override fun onListen(arguments: Any?, sink: PigeonEventSink<List<DurationRangeDTO>>) {
        this.eventSink = sink
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }

    fun send(ranges: List<DurationRangeDTO>) {
        eventSink?.success(ranges)
    }

    companion object {
        fun register(messenger: BinaryMessenger, playerId: String, handler: DefaultSeekableTimeStreamHandler) {
            SeekableTimeStreamHandler.register(messenger, handler, playerId)
        }
    }
}
