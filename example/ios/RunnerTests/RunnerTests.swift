// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import XCTest

@testable import cloud_video_player

final class RunnerTests: XCTestCase {
  func testCompletionStatesRemainDistinctInFlutter() {
    XCTAssertEqual(PlayerStatus.end.asPlayerStateDTO, .ended)
    XCTAssertEqual(PlayerStatus.finished.asPlayerStateDTO, .finished)
    XCTAssertEqual(PlayerStatus.cancelled.asPlayerStateDTO, .cancelled)
  }
}
