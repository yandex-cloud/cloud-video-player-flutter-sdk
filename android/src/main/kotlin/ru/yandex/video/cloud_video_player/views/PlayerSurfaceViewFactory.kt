// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.views

import android.content.Context
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.VideoPlayerSurfaceHostApi
import ru.yandex.video.cloud_video_player.pip.ActivityHolder
import ru.yandex.video.cloud_video_player.player_engine.PlayerEngineStore

internal class PlayerSurfaceViewFactory(
    private val store: PlayerEngineStore,
    private val messenger: BinaryMessenger,
    private val activityHolder: ActivityHolder,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val playerId = args as? String ?: return EmptyView(context)

        val engine = store.getEngine(playerId) ?: return EmptyView(context)

        val view = PlayerSurfaceView(context, engine, activityHolder, onDispose = {
            VideoPlayerSurfaceHostApi.setUp(messenger, null, viewId.toString())
        })
        VideoPlayerSurfaceHostApi.setUp(messenger, view, viewId.toString())
        return view
    }
}
