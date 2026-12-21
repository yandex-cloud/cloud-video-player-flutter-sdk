// Copyright 2026 Yandex LLC. All rights reserved.

import Foundation

final class PlayerEngineStore {
  private let lock = NSLock()
  private var store: [String: PlayerEngine] = [:]

  @discardableResult
  func addEngine(_ engine: PlayerEngine) -> String {
    lock.withLock {
      let playerId = UUID().uuidString
      store[playerId] = engine
      return playerId
    }
  }

  @discardableResult
  func removeEngine(with id: String) -> PlayerEngine? {
    lock.withLock {
      return store.removeValue(forKey: id)
    }
  }

  func engine(with id: String) -> PlayerEngine? {
    lock.withLock {
      return store[id]
    }
  }
}
