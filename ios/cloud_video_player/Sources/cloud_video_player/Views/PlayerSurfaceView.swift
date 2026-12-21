// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Combine
import Flutter
import UIKit

final class PlayerSurfaceView: NSObject, FlutterPlatformView {
  private let messenger: FlutterBinaryMessenger
  private let viewId: Int64

  private let engine: PlayerEngine
  private let container = UIView()
  private var surfaceView: VideoSurface?
  private var pipCancellable: AnyCancellable?

  init(engine: PlayerEngine, messenger: FlutterBinaryMessenger, viewId: Int64) {
    self.messenger = messenger
    self.viewId = viewId
    self.engine = engine
    super.init()
    setupView()
    setupHostApi()
  }

  func view() -> UIView {
    container
  }

  private func setupView() {
    let surfaceView = VideoSurface()
    surfaceView.attach(engine: engine)
    surfaceView.translatesAutoresizingMaskIntoConstraints = false
    surfaceView.fill(container)
    self.surfaceView = surfaceView
    observePictureInPictureIfNeeded()
  }

  /// Если при создании представления PiP-контроллер недоступен,
  /// повторяем попытку подписки при вызове PiP-команды
  private func observePictureInPictureIfNeeded() {
    guard pipCancellable == nil, let pipController = surfaceView?.getPipController() else { return }
    pipCancellable = pipController.observeIsInPictureInPicture { [weak self] isInPip in
      self?.engine.sendPipEvent(isInPip)
    }
  }

  private func setupHostApi() {
    VideoPlayerSurfaceHostApiSetup.setUp(
      binaryMessenger: messenger,
      api: self,
      messageChannelSuffix: viewId.description
    )
  }

  private func cleanupHostApi() {
    VideoPlayerSurfaceHostApiSetup.setUp(
      binaryMessenger: messenger,
      api: nil,
      messageChannelSuffix: viewId.description
    )
  }
}

// MARK: - VideoPlayerSurfaceHostApi

extension PlayerSurfaceView: VideoPlayerSurfaceHostApi {
  func dispose() throws {
    cleanupHostApi()
  }

  func setAutoPictureInPicture(isEnabled: Bool) throws {
    observePictureInPictureIfNeeded()
    let pipController = surfaceView?.getPipController()
    pipController?.canStartPictureInPictureAutomatically = isEnabled
  }

  func enterPipMode() throws {
    observePictureInPictureIfNeeded()
    let pipController = surfaceView?.getPipController()
    pipController?.start()
  }
}
