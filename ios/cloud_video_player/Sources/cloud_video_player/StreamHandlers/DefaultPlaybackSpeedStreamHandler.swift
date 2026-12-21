// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Foundation

final class DefaultPlaybackSpeedStreamHandler: PlaybackSpeedStreamHandler {
  private var sink: PigeonEventSink<Double>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<Double>) {
    self.sink = sink
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
  }

  func send(_ speed: PlaybackSpeed) {
    let rate = Double(speed.rate)
    sink?.success(rate)
  }
}
