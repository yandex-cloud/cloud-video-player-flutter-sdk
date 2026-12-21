// Copyright 2026 Yandex LLC. All rights reserved.

import Foundation

final class DefaultVolumeStreamHandler: VolumeStreamHandler {
  private var sink: PigeonEventSink<Double>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<Double>) {
    self.sink = sink
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
  }

  func send(_ volume: Double) {
    sink?.success(volume)
  }
}
