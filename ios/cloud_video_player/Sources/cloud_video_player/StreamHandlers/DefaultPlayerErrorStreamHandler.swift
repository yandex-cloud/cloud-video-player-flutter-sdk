// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Foundation

final class DefaultPlayerErrorStreamHandler: PlayerErrorStreamHandler {
  private var sink: PigeonEventSink<PlayerErrorDTO>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<PlayerErrorDTO>) {
    self.sink = sink
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
  }

  func send(_ error: PlayerError) {
    let description = error.details.description
    sink?.success(PlayerErrorDTO(description: description))
  }
}
