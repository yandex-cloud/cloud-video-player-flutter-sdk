// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';

/// Временной диапазон видео.
///
/// Плеер возвращает такие диапазоны для загруженных участков видео и участков, доступных для перемотки.
@immutable
class DurationRange {
  /// Создает временной диапазон.
  const DurationRange({required this.from, required this.to});

  /// Начало диапазона.
  final Duration from;

  /// Конец диапазона.
  final Duration to;
}

extension DurationRangeDTOMapper on DurationRangeDTO {
  DurationRange toModel() => DurationRange(
    from: Duration(milliseconds: from),
    to: Duration(milliseconds: to),
  );
}
