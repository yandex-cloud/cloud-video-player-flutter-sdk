// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.player_engine.listeners

import com.yandex.cloud.video.player.api.domain.listener.PlayerListener
import com.yandex.cloud.video.player.api.model.exception.PlaybackException
import com.yandex.cloud.video.player.api.model.video.PositionRange
import ru.yandex.video.cloud_video_player.pigeon.DurationRangeDTO
import ru.yandex.video.cloud_video_player.pigeon.PlayerErrorDTO
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultBufferedTimeStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultCurrentTimeStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultMuteStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultPlayerErrorStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultPlaybackSpeedStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultSeekableTimeStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultVolumeStreamHandler

internal class CloudPlayerEventListener(
    private val bufferedHandler: DefaultBufferedTimeStreamHandler,
    private val currentTimeHandler: DefaultCurrentTimeStreamHandler,
    private val muteHandler: DefaultMuteStreamHandler,
    private val errorHandler: DefaultPlayerErrorStreamHandler,
    private val seekableHandler: DefaultSeekableTimeStreamHandler,
    private val volumeHandler: DefaultVolumeStreamHandler,
    private val playbackSpeedHandler: DefaultPlaybackSpeedStreamHandler,
) : PlayerListener {

    override fun onPlaybackError(playbackException: PlaybackException) {
        val errorDto = PlayerErrorDTO(description = playbackException.message ?: "Unknown playback error")
        errorHandler.send(errorDto)
    }

    override fun onVolumeChanged(volume: Float, muted: Boolean) {
        muteHandler.send(muted)
        volumeHandler.send(volume.toDouble())
    }

    override fun onPlaybackRateChanged(rate: Float) {
        playbackSpeedHandler.send(rate.toDouble())
    }

    override fun onSeekableRangeChanged(seekableRange: PositionRange) {
        val dto = DurationRangeDTO(from = seekableRange.startPosition, to = seekableRange.endPosition)
        seekableHandler.send(listOf(dto))
    }

    override fun onBufferedRangeChanged(bufferedRange: PositionRange) {
        val dto = DurationRangeDTO(from = bufferedRange.startPosition, to = bufferedRange.endPosition)
        bufferedHandler.send(listOf(dto))
    }

    override fun onCurrentTimeChanged(currentTime: Long) {
        currentTimeHandler.send(currentTime)
    }
}
