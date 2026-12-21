// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';
import 'package:cloud_video_player/src/player_engine/player_engine.dart';
import 'package:cloud_video_player/src/player_engine/player_engine_factory.dart';
import 'package:cloud_video_player/src/video_player/video_player_state_machine.dart';
import 'package:cloud_video_player/cloud_video_player.dart';
import 'package:flutter/foundation.dart';

/// Контроллер для управления воспроизведением видео и отслеживания состояния плеера.
///
/// Текущее состояние плеера доступно в свойстве `value`. Чтобы отслеживать изменения,
/// вызовите `addListener` или используйте виджет `ValueListenableBuilder`.
///
/// Чтобы воспроизвести видео:
///
/// 1. Создайте контроллер с помощью `VideoPlayerController.environment`.
///
/// 2. Вызовите `initialize()` и дождитесь завершения инициализации.
///
/// 3. Передайте ссылку на видео и параметры воспроизведения в `setSource()`.
///    Если автозапуск выключен, вызовите `play()` для начала воспроизведения.
///
/// 4. Когда плеер больше не нужен, вызовите `dispose()`.
///
/// ```dart
/// final controller = VideoPlayerController.environment(
///   TelemetryEnvironment(from: '<идентификатор_приложения>'),
/// );
///
/// await controller.initialize();
///
/// // Подпишитесь на изменения состояния до загрузки видео.
/// controller.addListener(() {
///   final value = controller.value;
///   if (value.hasError) debugPrint('Ошибка: ${value.errorDescription}');
/// });
///
/// await controller.setSource(
///   Uri.parse('<ссылка_на_видео>'),
///   PlaybackConfig(autoplay: true),
/// );
///
/// // При закрытии экрана освободите ресурсы плеера.
/// // await controller.dispose();
/// ```
///
/// ## Настройка режима «Картинка в картинке» на Android
///
/// Чтобы приложение реагировало на переходы в режим «Картинка в картинке» (Picture-in-Picture, PiP):
///
/// 1. В файле `AndroidManifest.xml` для нужного элемента `<activity>` укажите `android:supportsPictureInPicture="true"`
///    и добавьте `screenSize|smallestScreenSize|screenLayout|orientation` в `android:configChanges`.
///
/// 2. Переопределите метод `Activity.onPictureInPictureModeChanged` и вызовите в нем
///    `PipModeNotifier.notifyPipModeChanged(isInPictureInPictureMode)`.
///
/// Без вызова `notifyPipModeChanged` плеер перейдет в режим PiP, но поток [pictureInPictureChanges]
/// не сообщит об этом приложению. Пример настройки есть в классе `MainActivity` в каталоге `example/`.
class VideoPlayerController extends ValueNotifier<VideoPlayerValue> {
  /// Создает контроллер с указанными настройками телеметрии.
  ///
  /// - environment: Настройки телеметрии для этого плеера.
  VideoPlayerController.environment(TelemetryEnvironment environment)
    : _environment = environment,
      super(VideoPlayerValue.uninitialized());

  /// Уникальный идентификатор экземпляра плеера. `null` до инициализации.
  String? get playerId => _engine?.playerId;

  final TelemetryEnvironment _environment;
  final PlayerEngineFactory _factory = PlayerEngineFactory();

  PlayerEngine? _engine;
  VideoPlayerStateMachine? _stateMachine;
  StreamSubscription<VideoPlayerValue>? _stateMachineSub;
  bool _isDisposed = false;

  bool _autoPictureInPicture = false;
  Stream<bool>? _pictureInPictureChanges;
  Future<void> Function(bool isEnabled)? _applyAutoPictureInPicture;
  Future<void> Function()? _performEnterPipMode;

