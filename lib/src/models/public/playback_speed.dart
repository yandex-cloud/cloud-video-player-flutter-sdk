// Copyright 2026 Yandex LLC. All rights reserved.

/// Скорость воспроизведения видео.
///
/// Выберите стандартную скорость из списка `allCases` или задайте коэффициент в конструкторе.
class PlaybackSpeed {
  /// Задает скорость воспроизведения.
  const PlaybackSpeed({required this.rate});

  /// Коэффициент скорости воспроизведения. Значение `1.0` соответствует обычной скорости.
  final double rate;

  /// Пауза (`rate` равен `0`).
  static const PlaybackSpeed paused = PlaybackSpeed(rate: 0);

  /// Скорость 0,25×.
  static const PlaybackSpeed x025 = PlaybackSpeed(rate: 0.25);

  /// Скорость 0,5×.
  static const PlaybackSpeed x050 = PlaybackSpeed(rate: 0.5);

  /// Скорость 0,75×.
  static const PlaybackSpeed x075 = PlaybackSpeed(rate: 0.75);

  /// Нормальная скорость 1×.
  static const PlaybackSpeed x100 = PlaybackSpeed(rate: 1);

  /// Скорость 1,25×.
  static const PlaybackSpeed x125 = PlaybackSpeed(rate: 1.25);

  /// Скорость 1,5×.
  static const PlaybackSpeed x150 = PlaybackSpeed(rate: 1.5);

  /// Скорость 1,75×.
  static const PlaybackSpeed x175 = PlaybackSpeed(rate: 1.75);

  /// Скорость 2×.
  static const PlaybackSpeed x200 = PlaybackSpeed(rate: 2);

  /// Список всех стандартных скоростей воспроизведения, кроме `paused`.
  static const List<PlaybackSpeed> allCases = [x025, x050, x075, x100, x125, x150, x175, x200];

  /// Возвращает `true`, если `other` — объект `PlaybackSpeed` с таким же коэффициентом скорости.
  @override
  bool operator ==(Object other) => other is PlaybackSpeed && other.rate == rate;

  /// Returns: Хеш-код на основе коэффициента скорости.
  @override
  int get hashCode => rate.hashCode;

  /// Returns: строковое представление коэффициента скорости.
  @override
  String toString() {
    return rate.toString();
  }
}
