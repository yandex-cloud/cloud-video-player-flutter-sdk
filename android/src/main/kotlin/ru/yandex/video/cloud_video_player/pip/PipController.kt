// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.pip

import android.app.Activity
import android.app.PendingIntent
import android.app.PictureInPictureParams
import android.app.RemoteAction
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.drawable.Icon
import android.os.Build
import android.util.Log
import android.util.Rational
import androidx.annotation.MainThread
import androidx.annotation.RequiresApi
import com.yandex.cloud.video.player.api.domain.CloudVideoPlayer
import com.yandex.cloud.video.player.api.domain.listener.PlayerStateListener
import com.yandex.cloud.video.player.api.model.PlayerState
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry
import java.util.concurrent.atomic.AtomicInteger
import ru.yandex.video.cloud_video_player.R
import com.yandex.cloud.video.player.ui.R as UiR

/**
 * Инкапсулирует логику Picture-in-Picture для платформенной вью.
 *
 * На Android PiP управляется на уровне Activity, поэтому контроллер берёт
 * текущую Activity из [ActivityHolder] и:
 *  - входит в PiP вручную ([enterPipMode]) с соотношением сторон по размеру видео
 *    и стандартными кнопками управления (перемотка назад, play/pause, перемотка
 *    вперёд);
 *  - включает авто-вход в PiP ([setAutoEnterEnabled]) — нативно через
 *    `setAutoEnterEnabled` на API 31+, а на API 24–30 эмулирует его, входя в PiP
 *    по `onUserLeaveHint` (нажатие Home / переключение приложений);
 *  - отслеживает вход/выход из PiP через [PipModeNotifier] (хост-Activity
 *    пробрасывает `onPictureInPictureModeChanged`) и сообщает об этом через
 *    [onPipModeChanged] — нужно, чтобы скин скрывал контролы, а Flutter сворачивал
 *    UI до одного видео;
 *  - пока активен PiP, слушает нажатия кнопок (через [BroadcastReceiver]) и
 *    обновляет иконку play/pause по состоянию плеера.
 */
