// Copyright 2026 Yandex LLC. All rights reserved.

package ru.yandex.video.cloud_video_player.player_engine

import android.content.Context
import java.util.UUID

internal class PlayerEngineStore(
    private val context: Context,
) {
    private val store = mutableMapOf<String, PlayerEngine>()

    fun addEngine(engine: PlayerEngine): String {
        val playerId = UUID.randomUUID().toString()
        store[playerId] = engine
        return playerId
    }

    fun getEngine(playerId: String): PlayerEngine? {
        return store[playerId]
    }

    fun removeEngine(playerId: String) {
        val engine = store.remove(playerId)
        engine?.dispose()
    }
}
