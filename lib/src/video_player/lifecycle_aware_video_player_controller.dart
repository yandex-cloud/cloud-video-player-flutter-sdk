// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/widgets.dart';
import 'package:cloud_video_player/src/video_player/video_player_controller.dart';

// plugin_docs: top-level-only

/// Виджет, который приостанавливает воспроизведение, когда приложение переходит в фоновый режим.
///
/// Оберните `VideoPlayerSurface` или `VideoPlayerSkin` в этот виджет и передайте ему тот же
/// `VideoPlayerController`, что и плееру. Виджет реагирует на события `onHide` и `onShow`
/// с помощью `AppLifecycleListener`. Переход в состояние `inactive` сам по себе не прерывает воспроизведение.
///
/// При возврате в приложение плеер возобновляет воспроизведение, только если видео воспроизводилось
/// до сворачивания. Чтобы оставить видео на паузе, передайте `resumeOnForeground: false`.
///
/// ```dart
/// LifecycleAwareVideoPlayerController(
///   controller: _controller,
///   child: VideoPlayerSurface(_controller),
/// );
/// ```
///
/// Чтобы видео продолжало воспроизводиться в режиме «Картинка в картинке» (Picture-in-Picture),
/// передайте `enabled: false` на время работы в этом режиме. Так вы отключите автоматическую паузу
/// и возобновление воспроизведения.
class LifecycleAwareVideoPlayerController extends StatefulWidget {
  /// Создаёт наблюдатель жизненного цикла для [controller].
  const LifecycleAwareVideoPlayerController({
    super.key,
    required this.controller,
    required this.child,
    this.resumeOnForeground = true,
    this.enabled = true,
  });

  /// Контроллер плеера, воспроизведением которого нужно управлять.
  final VideoPlayerController controller;

  /// Дочерний виджет (как правило, сам плеер).
  final Widget child;

  /// Возобновлять ли воспроизведение при возврате приложения на передний план.
  ///
  /// Если `true` (по умолчанию), плеер возобновляется только тогда, когда он
  /// играл в момент ухода в фон. Если `false`, после сворачивания плеер
  /// остаётся на паузе до явного вызова `play()`.
  final bool resumeOnForeground;

  /// Включена ли автоматическая обработка жизненного цикла.
  ///
  /// Установите `false`, чтобы временно отключить авто-паузу — например,
  /// на время активного режима Picture-in-Picture, когда воспроизведение
  /// должно продолжаться в фоне.
  final bool enabled;

  @override
  State<LifecycleAwareVideoPlayerController> createState() => _LifecycleAwareVideoPlayerControllerState();
}

class _LifecycleAwareVideoPlayerControllerState extends State<LifecycleAwareVideoPlayerController> {
  late final AppLifecycleListener _listener;

  bool _wasPlaying = false;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onHide: _handleHide, onShow: _handleShow);
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  void _handleHide() {
    if (!widget.enabled) return;
    _wasPlaying = widget.controller.value.isPlaying;
    if (_wasPlaying) {
      widget.controller.pause();
    }
  }

  void _handleShow() {
    if (widget.enabled && widget.resumeOnForeground && _wasPlaying) {
      widget.controller.play();
    }
    _wasPlaying = false; // сброс всегда, чтобы не зависеть от enabled на момент show
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
