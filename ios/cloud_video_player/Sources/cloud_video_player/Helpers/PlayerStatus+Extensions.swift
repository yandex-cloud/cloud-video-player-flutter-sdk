// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Foundation

extension PlayerStatus {
  var asPlayerStateDTO: PlayerStateDTO {
    switch self {
      case .idle:
        return .idle
      case .fatal:
        return .fatal
      case .preparing:
        return .preparing
      case .cancelled:
        return .cancelled
      case .finished:
        return .finished
      case .play:
        return .play
      case .pause:
        return .pause
      case .buffering:
        return .buffering
      case .end:
        return .ended
    }
  }
}
