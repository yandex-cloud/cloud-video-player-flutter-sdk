// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import CloudVideoPlayerUI
import Combine
import Flutter
import UIKit

final class PlayerSkinView: NSObject, FlutterPlatformView {
  private let messenger: FlutterBinaryMessenger
  private let viewId: Int64

  private let engine: PlayerEngine
  private var videoView: VideoView?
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
    return videoView ?? UIView()
  }

  private func setupView() {
    let videoView = CloudVideoPlayerUI.VideoView()
    videoView.attach(engine: engine)
    self.videoView = videoView
    observePictureInPictureIfNeeded()
  }

  /// Если при создании представления PiP-контроллер недоступен,
  /// повторяем попытку подписки при вызове PiP-команды
  private func observePictureInPictureIfNeeded() {
    guard pipCancellable == nil, let pipController = videoView?.getPipController() else { return }
    pipCancellable = pipController.observeIsInPictureInPicture { [weak self] isInPip in
      self?.engine.sendPipEvent(isInPip)
    }
  }

  private func setupHostApi() {
    VideoPlayerSkinHostApiSetup.setUp(
      binaryMessenger: messenger,
      api: self,
      messageChannelSuffix: viewId.description
    )
  }

  private func cleanupHostApi() {
    VideoPlayerSkinHostApiSetup.setUp(
      binaryMessenger: messenger,
      api: nil,
      messageChannelSuffix: viewId.description
    )
  }
}

// MARK: - VideoPlayerSkinHostApi

extension PlayerSkinView: VideoPlayerSkinHostApi {
  func dispose() throws {
    cleanupHostApi()
  }

  func setAutoPictureInPicture(isEnabled: Bool) throws {
    observePictureInPictureIfNeeded()
    let pipController = videoView?.getPipController()
    pipController?.canStartPictureInPictureAutomatically = isEnabled
  }

  func enterPipMode() throws {
    observePictureInPictureIfNeeded()
    let pipController = videoView?.getPipController()
    pipController?.start()
  }

  func setupLogo(imageData: FlutterStandardTypedData) throws {
    guard let image = UIImage(data: imageData.data) else {
      throw PigeonError(code: "INVALID_IMAGE", message: "Cannot decode image data", details: nil)
    }
    videoView?.setupLogo { imageView in
      imageView.image = image
    }
  }

  func setFullScreen(isFullScreen: Bool) throws { }
}
