// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../view_utils.dart';
import '../pip_aware_player_view.dart';
import 'video_player_surface_controller.dart';

// plugin_docs: top-level-only

/// Виджет видеоплеера без встроенных элементов управления.
///
/// Чтобы разместить свои элементы управления поверх видео, добавьте виджет в `Stack`.
/// Для управления воспроизведением используйте `VideoPlayerSurfaceController`.
///
/// ```dart
/// class PlayerScreen extends StatefulWidget {
///   const PlayerScreen({super.key});
///
///   @override
///   State<PlayerScreen> createState() => _PlayerScreenState();
/// }
///
/// class _PlayerScreenState extends State<PlayerScreen> {
///   late final VideoPlayerSurfaceController _controller;
///
///   @override
///   void initState() {
///     super.initState();
///     _controller = VideoPlayerSurfaceController.environment(
///       TelemetryEnvironment(from: '<идентификатор_приложения>'),
///     );
///     _initPlayer();
///   }
///
///   Future<void> _initPlayer() async {
///     await _controller.initialize();
///     if (!mounted) return;
///     await _controller.setSource(
///       Uri.parse('<ссылка_на_видео>'),
///       PlaybackConfig(autoplay: true),
///     );
///   }
///
///   @override
///   void dispose() {
///     _controller.dispose();
///     super.dispose();
///   }
///
///   @override
///   Widget build(BuildContext context) {
///     return AspectRatio(
///       aspectRatio: 16 / 9,
///       child: Stack(
///         children: [
///           VideoPlayerSurface(_controller),
///           // Добавьте свои элементы управления поверх видео.
///         ],
///       ),
///     );
///   }
/// }
/// ```
class VideoPlayerSurface extends StatelessWidget {
  const VideoPlayerSurface(this._controller, {super.key});

  static const _viewType = 'ru.yandex.cloud_video_player.player_surface_view';
  final VideoPlayerSurfaceController _controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, value, _) {
        final playerId = _controller.playerId;
        if (playerId == null) return Container();

        final videoPlayerView = buildNativePlayerView(
          viewType: _viewType,
          playerId: playerId,
          onPlatformViewCreated: _controller.setupViewApi,
        );

        // PiP-обёртка нужна только на Android
        if (defaultTargetPlatform != TargetPlatform.android) return videoPlayerView;

        return PipAwarePlayerView(
          pictureInPictureChanges: _controller.pictureInPictureChanges,
          videoPlayerViewBuilder: (_) => videoPlayerView,
        );
      },
    );
  }
}
