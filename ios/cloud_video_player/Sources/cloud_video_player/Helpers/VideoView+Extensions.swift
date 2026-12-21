// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayerUI
import Foundation

extension VideoView {
  func attach(engine: PlayerEngine) {
    let player = engine.player
    attach(player: player)
  }
}
