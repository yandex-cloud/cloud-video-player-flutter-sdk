// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Foundation

extension Time {
  var milliseconds: Int64 {
    Int64(timeInterval) * 1000
  }
}
