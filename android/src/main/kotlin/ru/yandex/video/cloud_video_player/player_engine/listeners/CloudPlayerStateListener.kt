// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.player_engine.listeners

import com.yandex.cloud.video.player.api.domain.listener.PlayerStateListener
import com.yandex.cloud.video.player.api.model.PlayerState
import ru.yandex.video.cloud_video_player.pigeon.PlayerStateDTO
import ru.yandex.video.cloud_video_player.stream_handlers.DefaultPlayerStateStreamHandler

internal class CloudPlayerStateListener(
    private val handler: DefaultPlayerStateStreamHandler
) : PlayerStateListener {

    override fun onPlayerStateChanged(state: Int) {
        val dto = when (state) {
            PlayerState.PLAY -> PlayerStateDTO.PLAY
            PlayerState.PAUSE -> PlayerStateDTO.PAUSE
            PlayerState.BUFFERING -> PlayerStateDTO.BUFFERING
            PlayerState.ENDED -> PlayerStateDTO.ENDED
            PlayerState.IDLE -> PlayerStateDTO.IDLE
            PlayerState.FATAL -> PlayerStateDTO.FATAL
            PlayerState.PREPARING -> PlayerStateDTO.PREPARING
            PlayerState.CANCELLED -> PlayerStateDTO.CANCELLED
            PlayerState.FINISHED -> PlayerStateDTO.FINISHED
            else -> PlayerStateDTO.IDLE
        }
        handler.send(dto)
    }
}
