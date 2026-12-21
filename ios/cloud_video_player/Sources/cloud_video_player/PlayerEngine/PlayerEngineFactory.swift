// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Combine
import Flutter
import UIKit

public final class PlayerEngineFactory: NSObject, FlutterPlugin {
  private let messenger: any FlutterBinaryMessenger
  private let store: PlayerEngineStore

  init(store: PlayerEngineStore, messenger: any FlutterBinaryMessenger) {
    self.store = store
    self.messenger = messenger
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    let store = PlayerEngineStore()
    let messenger = registrar.messenger()
    let instance = PlayerEngineFactory(store: store, messenger: messenger)
    PlayerEngineFactoryHostApiSetup.setUp(binaryMessenger: messenger, api: instance)

    let skinFactory = PlayerSkinViewFactory(store: store, messenger: messenger)
    registrar.register(skinFactory, withId: PlayerSkinViewFactory.id)

    let surfaceFactory = PlayerSurfaceViewFactory(store: store, messenger: messenger)
    registrar.register(surfaceFactory, withId: PlayerSurfaceViewFactory.id)
  }
}

// MARK: - PlayerEngineFactoryHostApi

extension PlayerEngineFactory: PlayerEngineFactoryHostApi {
  func create(environment: EnvironmentDTO) throws -> String {
    let environment = environment.asEnvironment
    let engine = PlayerEngine(environment: environment)
    let playerId = store.addEngine(engine)

    PlayerEngineHostApiSetup.setUp(
      binaryMessenger: messenger,
      api: engine,
      messageChannelSuffix: playerId.description
    )
    engine.registerStreamHandlers(messenger: messenger, playerId: playerId)

    return playerId
  }

  func dispose(playerId: String) throws {
    store.removeEngine(with: playerId)
    PlayerEngineHostApiSetup.setUp(
      binaryMessenger: messenger,
      api: nil,
      messageChannelSuffix: playerId.description
    )
  }
}
