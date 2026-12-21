// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';
import 'package:cloud_video_player/src/video_player/video_player_controller.dart';

/// Контроллер плеера без встроенных элементов управления.
///
/// Используйте с виджетом `VideoPlayerSurface`, чтобы управлять воспроизведением из своего интерфейса.
/// Для работы с режимом «Картинка в картинке» используйте методы базового класса `VideoPlayerController`.
///
/// ```dart
/// final controller = VideoPlayerSurfaceController.environment(
///   TelemetryEnvironment(from: '<идентификатор_приложения>'),
/// );
///
/// await controller.initialize();
/// await controller.setSource(
///   Uri.parse('<ссылка_на_видео>'),
///   PlaybackConfig(autoplay: true),
/// );
///
/// // В дереве виджетов
/// VideoPlayerSurface(controller);
/// ```
class VideoPlayerSurfaceController extends VideoPlayerController {
  /// Создает контроллер с указанными настройками телеметрии.
  ///
  /// - environment: Настройки телеметрии для этого плеера.
  VideoPlayerSurfaceController.environment(super.environment) : super.environment();

  VideoPlayerSurfaceHostApi? _surfaceApi;

  // plugin_docs: skip
  /// Привязывает нативный view к контроллеру. Вызывается автоматически виджетом `VideoPlayerSurface`.
  ///
  /// - viewId: Идентификатор нативного view, предоставляемый платформой
  void setupViewApi(int viewId) {
    final api = VideoPlayerSurfaceHostApi(messageChannelSuffix: viewId.toString());
    _surfaceApi = api;
    bindPictureInPicture(setAutoPictureInPicture: api.setAutoPictureInPicture, enterPipMode: api.enterPipMode);
  }

  /// Освобождает ресурсы плеера и поверхности для вывода видео.
  ///
  /// После вызова `dispose()` использовать контроллер повторно нельзя.
  @override
  Future<void> dispose() async {
    await _surfaceApi?.dispose();
    await super.dispose();
  }
}
