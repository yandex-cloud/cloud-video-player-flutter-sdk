// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.player_engine

import com.yandex.cloud.video.player.api.domain.CloudVideoPlayer
import com.yandex.cloud.video.player.api.model.VideoType
import com.yandex.cloud.video.player.api.model.config.PlaybackConfig
import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.FlutterError
import ru.yandex.video.cloud_video_player.pigeon.PlayerEngineHostApi
import ru.yandex.video.cloud_video_player.pigeon.VideoTypeDTO
import ru.yandex.video.cloud_video_player.pigeon.PlaybackConfigDTO
import ru.yandex.video.cloud_video_player.pigeon.DurationRangeDTO
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultBufferedTimeStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultCurrentTimeStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultFullScreenStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultMuteStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultPlayerErrorStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultPipStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultPlayerStateStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultPlaybackSpeedStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultSeekableTimeStreamHandler
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultVolumeStreamHandler

internal class PlayerEngine(
    private val player: CloudVideoPlayer,
    private val stateHandler: DefaultPlayerStateStreamHandler,
    private val errorHandler: DefaultPlayerErrorStreamHandler,
    private val muteHandler: DefaultMuteStreamHandler,
    private val seekableHandler: DefaultSeekableTimeStreamHandler,
    private val bufferedHandler: DefaultBufferedTimeStreamHandler,
    private val currentTimeHandler: DefaultCurrentTimeStreamHandler,
    private val fullScreenHandler: DefaultFullScreenStreamHandler,
    private val volumeHandler: DefaultVolumeStreamHandler,
    private val playbackSpeedHandler: DefaultPlaybackSpeedStreamHandler,
    private val pipHandler: DefaultPipStreamHandler,
) : PlayerEngineHostApi {

    val nativePlayer: CloudVideoPlayer get() = player
    var isFullScreen: Boolean = false

    fun registerStreamHandlers(messenger: BinaryMessenger, playerId: String) {
        PlayerEngineHostApi.setUp(messenger, this, playerId)

        DefaultPlayerStateStreamHandler.register(messenger, playerId, stateHandler)
        DefaultPlayerErrorStreamHandler.register(messenger, playerId, errorHandler)
        DefaultMuteStreamHandler.register(messenger, playerId, muteHandler)
        DefaultSeekableTimeStreamHandler.register(messenger, playerId, seekableHandler)
        DefaultBufferedTimeStreamHandler.register(messenger, playerId, bufferedHandler)
        DefaultCurrentTimeStreamHandler.register(messenger, playerId, currentTimeHandler)
        DefaultFullScreenStreamHandler.register(messenger, playerId, fullScreenHandler)
        DefaultVolumeStreamHandler.register(messenger, playerId, volumeHandler)
        DefaultPlaybackSpeedStreamHandler.register(messenger, playerId, playbackSpeedHandler)
        DefaultPipStreamHandler.register(messenger, playerId, pipHandler)
    }

    override fun setSource(url: String, config: PlaybackConfigDTO) {
        val playbackConfig = PlaybackConfig(
            contentUrl = url,
        ) {
            autoPlay = config.autoplay
            startPosition = config.startPosition
            isMuted = config.isMuted
        }
        player.setSource(playbackConfig)
    }

    override fun play() = player.play()

    override fun pause() = player.pause()

    override fun seekTo(ms: Long) = player.seekTo(ms)

    override fun setMute(isMuted: Boolean) = player.setMuted(isMuted)

    override fun setVolume(volume: Double) = player.setVolume(volume.toFloat())

    override fun canSetPlaybackSpeed(rate: Double): Boolean = rate >= 0

    override fun setPlaybackSpeed(rate: Double) {
        try {
            player.setPlaybackRate(rate.toFloat())
        } catch (e: Exception) {
            throw FlutterError(
                code="UNSUPPORTED_PLAYBACK_SPEED", 
                message="Failed to set playback speed"
            )
        }
    } 

    override fun getDuration(): Long = player.getDuration()

    override fun getCurrentTime(): Long = player.getCurrentTime()

    override fun getVolume(): Double = player.getVolume().toDouble()

    override fun getVideoType(): VideoTypeDTO {
        return when (player.getVideoType()) {
            VideoType.VOD -> VideoTypeDTO.VOD
            VideoType.LIVE -> VideoTypeDTO.LIVE
            VideoType.EVENT -> VideoTypeDTO.EVENT
            else -> VideoTypeDTO.UNKNOWN
        }
    }

    override fun getVideoSessionID(): String = player.getVideoSessionId()

    override fun getBufferedTimeRange(): List<DurationRangeDTO> {
        val range = player.getBufferedRange()
        return range?.let { listOf(DurationRangeDTO(from = it.startPosition, to = it.endPosition)) }
            ?: emptyList()
    }

    override fun getSeekableTimeRange(): List<DurationRangeDTO> {
        val range = player.getSeekableRange()
        return range?.let { listOf(DurationRangeDTO(from = it.startPosition, to = it.endPosition)) }
            ?: emptyList()
    }

    override fun getPlaybackSpeed(): Double = player.getPlaybackRate().toDouble()

    fun sendFullscreenEvent(isFullScreen: Boolean) {
        this.isFullScreen = isFullScreen
        fullScreenHandler.send(isFullScreen)
    }

    fun sendPipEvent(isInPip: Boolean) {
        pipHandler.send(isInPip)
    }

    fun dispose() {
        player.destroy()
    }
}
