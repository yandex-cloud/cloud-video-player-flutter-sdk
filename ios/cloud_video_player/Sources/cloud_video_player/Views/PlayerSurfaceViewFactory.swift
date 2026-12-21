// Copyright 2026 Yandex LLC. All rights reserved.

import Flutter
import UIKit
import CloudVideoPlayer

final class PlayerSurfaceViewFactory: NSObject, FlutterPlatformViewFactory {
  static let id = "ru.yandex.cloud_video_player.player_surface_view"
  private let store: PlayerEngineStore
  private let messenger: FlutterBinaryMessenger

  init(store: PlayerEngineStore, messenger: FlutterBinaryMessenger) {
    self.store = store
    self.messenger = messenger
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    guard let id = args as? String, let engine = store.engine(with: id) else {
      return EmptyView()
    }
    return PlayerSurfaceView(engine: engine, messenger: messenger, viewId: viewId)
  }
}
