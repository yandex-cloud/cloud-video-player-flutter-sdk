// Copyright 2026 Yandex LLC. All rights reserved.

import Foundation
import CloudVideoPlayer

final class DefaultBufferedTimeStreamHandler: BufferedTimeStreamHandler {
  private var sink: PigeonEventSink<[DurationRangeDTO]>?

  override func onListen(withArguments arguments: Any?, sink: PigeonEventSink<[DurationRangeDTO]>) {
    self.sink = sink
  }

  override func onCancel(withArguments arguments: Any?) {
    sink = nil
  }

  func send(_ ranges: [Range<Time>]) {
    let dtos = ranges.map { range in
      DurationRangeDTO(from: range.lowerBound.milliseconds, to: range.upperBound.milliseconds)
    }
    sink?.success(dtos)
  }
}
