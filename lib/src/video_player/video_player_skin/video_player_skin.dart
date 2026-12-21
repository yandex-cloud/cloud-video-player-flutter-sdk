// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../view_utils.dart';
import '../pip_aware_player_view.dart';
import 'video_player_skin_controller.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';

// plugin_docs: top-level-only

/// Виджет видеоплеера со встроенными элементами управления.
///
/// Чтобы добавить логотип, используйте `VideoPlayerSkinController`.
/// На Android метод `VideoPlayerSkinController.setFullScreen` переключает полноэкранный режим.
/// На iOS вызов метода не меняет режим.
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
///   late final VideoPlayerSkinController _controller;
///
///   @override
///   void initState() {
///     super.initState();
///     _controller = VideoPlayerSkinController.environment(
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
///       child: VideoPlayerSkin(_controller),
///     );
///   }
/// }
/// ```
class VideoPlayerSkin extends StatefulWidget {
  const VideoPlayerSkin(this.controller, {super.key});

  final VideoPlayerSkinController controller;

  @override
  State<VideoPlayerSkin> createState() => _VideoPlayerSkinState();
}

class _VideoPlayerSkinState extends State<VideoPlayerSkin> {
  static const _viewType = 'ru.yandex.cloud_video_player.player_skin_view';

  OverlayEntry? _overlayEntry;
  StreamSubscription<bool>? _fullscreenSub;
  bool _isFullscreen = false;

  VideoPlayerSkinController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    if (_controller.value.isInitialized) {
      _subscribeToFullscreen();
    } else {
      _controller.addListener(_subscribeToFullscreen);
    }
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    _fullscreenSub?.cancel();
    _controller.removeListener(_subscribeToFullscreen);
    super.dispose();
  }

  void _subscribeToFullscreen() {
    if (defaultTargetPlatform != TargetPlatform.android || _fullscreenSub != null) {
      return;
    }

    final playerId = _controller.playerId;
    if (playerId == null) return;

    _fullscreenSub = isFullScreen(instanceName: playerId).listen((isFullscreen) {
      if (_isFullscreen == isFullscreen) return;
      if (isFullscreen) {
        _enterFullscreen();
      } else {
        _exitFullscreen();
      }
    });
  }

  void _enterFullscreen() {
    final entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: Colors.black)),
          Positioned.fill(child: SafeArea(child: _buildPlatformVideoPlayer())),
        ],
      ),
    );
    _overlayEntry = entry;
    Overlay.of(context).insert(entry);
    setState(() => _isFullscreen = true);
  }

  void _exitFullscreen() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isFullscreen = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_isFullscreen && _overlayEntry != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          _controller.setFullScreen(false);
          _exitFullscreen();
        },
        child: Container(),
      );
    }

    return _buildPlatformVideoPlayerWithPip();
  }

  Widget _buildPlatformVideoPlayer() {
    final playerId = _controller.playerId;
    if (playerId == null) return Container();

    return buildNativePlayerView(
      viewType: _viewType,
      playerId: playerId,
      onPlatformViewCreated: _controller.setupViewApi,
    );
  }

  // На Android при входе в PiP обёртка переносит видео поверх интерфейса приложения.
  // В полноэкранном режиме видео уже занимает весь оверлей
  Widget _buildPlatformVideoPlayerWithPip() {
    if (_controller.playerId == null) return Container();

    final videoPlayerView = _buildPlatformVideoPlayer();
    if (defaultTargetPlatform != TargetPlatform.android) return videoPlayerView;

    return PipAwarePlayerView(
      pictureInPictureChanges: _controller.pictureInPictureChanges,
      videoPlayerViewBuilder: (_) => videoPlayerView,
    );
  }
}
