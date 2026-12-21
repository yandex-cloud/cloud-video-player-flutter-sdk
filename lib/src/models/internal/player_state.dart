// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';

enum PlayerState { idle, fatal, buffering, play, pause, ended, preparing, cancelled, finished }

extension PlayerStateDTOMapper on PlayerStateDTO {
  PlayerState toModel() => switch (this) {
    PlayerStateDTO.idle => PlayerState.idle,
    PlayerStateDTO.fatal => PlayerState.fatal,
    PlayerStateDTO.buffering => PlayerState.buffering,
    PlayerStateDTO.play => PlayerState.play,
    PlayerStateDTO.pause => PlayerState.pause,
    PlayerStateDTO.ended => PlayerState.ended,
    PlayerStateDTO.preparing => PlayerState.preparing,
    PlayerStateDTO.cancelled => PlayerState.cancelled,
    PlayerStateDTO.finished => PlayerState.finished,
  };
}
