// Copyright 2026 Yandex LLC. All rights reserved.

import Foundation

/// При подписке передаёт последнее известное состояние PiP, затем сообщает о его изменениях
final class DefaultPipStreamHandler: IsInPipStreamHandler {
  private var sink: PigeonEventSink<Bool>?
  private var lastValue: Bool = false

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<Bool>) {
    assert(Thread.isMainThread, "DefaultPipStreamHandler must be used on the main thread")
    self.sink = sink
    sink.success(lastValue)
  }

  override func onCancel(withArguments arguments: Any?) {
    assert(Thread.isMainThread, "DefaultPipStreamHandler must be used on the main thread")
    sink = nil
  }

  func send(_ isInPip: Bool) {
    assert(Thread.isMainThread, "DefaultPipStreamHandler must be used on the main thread")
    guard isInPip != lastValue else { return }
    lastValue = isInPip
    sink?.success(isInPip)
  }
}
