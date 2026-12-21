// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';
import 'package:cloud_video_player/src/video_player/video_player_controller.dart';

/// Контроллер плеера со встроенными элементами управления.
///
/// Используйте контроллер с виджетом `VideoPlayerSkin`, чтобы добавить логотип.
/// На Android метод [setFullScreen] переключает полноэкранный режим. На iOS вызов метода не меняет режим.
/// Для работы с режимом «Картинка в картинке» используйте методы базового класса `VideoPlayerController`.
///
/// ```dart
/// final controller = VideoPlayerSkinController.environment(
///   TelemetryEnvironment(from: '<идентификатор_приложения>'),
/// );
///
/// await controller.initialize();
/// await controller.setupLogo(AssetImage('assets/logo.png'));
/// await controller.setSource(
///   Uri.parse('<ссылка_на_видео>'),
///   PlaybackConfig(autoplay: true),
/// );
///
/// // В дереве виджетов
/// VideoPlayerSkin(controller);
/// ```
class VideoPlayerSkinController extends VideoPlayerController {
  /// Создает контроллер с указанными настройками телеметрии.
  ///
  /// - environment: Настройки телеметрии для этого плеера.
  VideoPlayerSkinController.environment(super.environment) : super.environment();

  VideoPlayerSkinHostApi? _skinApi;
  Uint8List? _pendingLogo;

  // plugin_docs: skip
  /// Привязывает нативный view к контроллеру. Вызывается автоматически виджетом `VideoPlayerSkin`.
  ///
  /// - viewId: Идентификатор нативного view, предоставляемый платформой
  void setupViewApi(int viewId) {
    final api = VideoPlayerSkinHostApi(messageChannelSuffix: viewId.toString());
    _skinApi = api;
    unawaited(_applyPendingLogo());
    bindPictureInPicture(setAutoPictureInPicture: api.setAutoPictureInPicture, enterPipMode: api.enterPipMode);
  }

  /// Устанавливает логотип поверх плеера.
  ///
  /// Если виджет еще не появился на экране, плеер покажет логотип вместе с виджетом.
  ///
  /// - provider: Источник изображения логотипа.
  Future<void> setupLogo(ImageProvider provider) async {
    final data = await provider.encode();
    _pendingLogo = data;
    await _skinApi?.setupLogo(data);
  }

  /// Освобождает ресурсы плеера и встроенных элементов управления.
  ///
  /// После вызова `dispose()` использовать контроллер повторно нельзя.
  @override
  Future<void> dispose() async {
    await _skinApi?.dispose();
    await super.dispose();
  }

  /// Переключает полноэкранный режим плеера на Android.
  ///
  /// Вызывайте метод после того, как виджет `VideoPlayerSkin` создаст нативное представление плеера.
  /// На iOS вызов метода не меняет режим.
  ///
  /// - isFullScreen: `true` для перехода в полноэкранный режим, `false` для выхода из него.
  Future<void> setFullScreen(bool isFullScreen) async {
    await _skinApi?.setFullScreen(isFullScreen);
  }

  Future<void> _applyPendingLogo() async {
    final pendingLogo = _pendingLogo;
    if (pendingLogo == null) return;
    await _skinApi?.setupLogo(pendingLogo);
  }
}

extension _ImageProviderEncoder on ImageProvider {
  Future<Uint8List> encode() async {
    final completer = Completer<ui.Image>();
    final stream = resolve(ImageConfiguration.empty);

    final listener = ImageStreamListener(
      (info, _) => completer.complete(info.image),
      onError: (exception, stackTrace) => completer.completeError(Exception("Failed to convert image")),
    );

    stream.addListener(listener);
    final image = await completer.future;
    stream.removeListener(listener);

    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('Failed to convert image');
      return byteData.buffer.asUint8List();
    } catch (e) {
      throw Exception('Image encoding failed: $e');
    } finally {
      image.dispose();
    }
  }
}
