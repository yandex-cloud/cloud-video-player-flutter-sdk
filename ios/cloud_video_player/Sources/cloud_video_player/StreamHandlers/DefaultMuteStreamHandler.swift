// Copyright 2026 Yandex LLC. All rights reserved.

import Foundation

final class DefaultMuteStreamHandler: MuteStreamHandler {
  private var sink: PigeonEventSink<Bool>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<Bool>) {
    self.sink = sink
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
  }

  func send(_ isMuted: Bool) {
    sink?.success(isMuted)
  }
}
