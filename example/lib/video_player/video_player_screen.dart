// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_video_player/cloud_video_player.dart';
import 'video_player_value_section.dart';
import '../home/video_player_type.dart';
import '../player_settings/player_settings.dart';
import '../player_settings/player_settings_sheet.dart';
import '../player_settings/source_provider.dart';
import 'video_player_controls.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.type, required this.environment, required this.sources});

  final VideoPlayerType type;
  final TelemetryEnvironment environment;
  final List<Source> sources;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerSkinScreenState();
}

class _VideoPlayerSkinScreenState extends State<VideoPlayerScreen> {
  late final PlayerSettings _settings = PlayerSettings(sources: widget.sources);

  late final VideoPlayerController _controller;

  StreamSubscription<bool>? _pipSub;

  // Реальное состояние PiP (из плагина). Пока активен PiP, авто-пауза по
  // жизненному циклу отключается, чтобы видео продолжало играть в PiP-окне.
  bool _isInPip = false;

  int? _appliedSourceIndex;
  bool? _appliedAutoplay;
  bool? _appliedMuted;
  Duration? _appliedStartPosition;
  bool? _appliedLifecycleEnabled;
  bool? _appliedResumeOnForeground;
  bool? _appliedAutoPip;

  @override
  void initState() {
    super.initState();
    _setupController();
    _setupSettings();
  }

  @override
  void dispose() {
    _pipSub?.cancel();
    _settings.removeListener(_onSettingsChanged);
    _settings.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _setupSettings() {
    _settings.addListener(_onSettingsChanged);
  }

  void _onSettingsChanged() {
    final sourceRelatedChanged =
        _appliedSourceIndex != _settings.selectedIndex ||
        _appliedAutoplay != _settings.autoplay ||
        _appliedMuted != _settings.isMuted ||
        _appliedStartPosition != _settings.startPosition;

    final lifecycleChanged =
        _appliedLifecycleEnabled != _settings.lifecycleEnabled ||
        _appliedResumeOnForeground != _settings.resumeOnForeground;

    final autoPipChanged = _appliedAutoPip != _settings.autoPictureInPicture;

    if (!sourceRelatedChanged && !lifecycleChanged && !autoPipChanged) return;

    _applySettings();

    if (sourceRelatedChanged) {
      _controller.setSource(_settings.selectedSource.url, _settings.playbackConfig);
    }

    if (autoPipChanged) {
      _controller.setAutoPictureInPicture(_settings.autoPictureInPicture);
    }
  }

  void _applySettings() {
    _appliedSourceIndex = _settings.selectedIndex;
    _appliedAutoplay = _settings.autoplay;
    _appliedMuted = _settings.isMuted;
    _appliedStartPosition = _settings.startPosition;
    _appliedLifecycleEnabled = _settings.lifecycleEnabled;
    _appliedResumeOnForeground = _settings.resumeOnForeground;
    _appliedAutoPip = _settings.autoPictureInPicture;
  }

  Future<void> _setupController() async {
    _controller = switch (widget.type) {
      .skin => VideoPlayerSkinController.environment(widget.environment),
      .surface => VideoPlayerSurfaceController.environment(widget.environment),
    };

    await _controller.initialize();
    // Виджет мог быть удалён за время инициализации: dispose() уже прошёл (с
    // _pipSub == null), поэтому подписку ниже больше некому отменить — выходим.
    if (!mounted) return;

    _applySettings();
    _controller.setAutoPictureInPicture(_settings.autoPictureInPicture);
    _pipSub = _controller.pictureInPictureChanges.listen((isInPip) {
      if (mounted) setState(() => _isInPip = isInPip);
    });
    await _controller.setSource(_settings.selectedSource.url, _settings.playbackConfig);

    final controller = _controller;
    if (controller is VideoPlayerSkinController) {
      try {
        await controller.setupLogo(AssetImage('assets/logo.png'));
      } catch (_) {}
    }

    if (mounted) setState(() {});
  }

  Widget _buildVideoPlayer() {
    final player = switch (_controller) {
      final c when c is VideoPlayerSkinController => VideoPlayerSkin(c),
      final c when c is VideoPlayerSurfaceController => VideoPlayerSurface(c),
      _ => Container(),
    };

    return ListenableBuilder(
      listenable: _settings,
      builder: (context, child) {
        return LifecycleAwareVideoPlayerController(
          controller: _controller,
          // Пока реально активен PiP — не ставим на паузу при уходе в фон, чтобы
          // видео продолжало играть в PiP-окне. Ориентируемся на фактическое состояние
          // PiP, а не на настройку: если фон не привёл к PiP, авто-пауза работает.
          enabled: _settings.lifecycleEnabled && !_isInPip,
          resumeOnForeground: _settings.resumeOnForeground,
          child: child!,
        );
      },
      child: player,
    );
  }

  void _enterPipMode() {
    // Авто-пауза отключится сама по событию PiP (см. pictureInPictureChanges / enabled).
    _controller.enterPipMode();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
        actions: [
          IconButton(icon: const Icon(Icons.picture_in_picture), onPressed: _enterPipMode),
          IconButton(icon: const Icon(Icons.settings), onPressed: () => PlayerSettingsSheet.show(context, _settings)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),
          AspectRatio(
            aspectRatio: 1920 / 1080,
            child: Stack(
              children: [
                Container(width: double.infinity, height: double.infinity, color: Colors.black),
                _buildVideoPlayer(),
                if (_controller is VideoPlayerSurfaceController)
                  Positioned.fill(child: VideoPlayerControls(controller: _controller)),
              ],
            ),
          ),
          VideoPlayerValueSection(controller: _controller),
        ],
      ),
    );
  }
}
