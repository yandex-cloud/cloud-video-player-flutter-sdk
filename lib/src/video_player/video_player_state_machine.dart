// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';

import 'package:cloud_video_player/src/models/internal/models.dart';
import 'package:cloud_video_player/src/models/public/models.dart';
import 'package:cloud_video_player/src/player_engine/player_engine.dart';

class VideoPlayerStateMachine {
  VideoPlayerStateMachine({required PlayerEngine engine}) : _engine = engine {
    _setupSubscriptions();
  }

  final PlayerEngine _engine;
  final _currentValueController = StreamController<VideoPlayerValue>.broadcast();

  VideoPlayerValue _currentValue = VideoPlayerValue.initialized();

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<PlayerError>? _playerErrorSub;
  StreamSubscription<bool>? _muteSub;
  StreamSubscription<double>? _volumeSub;
  StreamSubscription<List<DurationRange>>? _bufferedTimeSub;
  StreamSubscription<Duration>? _currentTimeSub;
  StreamSubscription<PlaybackSpeed>? _playbackSpeedSub;
  StreamSubscription<Duration>? _durationSub;

  Stream<VideoPlayerValue> get valueStream => _currentValueController.stream;

  void reset() {
    _send(VideoPlayerValue.initialized());
  }

  Future<void> dispose() async {
    _playerStateSub?.cancel();
    _playerErrorSub?.cancel();
    _muteSub?.cancel();
    _volumeSub?.cancel();
    _bufferedTimeSub?.cancel();
    _currentTimeSub?.cancel();
    _playbackSpeedSub?.cancel();
    _durationSub?.cancel();
    await _currentValueController.close();
  }

  void _setupSubscriptions() {
    _playerStateSub = _engine.playerState.listen(_onPlayerState);
    _playerErrorSub = _engine.playerErrorStream.listen(_onPlayerError);
    _muteSub = _engine.muteStream.listen(_onMute);
    _volumeSub = _engine.volumeStream.listen(_onVolume);
    _bufferedTimeSub = _engine.bufferedTimeStream.listen(_onBufferedTime);
    _currentTimeSub = _engine.currentTimeStream.listen(_onCurrentTime);
    _playbackSpeedSub = _engine.playbackSpeedStream.listen(_onPlaybackSpeed);

    _durationSub = _engine.seekableTimeStream.asyncMap((_) => _engine.getDuration()).listen((duration) {
      _currentValue = _currentValue.withDuration(duration);
    });
  }

  void _send(VideoPlayerValue newValue) {
    _currentValue = newValue;
    _currentValueController.add(newValue);
  }

  void _onPlayerState(PlayerState state) {
    switch (state) {
      case PlayerState.play:
        _send(_currentValue.play());

      case PlayerState.pause:
        _send(_currentValue.pause());

      case PlayerState.buffering:
        _send(_currentValue.buffering());

      case PlayerState.ended:
      case PlayerState.finished:
        _send(_currentValue.completed());

      case PlayerState.fatal:
        _send(_currentValue.fatal());

      case PlayerState.idle:
      case PlayerState.preparing:
      case PlayerState.cancelled:
        _send(VideoPlayerValue.initialized());
    }
  }

  void _onPlayerError(PlayerError error) {
    _send(_currentValue.withError(error));
  }

  void _onMute(bool isMuted) {
    _send(_currentValue.withMuted(isMuted));
  }

  void _onVolume(double volume) {
    _send(_currentValue.withVolume(volume));
  }

  void _onBufferedTime(List<DurationRange> ranges) {
    _send(_currentValue.withBuffered(ranges));
  }

  void _onCurrentTime(Duration position) {
    _send(_currentValue.withPosition(position));
  }

  void _onPlaybackSpeed(PlaybackSpeed speed) {
    _send(_currentValue.withPlaybackSpeed(speed));
  }
}
