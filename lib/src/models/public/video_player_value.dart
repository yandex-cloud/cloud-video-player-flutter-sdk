// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:cloud_video_player/src/models/internal/models.dart';
import 'package:cloud_video_player/src/models/public/models.dart';

/// Состояние видеоплеера в определенный момент времени.
///
/// Текущее состояние доступно в свойстве `value` контроллера `VideoPlayerController`.
/// Чтобы отслеживать изменения, вызовите `addListener` или добавьте `ValueListenableBuilder` в дерево виджетов.
///
/// Методы `VideoPlayerValue` возвращают новое состояние. Для управления воспроизведением
/// вызывайте методы контроллера.
///
/// > **Важно:** До завершения инициализации плеера проверяйте только `isInitialized` и `hasError`.
/// > Остальные поля содержат значения по умолчанию.
///
/// ```dart
/// ValueListenableBuilder<VideoPlayerValue>(
///   valueListenable: controller,
///   builder: (context, value, child) {
///     if (value.hasError) {
///       return Text('Ошибка: ${value.errorDescription}');
///     }
///     if (!value.isInitialized) {
///       return const CircularProgressIndicator();
///     }
///     return Text('${value.position} / ${value.duration}');
///   },
/// );
/// ```
class VideoPlayerValue {
  const VideoPlayerValue._({
    this.duration = Duration.zero,
    this.position = Duration.zero,
    this.buffered = const <DurationRange>[],
    this.isInitialized = false,
    this.isPlaying = false,
    this.isLooping = false,
    this.isBuffering = false,
    this.isMuted = false,
    this.volume = 1.0,
    this.playbackSpeed = PlaybackSpeed.x100,
    this.errorDescription,
    this.isCompleted = false,
  });

  /// Создает состояние плеера до инициализации.
  factory VideoPlayerValue.uninitialized() => const VideoPlayerValue._();

  /// Создает начальное состояние плеера после инициализации.
  factory VideoPlayerValue.initialized() => const VideoPlayerValue._(isInitialized: true);

  /// Общая продолжительность видео.
  final Duration duration;

  /// Текущая позиция воспроизведения.
  final Duration position;

  /// Список буферизованных диапазонов.
  final List<DurationRange> buffered;

  /// Флаг завершения инициализации плеера.
  final bool isInitialized;

  /// Флаг активного воспроизведения.
  final bool isPlaying;

  /// Флаг зацикленного воспроизведения.
  final bool isLooping;

  /// Флаг активной буферизации.
  final bool isBuffering;

  /// Флаг отключенного звука.
  final bool isMuted;

  /// Текущий уровень громкости от `0.0` до `1.0`.
  final double volume;

  /// Текущая скорость воспроизведения.
  final PlaybackSpeed playbackSpeed;

  /// Описание ошибки воспроизведения. Если ошибок нет, значение равно `null`.
  final String? errorDescription;

  /// Флаг завершения воспроизведения.
  final bool isCompleted;

  /// Возвращает `true`, если `errorDescription` отличается от `null`.
  bool get hasError => errorDescription != null;

  /// Возвращает состояние с активным воспроизведением.
  VideoPlayerValue play() => _copyWith(isPlaying: true, isBuffering: false, isCompleted: false);

  /// Возвращает состояние, в котором воспроизведение приостановлено.
  VideoPlayerValue pause() => _copyWith(isPlaying: false, isBuffering: false, isCompleted: isCompleted);

  /// Возвращает состояние, в котором плеер загружает данные в буфер.
  VideoPlayerValue buffering() => _copyWith(isPlaying: false, isBuffering: true, isCompleted: isCompleted);

  /// Возвращает состояние после завершения воспроизведения.
  VideoPlayerValue completed() => _copyWith(isPlaying: false, isBuffering: false, isCompleted: true);

  /// Возвращает состояние после критической ошибки. Сохраняет значения `isInitialized` и `errorDescription`
  /// и сбрасывает остальные поля к значениям по умолчанию.
  VideoPlayerValue fatal() => VideoPlayerValue._(isInitialized: isInitialized, errorDescription: errorDescription);

  /// Возвращает новое значение с обновленной позицией воспроизведения.
  VideoPlayerValue withPosition(Duration position) => _copyWith(position: position);

  /// Возвращает новое значение с обновленной длительностью видео.
  VideoPlayerValue withDuration(Duration duration) => _copyWith(duration: duration);

  /// Возвращает новое значение с обновленными диапазонами буферизации.
  VideoPlayerValue withBuffered(List<DurationRange> buffered) => _copyWith(buffered: buffered);

  /// Возвращает новое значение с обновленным состоянием отключения звука.
  VideoPlayerValue withMuted(bool isMuted) => _copyWith(isMuted: isMuted);

  /// Возвращает новое значение с обновленным уровнем громкости.
  /// Задайте громкость в диапазоне от `0.0` до `1.0`.
  VideoPlayerValue withVolume(double volume) => _copyWith(volume: volume);

  /// Возвращает новое значение с обновленной скоростью воспроизведения.
  VideoPlayerValue withPlaybackSpeed(PlaybackSpeed speed) => _copyWith(playbackSpeed: speed);

  // plugin_docs: skip
  /// Возвращает новое значение с описанием ошибки.
  VideoPlayerValue withError(PlayerError error) => _copyWith(errorDescription: error.description);

  VideoPlayerValue _copyWith({
    Duration? duration,
    Duration? position,
    List<DurationRange>? buffered,
    bool? isInitialized,
    bool? isPlaying,
    bool? isLooping,
    bool? isBuffering,
    bool? isMuted,
    double? volume,
    PlaybackSpeed? playbackSpeed,
    String? errorDescription,
    bool? isCompleted,
  }) {
    return VideoPlayerValue._(
      duration: duration ?? this.duration,
      position: position ?? this.position,
      buffered: buffered ?? this.buffered,
      isInitialized: isInitialized ?? this.isInitialized,
      isPlaying: isPlaying ?? this.isPlaying,
      isLooping: isLooping ?? this.isLooping,
      isBuffering: isBuffering ?? this.isBuffering,
      isMuted: isMuted ?? this.isMuted,
      volume: volume ?? this.volume,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      errorDescription: errorDescription ?? this.errorDescription,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
