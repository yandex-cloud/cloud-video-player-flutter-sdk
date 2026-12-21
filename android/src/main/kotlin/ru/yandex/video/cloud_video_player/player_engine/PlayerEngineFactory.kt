// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.player_engine

import android.content.Context
import android.net.Uri
import com.yandex.cloud.video.player.api.domain.CloudVideoPlayer
import com.yandex.cloud.video.player.api.domain.factory.CloudVideoPlayerFactory
import com.yandex.cloud.video.player.api.model.config.PlayerInitConfig
import com.yandex.cloud.video.player.api.model.config.tracking.TrackingConfig
import com.yandex.cloud.video.player.api.model.config.tracking.TrackingUrlParams
import com.yandex.cloud.video.player.getInstance
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger
import ru.yandex.video.cloud_video_player.pip.ActivityHolder
import ru.yandex.video.cloud_video_player.pigeon.EnvironmentDTO
import ru.yandex.video.cloud_video_player.pigeon.PlayerEngineFactoryHostApi
import ru.yandex.video.cloud_video_player.pigeon.PlayerEngineHostApi
import ru.yandex.video.cloud_video_player.pigeon.FlutterError
import ru.yandex.video.cloud_video_player.player_engine.listeners.CloudPlayerStateListener
import ru.yandex.video.cloud_video_player.player_engine.listeners.CloudPlayerEventListener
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
import ru.yandex.video.cloud_video_player.views.PlayerSkinViewFactory
import ru.yandex.video.cloud_video_player.views.PlayerSurfaceViewFactory

internal class PlayerEngineFactory : FlutterPlugin, ActivityAware, PlayerEngineFactoryHostApi {

    private lateinit var store: PlayerEngineStore
    private lateinit var messenger: BinaryMessenger
    private lateinit var context: Context

    private val activityHolder = ActivityHolder()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        messenger = binding.binaryMessenger
        context = binding.applicationContext

        store = PlayerEngineStore(context)

        PlayerEngineFactoryHostApi.setUp(messenger, this)

        binding.platformViewRegistry.registerViewFactory(
            "ru.yandex.cloud_video_player.player_skin_view",
            PlayerSkinViewFactory(store, messenger, activityHolder)
        )
        binding.platformViewRegistry.registerViewFactory(
            "ru.yandex.cloud_video_player.player_surface_view",
            PlayerSurfaceViewFactory(store, messenger, activityHolder)
        )
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        PlayerEngineFactoryHostApi.setUp(binding.binaryMessenger, null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityHolder.binding = binding
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityHolder.binding = binding
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityHolder.binding = null
    }

    override fun onDetachedFromActivity() {
        activityHolder.binding = null
    }

    override fun create(environment: EnvironmentDTO): String {
        val initConfig = PlayerInitConfig(usePlayerInitThread = false) {
            trackingConfig = environment.toTrackingConfig()
        }

        val nativePlayer = CloudVideoPlayerFactory.getInstance().createPlayer(
            context = context,
            config = initConfig,
        )

        val stateHandler = DefaultPlayerStateStreamHandler()
        val errorHandler = DefaultPlayerErrorStreamHandler()
        val muteHandler = DefaultMuteStreamHandler()
        val seekableHandler = DefaultSeekableTimeStreamHandler()
        val bufferedHandler = DefaultBufferedTimeStreamHandler()
        val currentTimeHandler = DefaultCurrentTimeStreamHandler()
        val fullScreenHandler = DefaultFullScreenStreamHandler()
        val volumeHandler = DefaultVolumeStreamHandler()
        val playbackSpeedHandler = DefaultPlaybackSpeedStreamHandler()
        val pipHandler = DefaultPipStreamHandler()

        val engine = PlayerEngine(
            player = nativePlayer,
            stateHandler = stateHandler,
            errorHandler = errorHandler,
            muteHandler = muteHandler,
            seekableHandler = seekableHandler,
            bufferedHandler = bufferedHandler,
            currentTimeHandler = currentTimeHandler,
            fullScreenHandler = fullScreenHandler,
            volumeHandler = volumeHandler,
            playbackSpeedHandler = playbackSpeedHandler,
            pipHandler = pipHandler,
        )

        val playerId = store.addEngine(engine)

        engine.registerStreamHandlers(messenger, playerId)

        setupPlayerListeners(nativePlayer, stateHandler, errorHandler, muteHandler, seekableHandler, bufferedHandler, currentTimeHandler, volumeHandler, playbackSpeedHandler)

        return playerId
    }

    private fun setupPlayerListeners(
        player: CloudVideoPlayer,
        stateHandler: DefaultPlayerStateStreamHandler,
        errorHandler: DefaultPlayerErrorStreamHandler,
        muteHandler: DefaultMuteStreamHandler,
        seekableHandler: DefaultSeekableTimeStreamHandler,
        bufferedHandler: DefaultBufferedTimeStreamHandler,
        currentTimeHandler: DefaultCurrentTimeStreamHandler,
        volumeHandler: DefaultVolumeStreamHandler,
        playbackSpeedHandler: DefaultPlaybackSpeedStreamHandler,
    ) {
        val stateListener = CloudPlayerStateListener(stateHandler)
        val eventListener = CloudPlayerEventListener(
            bufferedHandler, currentTimeHandler, muteHandler, errorHandler, seekableHandler, volumeHandler, playbackSpeedHandler
        )

        player.addPlayerStateChangeListener(getLastValue = true, listener = stateListener)
        player.addPlayerListener(eventListener)
    }

    override fun dispose(playerId: String) {
        // Снимаем каналы команд до destroy: иначе они держат PlayerEngine (а с ним и плеер)
        // и продолжают доставлять вызовы в уничтоженный плеер. EventChannel-хендлеры не снимаем:
        // они держат только sink, а поздний cancel подписки из Dart упал бы в MissingPluginException.
        PlayerEngineHostApi.setUp(messenger, null, playerId)
        store.removeEngine(playerId)
    }
}

fun EnvironmentDTO.toTrackingConfig(): TrackingConfig {
    val trackingUrlParams = this.telemetryEndpoint?.let { endpoint ->
        val uri = try { 
            Uri.parse(endpoint.url)
        } catch(e: Exception) {
            throw FlutterError(
                code="INVALID_URL", 
                message="Failed to setup telemetry from $endpoint"
            )
        }
        
        TrackingUrlParams(
            scheme = uri.scheme.orEmpty(),
            host = uri.host.orEmpty(),
            pathSegments = uri.encodedPath.orEmpty(),
        )
    }

    return TrackingConfig.Builder()
        .setTrackingUrlParams(trackingUrlParams)
        .setClientUserId(this.userId)
        .build()
}