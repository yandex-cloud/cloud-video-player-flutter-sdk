// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.views

import android.content.Context
import android.view.SurfaceView
import android.view.View
import io.flutter.plugin.platform.PlatformView
import ru.yandex.video.cloud_video_player.player_engine.PlayerEngine
import ru.yandex.video.cloud_video_player.pigeon.VideoPlayerSurfaceHostApi
import ru.yandex.video.cloud_video_player.pip.ActivityHolder
import ru.yandex.video.cloud_video_player.pip.PipController

internal class PlayerSurfaceView(
    context: Context,
    engine: PlayerEngine,
    activityHolder: ActivityHolder,
    private val onDispose: () -> Unit,
) : PlatformView, VideoPlayerSurfaceHostApi {

    private val surfaceView: SurfaceView = SurfaceView(context)
    private val player = engine.nativePlayer
    private val pipController = PipController(
        activityHolder = activityHolder,
        player = player,
        // Сообщаем Flutter о входе/выходе из PiP, чтобы он свернул UI до одного видео.
        onPipModeChanged = { isInPip -> engine.sendPipEvent(isInPip) },
    )

    init {
        player.setVideoSurfaceView(surfaceView)
        pipController.attach()
    }

    override fun getView(): View = surfaceView

    override fun dispose() {
        pipController.detach()
        player.clearVideoSurfaceView(surfaceView)
        onDispose()
    }

    override fun setAutoPictureInPicture(isEnabled: Boolean) {
        pipController.setAutoEnterEnabled(isEnabled)
    }

    override fun enterPipMode() {
        pipController.enterPipMode()
    }
}
