// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Combine
import Foundation

extension PictureInPictureController {
  /// Поток состояния PiP: `true` — вошли, `false` — вышли.
  ///
  /// willStart/didStart → true, willStop/didStop/failed → false. На true берём
  /// самое раннее событие (willStart), removeDuplicates() убирает повторы внутри
  /// фазы — наружу уходит только смена состояния.
  func observeIsInPictureInPicture(_ onChange: @escaping (Bool) -> Void) -> AnyCancellable {
    pipStatusEventsDispenser
      .map { event in
        switch event {
        case .willStart, .didStart: return true
        case .willStop, .didStop, .failed: return false
        }
      }
      .removeDuplicates()
      .sink(receiveValue: onChange)
  }
}
