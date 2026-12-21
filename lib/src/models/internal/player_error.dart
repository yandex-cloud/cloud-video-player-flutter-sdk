// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';

@immutable
class PlayerError {
  const PlayerError({required this.description});

  final String description;

  @override
  String toString() => description;
}

extension PlayerErrorDTOMapper on PlayerErrorDTO {
  PlayerError toModel() => PlayerError(description: description);
}
