// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';

/// Тип видеоконтента.
enum VideoType {
  /// Видео по запросу (Video on Demand).
  vod,

  /// Прямая трансляция.
  live,

  /// Запланированное событие с фиксированным временем начала и окончания.
  event,

  /// Тип контента не определен.
  unknown,
}

extension VideoTypeDTOMapper on VideoTypeDTO {
  VideoType toModel() => switch (this) {
    VideoTypeDTO.vod => VideoType.vod,
    VideoTypeDTO.live => VideoType.live,
    VideoTypeDTO.event => VideoType.event,
    VideoTypeDTO.unknown => VideoType.unknown,
  };
}
