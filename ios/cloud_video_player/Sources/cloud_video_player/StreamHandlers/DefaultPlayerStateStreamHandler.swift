// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Foundation

final class DefaultPlayerStateStreamHandler: PlayerStateStreamHandler {
  private var sink: PigeonEventSink<PlayerStateDTO>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<PlayerStateDTO>) {
    self.sink = sink
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
  }

  func send(_ state: PlayerStatus) {
    let dto = state.asPlayerStateDTO
    sink?.success(dto)
  }
}
