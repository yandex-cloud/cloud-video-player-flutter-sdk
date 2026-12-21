// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.pip

import android.app.Activity
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import java.util.concurrent.CopyOnWriteArraySet

/**
 * Хранит текущий [ActivityPluginBinding], чтобы платформенные вью имели доступ
 * к Activity (необходима для Picture-in-Picture, который на Android управляется
 * на уровне Activity, а не плеера/вью).
 *
 * Заполняется и очищается в [ru.yandex.video.cloud_video_player.player_engine.PlayerEngineFactory]
 * через колбэки ActivityAware. При смене конфигурации (поворот экрана) binding
 * пересоздаётся, поэтому слушатели уведомляются через [addBindingListener], чтобы
 * перепривязать свои listener'ы к новому binding.
 */
internal class ActivityHolder {
    private val bindingListeners = CopyOnWriteArraySet<(ActivityPluginBinding?) -> Unit>()

    var binding: ActivityPluginBinding? = null
        set(value) {
            if (field === value) return
            field = value
            bindingListeners.forEach { it(value) }
        }

    val activity: Activity? get() = binding?.activity

    fun addBindingListener(listener: (ActivityPluginBinding?) -> Unit) {
        bindingListeners.add(listener)
    }

    fun removeBindingListener(listener: (ActivityPluginBinding?) -> Unit) {
        bindingListeners.remove(listener)
    }
}
