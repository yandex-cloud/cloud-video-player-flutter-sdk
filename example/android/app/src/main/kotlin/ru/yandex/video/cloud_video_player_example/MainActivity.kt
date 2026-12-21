// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player_example

import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import ru.yandex.video.cloud_video_player.pip.PipModeNotifier

class MainActivity : FlutterActivity() {

    // Flutter не пробрасывает onPictureInPictureModeChanged плагинам, поэтому
    // хост-Activity обязана сообщить плееру о смене режима PiP — иначе плеер не
    // узнает о входе/выходе и не свернёт UI до одного видео.
    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: Configuration,
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        PipModeNotifier.notifyPipModeChanged(isInPictureInPictureMode)
    }
}
