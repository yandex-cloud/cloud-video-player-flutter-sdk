// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';
import 'package:cloud_video_player/src/models/public/models.dart';
import 'package:cloud_video_player/src/models/internal/models.dart';
import 'package:cloud_video_player/src/models/public/mappers.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart' as pigeon;
import 'package:flutter/services.dart';

class PlayerEngine {
  PlayerEngine({required this.playerId}) : _api = pigeon.PlayerEngineHostApi(messageChannelSuffix: playerId) {
    _playerErrorSub = pigeon
        .playerError(instanceName: playerId)
        .map((dto) => dto.toModel())
        .listen(_errorController.add);
  }

  final String playerId;
  final pigeon.PlayerEngineHostApi _api;

  final _errorController = StreamController<PlayerError>.broadcast();
  StreamSubscription<PlayerError>? _playerErrorSub;

  Stream<PlayerState> get playerState => pigeon.playerState(instanceName: playerId).map((dto) => dto.toModel());

  Stream<PlayerError> get playerErrorStream => _errorController.stream;

  Stream<bool> get muteStream => pigeon.mute(instanceName: playerId);

  Stream<double> get volumeStream => pigeon.volume(instanceName: playerId);

  Stream<List<DurationRange>> get seekableTimeStream => pigeon
      .seekableTime(instanceName: playerId)
      .map((list) => list.cast<pigeon.DurationRangeDTO>().map((dto) => dto.toModel()).toList());

  Stream<List<DurationRange>> get bufferedTimeStream => pigeon
      .bufferedTime(instanceName: playerId)
      .map((list) => list.cast<pigeon.DurationRangeDTO>().map((dto) => dto.toModel()).toList());

  Stream<Duration> get currentTimeStream =>
      pigeon.currentTime(instanceName: playerId).map((ms) => Duration(milliseconds: ms));

  Stream<PlaybackSpeed> get playbackSpeedStream =>
      pigeon.playbackSpeed(instanceName: playerId).map((rate) => PlaybackSpeed(rate: rate));

  Future<void> setSource(Uri url, PlaybackConfig playbackConfig) async {
    try {
      final dto = PlaybackConfigDTO(
        autoplay: playbackConfig.autoplay,
        isMuted: playbackConfig.isMuted,
        startPosition: playbackConfig.startPosition.inMilliseconds,
      );
      await _api.setSource(url.toString(), dto);
    } on PlatformException catch (e) {
      _reportError(e);
    }
  }

  Future<void> play() => _api.play();

  Future<void> pause() => _api.pause();

  Future<void> seekTo(Duration position) => _api.seekTo(position.inMilliseconds);

  Future<void> setMute(bool isMuted) => _api.setMute(isMuted);

  Future<void> setVolume(double volume) => _api.setVolume(volume);
  Future<bool> canSetPlaybackSpeed(PlaybackSpeed speed) async {
    return await _api.canSetPlaybackSpeed(speed.rate);
  }

  Future<void> setPlaybackSpeed(PlaybackSpeed speed) async {
    try {
      await _api.setPlaybackSpeed(speed.rate);
    } on PlatformException catch (e) {
      _reportError(e);
    }
  }

  Future<PlaybackSpeed> getPlaybackSpeed() async {
    final rate = await _api.getPlaybackSpeed();
    return PlaybackSpeed(rate: rate);
  }

  Future<Duration> getDuration() async {
    final ms = await _api.getDuration();
    return Duration(milliseconds: ms);
  }

  Future<Duration> getCurrentTime() async {
    final ms = await _api.getCurrentTime();
    return Duration(milliseconds: ms);
  }

  Future<VideoType> getVideoType() async {
    final dto = await _api.getVideoType();
    return dto.toModel();
  }

  Future<String> getVideoSessionID() => _api.getVideoSessionID();

  Future<double> getVolume() => _api.getVolume();

  Future<List<DurationRange>> getBufferedTimeRanges() async {
    final dto = await _api.getBufferedTimeRange();
    return dto.map((dto) => dto.toModel()).toList();
  }

  Future<List<DurationRange>> getSeekableTimeRanges() async {
    final dto = await _api.getSeekableTimeRange();
    return dto.map((dto) => dto.toModel()).toList();
  }

  Future<void> dispose() async {
    await _playerErrorSub?.cancel();
    await _errorController.close();
  }

  // Ответ на вызов, сделанный до dispose(), может прийти уже после него.
  void _reportError(PlatformException e) {
    if (_errorController.isClosed) return;
    _errorController.add(PlayerError(description: e.message ?? e.code));
  }
}
