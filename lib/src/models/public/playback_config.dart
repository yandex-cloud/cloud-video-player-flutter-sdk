// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';

/// Параметры воспроизведения видео.
///
/// Передайте параметры вторым аргументом метода `VideoPlayerController.setSource`.
/// По умолчанию видео запускается вручную, со звуком и с начала записи.
///
/// В примере плеер автоматически запускает видео без звука с отметки 30 секунд.
/// `player` — инициализированный контроллер, а `url` — адрес видео типа `Uri`.
///
/// ```dart
/// const config = PlaybackConfig(
///   autoplay: true,
///   isMuted: true,
///   startPosition: Duration(seconds: 30),
/// );
/// await player.setSource(url, config);
/// ```
@immutable
class PlaybackConfig {
  /// Создает набор параметров воспроизведения.
  const PlaybackConfig({this.autoplay = false, this.isMuted = false, this.startPosition = Duration.zero});

  /// Если указано `true`, плеер запускает видео автоматически.
  final bool autoplay;

  /// Если указано `true`, плеер запускает видео без звука.
  final bool isMuted;

  /// Начальная позиция воспроизведения.
  final Duration startPosition;
}

extension PlaybackConfigDTOMapper on PlaybackConfigDTO {
  PlaybackConfig toModel() => PlaybackConfig(
    autoplay: autoplay,
    isMuted: isMuted,
    startPosition: Duration(milliseconds: startPosition),
  );
}