  /// Освобождает ресурсы плеера.
  ///
  /// После вызова `dispose()` использовать контроллер повторно нельзя.
  @override
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await _stateMachineSub?.cancel();
    await _stateMachine?.dispose();
    await _engine?.dispose();
    final playerId = _engine?.playerId;
    if (playerId != null) {
      await _factory.dispose(playerId);
    }
    _applyAutoPictureInPicture = null;
    _performEnterPipMode = null;
    _pictureInPictureChanges = null;
    super.dispose();
  }

  // plugin_docs: skip
  @override
  void removeListener(VoidCallback listener) {
    if (!_isDisposed) {
      super.removeListener(listener);
    }
  }

  /// Инициализирует плеер и подготавливает его к воспроизведению.
  ///
  /// Дождитесь завершения инициализации перед вызовом `setSource()`.
  Future<void> initialize() async {
    final engine = await _factory.create(_environment);
    _engine = engine;

    final stateMachine = VideoPlayerStateMachine(engine: engine);
    _stateMachine = stateMachine;
    _stateMachineSub = stateMachine.valueStream.listen((newValue) {
      if (!_isDisposed) value = newValue;
    });
  }

  /// Устанавливает источник видео и конфигурацию воспроизведения.
  ///
  /// Плеер может сообщить об ошибке загрузки уже после завершения вызова.
  /// Отслеживайте `VideoPlayerValue.hasError` и читайте описание ошибки в `VideoPlayerValue.errorDescription`.
  ///
  /// - url: Прямая ссылка на видео.
  /// - config: Параметры воспроизведения.
  Future<void> setSource(Uri url, PlaybackConfig config) async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return;
    _stateMachine?.reset();
    await engine.setSource(url, config);
  }

  /// Запускает воспроизведение.
  Future<void> play() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return;
    await engine.play();
  }

  /// Ставит воспроизведение на паузу.
  Future<void> pause() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return;
    await engine.pause();
  }

  /// Перематывает воспроизведение на заданную позицию.
  ///
  /// - position: Целевая позиция воспроизведения.
  Future<void> seekTo(Duration position) async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return;
    await engine.seekTo(position);
  }

  /// Включает или отключает звук.
  ///
  /// - isMuted: `true` — отключить звук, `false` — включить.
  Future<void> setMute(bool isMuted) async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return;
    await engine.setMute(isMuted);
  }

  /// Устанавливает уровень громкости.
  ///
  /// - volume: Уровень громкости от `0.0` до `1.0`.
  Future<void> setVolume(double volume) async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return;
    await engine.setVolume(volume);
  }

  /// Возвращает текущий уровень громкости. Актуальное значение также доступно
  /// в `VideoPlayerValue.volume`.
  ///
  /// Returns: уровень громкости от `0.0` до `1.0`.
  Future<double> getVolume() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return value.volume;
    return engine.getVolume();
  }

  /// Проверяет, поддерживается ли заданная скорость воспроизведения.
  ///
  /// - speed: Скорость воспроизведения для проверки.
  ///
  /// Returns: `true`, если скорость поддерживается.
  Future<bool> canSetPlaybackSpeed(PlaybackSpeed speed) async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return false;
    return engine.canSetPlaybackSpeed(speed);
  }

  /// Устанавливает скорость воспроизведения.
  ///
  /// - speed: Скорость воспроизведения.
  Future<void> setPlaybackSpeed(PlaybackSpeed speed) async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return;
    await engine.setPlaybackSpeed(speed);
  }

  /// Возвращает общую продолжительность текущего видео. Актуальное значение
  /// также доступно в `VideoPlayerValue.duration`.
  ///
  /// Returns: общая продолжительность видео.
  Future<Duration> getDuration() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return value.duration;
    return engine.getDuration();
  }

  /// Возвращает текущую позицию воспроизведения. Актуальное значение также
  /// доступно в `VideoPlayerValue.position`.
  ///
  /// Returns: текущая позиция воспроизведения.
  Future<Duration> getCurrentTime() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return value.position;
    return engine.getCurrentTime();
  }

  /// Возвращает тип текущего видеоконтента.
  ///
  /// Returns: тип видеоконтента.
  Future<VideoType> getVideoType() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return VideoType.unknown;
    return engine.getVideoType();
  }

  /// Возвращает идентификатор текущей сессии воспроизведения.
  ///
  /// Returns: идентификатор сессии или `null`, если сессия недоступна.
  Future<String?> getVideoSessionID() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return null;
    return engine.getVideoSessionID();
  }

  /// Возвращает список буферизованных диапазонов. Актуальное значение также
  /// доступно в `VideoPlayerValue.buffered`.
  ///
  /// Returns: список буферизованных диапазонов.
  Future<List<DurationRange>> getBufferedTimeRanges() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return const [];
    return engine.getBufferedTimeRanges();
  }

  /// Возвращает список диапазонов, доступных для перемотки.
  ///
  /// Returns: список диапазонов, доступных для перемотки.
  Future<List<DurationRange>> getSeekableTimeRanges() async {
    _requireEngine();
    final engine = _engine;
    if (_isDisposed || engine == null) return const [];
    return engine.getSeekableTimeRanges();
  }

  /// При входе в режим PiP поток передает всем подписчикам `true`, при выходе — `false`.
  /// На платформах, кроме Android и iOS, поток пуст.
  Stream<bool> get pictureInPictureChanges {
    _requireEngine();
    final id = playerId;
    if (id == null) return const Stream<bool>.empty();
    final platform = defaultTargetPlatform;
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) {
      return const Stream<bool>.empty();
    }
    return _pictureInPictureChanges ??= isInPip(instanceName: id);
  }

  /// Включает или отключает автоматический переход в режим PiP.
  ///
  /// - isEnabled: `true` — включить автоматический PiP, `false` — отключить.
  Future<void> setAutoPictureInPicture(bool isEnabled) async {
    _autoPictureInPicture = isEnabled;
    await _applyAutoPictureInPicture?.call(isEnabled);
  }

  /// Запрашивает переход в режим PiP.
  ///
  /// Вызовите метод у `VideoPlayerSkinController` или `VideoPlayerSurfaceController` после того,
  /// как соответствующий виджет создаст нативное представление плеера.
  /// Если вызвать метод раньше или использовать базовый `VideoPlayerController`, плеер проигнорирует запрос.
  Future<void> enterPipMode() async {
    await _performEnterPipMode?.call();
  }

  /// Привязывает PiP-команды к нативному host API текущей view. Вызывается
  /// подклассами из `setupViewApi`.
  ///
  /// View может пересоздаваться (вход в PiP, фулскрин), а настройка авто-PiP
  /// живёт на стороне view/Activity, поэтому при каждой привязке переприменяем
  /// текущее значение auto-PiP к новому host API.
  @protected
  void bindPictureInPicture({
    required Future<void> Function(bool isEnabled) setAutoPictureInPicture,
    required Future<void> Function() enterPipMode,
  }) {
    _applyAutoPictureInPicture = setAutoPictureInPicture;
    _performEnterPipMode = enterPipMode;
    unawaited(
      setAutoPictureInPicture(_autoPictureInPicture).catchError((Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'cloud_video_player',
            context: ErrorDescription('re-applying auto picture-in-picture to a newly bound view'),
          ),
        );
      }),
    );
  }

  void _requireEngine() {
    assert(!_isDisposed, 'PlayerEngine has already been disposed');
    assert(_engine != null, 'PlayerEngine has not been initialized yet');
  }
}
