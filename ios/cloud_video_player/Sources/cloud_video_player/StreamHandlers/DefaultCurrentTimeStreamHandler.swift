// Copyright 2026 Yandex LLC. All rights reserved.

import Foundation

final class DefaultCurrentTimeStreamHandler: CurrentTimeStreamHandler {
  private var sink: PigeonEventSink<Int64>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<Int64>) {
    self.sink = sink
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
  }

  func send(_ interval: TimeInterval) {
    let dto = Int64(interval * 1000)
    sink?.success(dto)
  }
}
