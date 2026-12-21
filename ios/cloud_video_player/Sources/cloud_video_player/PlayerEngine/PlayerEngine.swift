// Copyright 2026 Yandex LLC. All rights reserved.

import CloudVideoPlayer
import Combine
import Flutter
import Foundation

final class PlayerEngine {
  let player: YaPlayer

  private let playerStateStreamHandler = DefaultPlayerStateStreamHandler()
  private let muteStreamHandler = DefaultMuteStreamHandler()
  private let volumeStreamHandler = DefaultVolumeStreamHandler()
  private let playerErrorStreamHandler = DefaultPlayerErrorStreamHandler()
  private let seekableTimeStreamHandler = DefaultSeekableTimeStreamHandler()
  private let bufferedTimeStreamHandler = DefaultBufferedTimeStreamHandler()
  private let currentTimeStreamHandler = DefaultCurrentTimeStreamHandler()
  private let playbackSpeedStreamHandler = DefaultPlaybackSpeedStreamHandler()
  private let pipStreamHandler = DefaultPipStreamHandler()

  private var cancellables: Set<AnyCancellable> = []

  init(environment: Environment) {
    player = environment.player()
  }

  func registerStreamHandlers(messenger: any FlutterBinaryMessenger, playerId: String) {
    registerPlayerStateStreamHandler(messenger: messenger, playerId: playerId)
    registerMuteStreamHandler(messenger: messenger, playerId: playerId)
    registerVolumeStreamHandler(messenger: messenger, playerId: playerId)
    registerPlayerErrorStreamHandler(messenger: messenger, playerId: playerId)
    registerSeekableTimeStreamHandler(messenger: messenger, playerId: playerId)
    registerBufferedTimeStreamHandler(messenger: messenger, playerId: playerId)
    registerCurrentTimeStreamHandler(messenger: messenger, playerId: playerId)
    registerPlaybackSpeedStreamHandler(messenger: messenger, playerId: playerId)
    registerPipStreamHandler(messenger: messenger, playerId: playerId)
  }

  private func registerPipStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultPipStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: pipStreamHandler
    )
  }

  /// Передаёт во Flutter состояние PiP, полученное от представления плеера
  func sendPipEvent(_ isInPip: Bool) {
    pipStreamHandler.send(isInPip)
  }

  private func registerPlayerStateStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultPlayerStateStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: playerStateStreamHandler
    )
    player.playerStatusDidChange()
      .sink { [weak self] state in
        self?.playerStateStreamHandler.send(state)
      }
      .store(in: &cancellables)
  }

  private func registerMuteStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultMuteStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: muteStreamHandler
    )
    player.isMutedDidChange()
      .sink { [weak self] isMuted in
        self?.muteStreamHandler.send(isMuted)
      }
      .store(in: &cancellables)
  }

  private func registerVolumeStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultVolumeStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: volumeStreamHandler
    )
    player.volumeDidChange()
      .sink { [weak self] volume in
        self?.volumeStreamHandler.send(Double(volume))
      }
      .store(in: &cancellables)
  }

  private func registerPlayerErrorStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultPlayerErrorStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: playerErrorStreamHandler
    )
    player.errorDidDetected()
      .filter { $0.type == .fatal }
      .sink { [weak self] error in
        self?.playerErrorStreamHandler.send(error)
      }
      .store(in: &cancellables)
  }

  private func registerSeekableTimeStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultSeekableTimeStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: seekableTimeStreamHandler
    )
    player.seekableTimeRangeDidChange()
      .sink { [weak self] ranges in
        self?.seekableTimeStreamHandler.send(ranges)
      }
      .store(in: &cancellables)
  }

  private func registerBufferedTimeStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultBufferedTimeStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: bufferedTimeStreamHandler
    )
    player.bufferTimeRangesDidChange()
      .sink { [weak self] ranges in
        self?.bufferedTimeStreamHandler.send(ranges)
      }
      .store(in: &cancellables)
  }

  private func registerCurrentTimeStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultCurrentTimeStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: currentTimeStreamHandler
    )
    player.periodicTimePublisher(interval: 0.1)
      .sink { [weak self] internval in
        self?.currentTimeStreamHandler.send(internval)
      }
      .store(in: &cancellables)
  }

  private func registerPlaybackSpeedStreamHandler(messenger: any FlutterBinaryMessenger, playerId: String) {
    DefaultPlaybackSpeedStreamHandler.register(
      with: messenger,
      instanceName: playerId.description,
      streamHandler: playbackSpeedStreamHandler
    )
    player.playbackSpeedDidChange()
      .sink { [weak self] speed in
        self?.playbackSpeedStreamHandler.send(speed)
      }
      .store(in: &cancellables)
  }
}