internal class PipController(
    private val activityHolder: ActivityHolder,
    private val player: CloudVideoPlayer,
    private val onPipModeChanged: (isInPipMode: Boolean) -> Unit = {},
) {

    // Уникальный id экземпляра — чтобы у нескольких плееров в одной Activity не
    // пересекались action броадкаста и requestCode'ы PendingIntent'ов кнопок PiP.
    private val instanceId = INSTANCE_COUNTER.incrementAndGet()

    private var autoEnterEnabled = false
    private var registeredBinding: ActivityPluginBinding? = null
    private var lastReportedPipMode = false

    private var controlReceiverContext: Context? = null

    private val userLeaveHintListener = PluginRegistry.UserLeaveHintListener {
        // На API 31+ авто-вход обеспечивает система через setAutoEnterEnabled,
        // поэтому вручную входим в PiP только на более старых версиях.
        if (autoEnterEnabled && Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            enterPipMode()
        }
    }

    private val pipModeListener: (Boolean) -> Unit = { isInPipMode ->
        applyPipMode(isInPipMode)
    }

    // binding пересоздаётся при смене конфигурации (поворот) — перепривязываем
    // userLeaveHint к новому, иначе авто-PiP по Home (API <31) перестаёт работать.
    private val bindingListener: (ActivityPluginBinding?) -> Unit = { binding ->
        rebindUserLeaveHint(binding)
    }

    // Иконка play/pause зависит от состояния плеера, поэтому пока активен PiP
    // переобновляем набор кнопок при каждой смене состояния.
    private val playbackStateListener = PlayerStateListener {
        updatePipActions()
    }

    // Нажатия кнопок PiP приходят сюда через PendingIntent-броадкасты.
    private val controlReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            when (intent?.getIntExtra(EXTRA_CONTROL, CONTROL_NONE)) {
                CONTROL_PLAY_PAUSE -> if (isPlaying()) player.pause() else player.play()
                CONTROL_SEEK_BACK -> seekBy(-SEEK_INCREMENT_MS)
                CONTROL_SEEK_FORWARD -> seekBy(SEEK_INCREMENT_MS)
            }
        }
    }

    @MainThread
    fun attach() {
        PipModeNotifier.addListener(pipModeListener)

        activityHolder.addBindingListener(bindingListener)
        rebindUserLeaveHint(activityHolder.binding)

        applyPipMode(currentPipMode())
    }

    @MainThread
    fun detach() {
        PipModeNotifier.removeListener(pipModeListener)

        activityHolder.removeBindingListener(bindingListener)
        rebindUserLeaveHint(null)

        stopPip()
    }

    private fun rebindUserLeaveHint(binding: ActivityPluginBinding?) {
        registeredBinding?.removeOnUserLeaveHintListener(userLeaveHintListener)
        registeredBinding = binding
        binding?.addOnUserLeaveHintListener(userLeaveHintListener)
    }

    @MainThread
    fun setAutoEnterEnabled(isEnabled: Boolean) {
        autoEnterEnabled = isEnabled
        // buildParams() уже применяет autoEnterEnabled (см. там), поэтому просто
        // пересобираем параметры.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val activity = activityHolder.activity ?: return
            applyPipParams(activity)
        }
    }

    @MainThread
    fun enterPipMode() {
        val activity = activityHolder.activity ?: return
        runCatching {
            when {
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ->
                    activity.enterPictureInPictureMode(buildParams().build())
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.N ->
                    @Suppress("DEPRECATION") activity.enterPictureInPictureMode()
            }
        }.onFailure { Log.w(TAG, "Failed to enter PiP. $PIP_SETUP_HINT", it) }
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun applyPipParams(activity: Activity) {
        runCatching { activity.setPictureInPictureParams(buildParams().build()) }
            .onFailure { Log.w(TAG, "Failed to apply PictureInPictureParams. $PIP_SETUP_HINT", it) }
    }

    private fun applyPipMode(isInPipMode: Boolean) {
        if (isInPipMode == lastReportedPipMode) return
        lastReportedPipMode = isInPipMode

        if (isInPipMode) {
            startPip()
        } else {
            stopPip()
        }
        onPipModeChanged(isInPipMode)
    }

    private fun startPip() {
        registerControlReceiver()
        // getLastValue = true — сразу выставить корректную иконку play/pause.
        player.addPlayerStateChangeListener(getLastValue = true, listener = playbackStateListener)
    }

    private fun stopPip() {
        unregisterControlReceiver()
        player.removePlayerStateChangeListener(playbackStateListener)
    }

    private fun currentPipMode(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            activityHolder.activity?.isInPictureInPictureMode == true
        } else {
            false
        }
    }

    // BUFFERING трактуем как воспроизведение, чтобы иконка не дёргалась на докачке во время плэйбэка.
    private fun isPlaying(): Boolean {
        val playerState = player.getPlayerState()
        return playerState == PlayerState.PLAY || playerState == PlayerState.BUFFERING
    }

    private fun seekBy(deltaMs: Long) {
        val duration = player.getDuration()
        var target = player.getCurrentTime() + deltaMs
        if (target < 0) {
            target = 0
        }
        if (duration in 1..<target) {
            target = duration
        }
        player.seekTo(target)
    }

    private fun updatePipActions() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val activity = activityHolder.activity ?: return
        if (!activity.isInPictureInPictureMode) return
        applyPipParams(activity)
    }

    private fun registerControlReceiver() {
        if (controlReceiverContext != null) return
        val context = activityHolder.activity?.applicationContext ?: return
        val filter = IntentFilter(controlAction(context))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(controlReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            context.registerReceiver(controlReceiver, filter, controlPermission(context), null)
        }
        controlReceiverContext = context
    }

    private fun unregisterControlReceiver() {
        val context = controlReceiverContext ?: return
        context.unregisterReceiver(controlReceiver)
        controlReceiverContext = null
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun buildParams(): PictureInPictureParams.Builder {
        val builder = PictureInPictureParams.Builder()
        calculateAspectRatio()?.let { builder.setAspectRatio(it) }
        builder.setActions(setupRemoteActions())
        // Переносим авто-вход через все пересборки параметров (в т.ч. из
        // updatePipActions при смене состояния плеера) — иначе он сбрасывается
        // в false при первом же обновлении кнопок внутри PiP.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setAutoEnterEnabled(autoEnterEnabled)
        }
        return builder
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun setupRemoteActions(): List<RemoteAction> {
        val activity = activityHolder.activity ?: return emptyList()

        val playPause = if (isPlaying()) {
            buildRemoteAction(activity, UiR.drawable.cloud_video_player_icon_pause, R.string.cloud_video_player_pip_action_pause, CONTROL_PLAY_PAUSE)
        } else {
            buildRemoteAction(activity, UiR.drawable.cloud_video_player_icon_play, R.string.cloud_video_player_pip_action_play, CONTROL_PLAY_PAUSE)
        }

        return listOf(
            buildRemoteAction(activity, UiR.drawable.cloud_video_player_icon_rewind, R.string.cloud_video_player_pip_action_rewind, CONTROL_SEEK_BACK),
            playPause,
            buildRemoteAction(activity, UiR.drawable.cloud_video_player_icon_seek_forward, R.string.cloud_video_player_pip_action_forward, CONTROL_SEEK_FORWARD),
        )
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun buildRemoteAction(context: Context, iconRes: Int, titleRes: Int, control: Int): RemoteAction {
        val intent = Intent(controlAction(context))
            .setPackage(context.packageName)
            .putExtra(EXTRA_CONTROL, control)

        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val requestCode = instanceId * REQUEST_CODE_STRIDE + control
        val pendingIntent = PendingIntent.getBroadcast(context, requestCode, intent, flags)

        val icon = Icon.createWithResource(context, iconRes)
        val title = context.getString(titleRes)
        return RemoteAction(icon, title, title, pendingIntent)
    }

    private fun controlAction(context: Context): String =
        "${context.packageName}.$ACTION_PIP_CONTROL.$instanceId"

    private fun controlPermission(context: Context): String =
        "${context.packageName}.$PERMISSION_PIP_CONTROL"

    /**
     * Соотношение сторон PiP-окна по размеру видео, ограниченное допустимым на
     * Android диапазоном (примерно от 1:2.39 до 2.39:1) — иначе система кидает
     * IllegalArgumentException. Возвращает `null`, если размер видео ещё неизвестен.
     */
    private fun calculateAspectRatio(): Rational? {
        val size = player.getVideoSize()
        val width = size.width
        val height = size.height
        if (width <= 0 || height <= 0) return null

        val rational = Rational(width, height)
        return when {
            rational.toFloat() < MIN_ASPECT_RATIO -> MIN_RATIONAL
            rational.toFloat() > MAX_ASPECT_RATIO -> MAX_RATIONAL
            else -> rational
        }
    }

    private companion object {
        private val INSTANCE_COUNTER = AtomicInteger(0)

        // Шаг между requestCode'ами соседних экземпляров; должен превышать число
        // возможных значений control (CONTROL_*).
        const val REQUEST_CODE_STRIDE = 10

        const val MIN_ASPECT_RATIO = 0.4184f
        const val MAX_ASPECT_RATIO = 2.39f

        val MIN_RATIONAL = Rational(4184, 10000) // 1:2.39
        val MAX_RATIONAL = Rational(239, 100) // 2.39:1

        const val ACTION_PIP_CONTROL = "cloud_video_player.PIP_CONTROL"
        const val PERMISSION_PIP_CONTROL = "PIP_CONTROL"
        const val EXTRA_CONTROL = "control"

        const val CONTROL_NONE = -1
        const val CONTROL_PLAY_PAUSE = 1
        const val CONTROL_SEEK_BACK = 2
        const val CONTROL_SEEK_FORWARD = 3

        const val SEEK_INCREMENT_MS = 10_000L

        const val TAG = "PipController"

        const val PIP_SETUP_HINT =
            "Make sure the host Activity declares android:supportsPictureInPicture=\"true\" " +
                "in AndroidManifest.xml and that the device supports PiP."
    }
}
