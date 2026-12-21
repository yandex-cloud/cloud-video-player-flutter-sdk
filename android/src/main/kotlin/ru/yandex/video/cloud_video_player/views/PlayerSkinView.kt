// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.views

import android.content.Context
import android.graphics.BitmapFactory
import android.graphics.drawable.BitmapDrawable
import android.view.View
import com.yandex.cloud.video.player.ui.CloudVideoPlayerSkinView
import io.flutter.plugin.platform.PlatformView
import ru.yandex.video.cloud_video_player.player_engine.PlayerEngine
import ru.yandex.video.cloud_video_player.pigeon.VideoPlayerSkinHostApi
import ru.yandex.video.cloud_video_player.pip.ActivityHolder
import ru.yandex.video.cloud_video_player.pip.PipController

internal class PlayerSkinView(
    context: Context,
    private val engine: PlayerEngine,
    activityHolder: ActivityHolder,
    private val onDispose: () -> Unit,
) : PlatformView, VideoPlayerSkinHostApi {

    private val skinView = CloudVideoPlayerSkinView(context)

    private val pipController = PipController(
        activityHolder = activityHolder,
        player = engine.nativePlayer,
        onPipModeChanged = { isInPip ->
            // Скин скрывает свои контролы в PiP и восстанавливает при выходе.
            skinView.isInPipMode = isInPip
            // Flutter сворачивает UI до одного видео (в PiP попадает всё окно Activity).
            engine.sendPipEvent(isInPip)
        },
    )

    init {
        skinView.player = engine.nativePlayer
        skinView.isFullScreen = engine.isFullScreen

        skinView.fullscreenButtonClickListener = CloudVideoPlayerSkinView.FullscreenButtonClickListener { isFullScreen ->
            skinView.isFullScreen = isFullScreen
            engine.sendFullscreenEvent(isFullScreen)
        }

        pipController.attach()
    }

    override fun getView(): View = skinView

    override fun dispose() {
        pipController.detach()
        skinView.player = null
        skinView.fullscreenButtonClickListener = null
        onDispose()
    }

    override fun setFullScreen(isFullScreen: Boolean) {
        engine.isFullScreen = isFullScreen
        skinView.isFullScreen = isFullScreen
    }

    override fun setAutoPictureInPicture(isEnabled: Boolean) {
        pipController.setAutoEnterEnabled(isEnabled)
    }

    override fun enterPipMode() {
        pipController.enterPipMode()
    }

    override fun setupLogo(imageData: ByteArray) {
        val bitmap = BitmapFactory.decodeByteArray(imageData, 0, imageData.size)
        skinView.logoDrawable = bitmap?.let { BitmapDrawable(skinView.resources, it) }
    }
}