// MARK: - PlayerEngineHostApi

extension PlayerEngine: PlayerEngineHostApi {
  func setSource(url: String, config: PlaybackConfigDTO) throws {
    guard let url = URL(string: url), let source = ContentIdEndpoint(url: url) else {
      player.reset()
      throw PigeonError(
        code: "UNSUPPORTED_SOURCE",
        message: "Unsupported URL",
        details: nil
      )
    }
    let startPosition = Time(ms: config.startPosition)
    let config = PlaybackConfig(
      autoplay: config.autoplay,
      isMuted: config.isMuted,
      startPosition: startPosition
    )
    player.set(source: source, config: config)
  }

  func play() throws {
    player.play()
  }

  func pause() throws {
    player.pause()
  }

  func seekTo(ms: Int64) throws {
    Task {
      let time = Time(ms: ms)
      await player.seek(to: time)
    }
  }

  func setMute(isMuted: Bool) throws {
    player.set(isMute: isMuted)
  }

  func setVolume(volume: Double) throws {
    player.set(volume: Float(volume))
  }

  func canSetPlaybackSpeed(rate: Double) throws -> Bool {
    let speed = PlaybackSpeed(rate: Float(rate))
    return player.canSet(playbackSpeed: speed)
  }

  func setPlaybackSpeed(rate: Double) throws {
    let speed = PlaybackSpeed(rate: Float(rate))
    do {
      try player.set(playbackSpeed: speed)
    } catch {
      throw PigeonError(
        code: "UNSUPPORTED_PLAYBACK_SPEED",
        message: "Failed to set playback speed",
        details: nil
      )
    }
  }

  func getDuration() throws -> Int64 {
    player.duration?.milliseconds ?? 0
  }

  func getCurrentTime() throws -> Int64 {
    player.currentTime?.milliseconds ?? 0
  }

  func getVideoType() throws -> VideoTypeDTO {
    guard let videoType = player.videoType else { return .unknown }
    switch videoType {
      case .vod:
        return .vod
      case .live:
        return .live
      case .event:
        return .event
      case .unknown:
        return .unknown
    }
  }

  func getVideoSessionID() throws -> String {
    player.vsid
  }

  func getVolume() throws -> Double {
    Double(player.volume ?? 0.0)
  }

  func getPlaybackSpeed() throws -> Double {
    let rate = player.playbackSpeed.rate
    return Double(rate)
  }

  func getBufferedTimeRange() throws -> [DurationRangeDTO] {
    player.bufferTimeRanges.map { bufferedTimeRange in
      DurationRangeDTO(
        from: bufferedTimeRange.lowerBound.milliseconds,
        to: bufferedTimeRange.upperBound.milliseconds
      )
    }
  }

  func getSeekableTimeRange() throws -> [DurationRangeDTO] {
    player.seekableTimeRanges.map { seekableTimeRange in
      DurationRangeDTO(
        from: seekableTimeRange.lowerBound.milliseconds,
        to: seekableTimeRange.upperBound.milliseconds
      )
    }
  }
}
