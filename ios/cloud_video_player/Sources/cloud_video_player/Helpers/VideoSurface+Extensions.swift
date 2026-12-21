// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Foundation

extension VideoSurface {
  func attach(engine: PlayerEngine) {
    let player = engine.player
    attach(player: player)
  }
}
