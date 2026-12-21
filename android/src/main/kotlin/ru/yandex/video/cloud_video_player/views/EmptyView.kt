// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.views

import android.content.Context
import android.view.View
import android.widget.FrameLayout
import io.flutter.plugin.platform.PlatformView

internal class EmptyView(context: Context) : PlatformView {
    private val view: FrameLayout = FrameLayout(context)

    override fun getView(): View {
        return view
    }

    override fun dispose() {
    }
}
