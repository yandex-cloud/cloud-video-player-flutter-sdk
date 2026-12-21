// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.views

import android.content.Context
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pigeon.VideoPlayerSkinHostApi
import ru.yandex.video.cloud_video_player.pip.ActivityHolder
import ru.yandex.video.cloud_video_player.player_engine.PlayerEngineStore

internal class PlayerSkinViewFactory(
    private val store: PlayerEngineStore,
    private val messenger: BinaryMessenger,
    private val activityHolder: ActivityHolder,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val playerId = args as? String ?: return EmptyView(context)

        val engine = store.getEngine(playerId) ?: return EmptyView(context)

        val view = PlayerSkinView(context, engine, activityHolder, onDispose = {
            VideoPlayerSkinHostApi.setUp(messenger, null, viewId.toString())
        })
        VideoPlayerSkinHostApi.setUp(messenger, view, viewId.toString())
        return view
    }
}
