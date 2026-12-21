// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:cloud_video_player/cloud_video_player.dart';

class VideoPlayerControls extends StatefulWidget {
  const VideoPlayerControls({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  State<VideoPlayerControls> createState() => _VideoPlayerControlsState();
}

class _VideoPlayerControlsState extends State<VideoPlayerControls> {
  bool _dragging = false;
  double _dragValue = 0;
  int _seekTargetMs = 0;

  VideoPlayerValue get _value => widget.controller.value;

  double get _progress {
    final duration = _value.duration.inMilliseconds;
    if (duration == 0) return 0;
    return (_value.position.inMilliseconds / duration).clamp(0.0, 1.0);
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerUpdate);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    super.dispose();
  }

  void _onControllerUpdate() {
    if (!_dragging) return;
    final posMs = widget.controller.value.position.inMilliseconds;
    if ((posMs - _seekTargetMs).abs() < 500) {
      setState(() => _dragging = false);
    }
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _onSliderChanged(double v) {
    setState(() {
      _dragging = true;
      _dragValue = v;
    });
  }

  void _onSliderChangeEnd(double v) {
    _seekTargetMs = (v * _value.duration.inMilliseconds).round();
    widget.controller.seekTo(Duration(milliseconds: _seekTargetMs));
    _dragValue = v;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        final sliderValue = _dragging ? _dragValue : _progress;
        final position = _dragging
            ? Duration(milliseconds: (_dragValue * value.duration.inMilliseconds).round())
            : value.position;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  _MuteButton(isMuted: value.isMuted, onTap: () => widget.controller.setMute(!value.isMuted)),
                  _VolumeSlider(volume: value.volume, onChanged: (v) => widget.controller.setVolume(v)),
                  const Spacer(),
                  _SettingsButton(current: value.playbackSpeed, onSelect: widget.controller.setPlaybackSpeed),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: _PlayPauseButton(
                  isPlaying: value.isPlaying,
                  isBuffering: value.isBuffering,
                  onTap: () => value.isPlaying ? widget.controller.pause() : widget.controller.play(),
                ),
              ),
            ),
            _PositionSlider(
              sliderValue: sliderValue,
              position: position,
              duration: value.duration,
              onChanged: _onSliderChanged,
              onChangeEnd: _onSliderChangeEnd,
              format: _format,
            ),
          ],
        );
      },
    );
  }
}

class _PositionSlider extends StatelessWidget {
  const _PositionSlider({
    required this.sliderValue,
    required this.position,
    required this.duration,
    required this.onChanged,
    required this.onChangeEnd,
    required this.format,
  });

  final double sliderValue;
  final Duration position;
  final Duration duration;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;
  final String Function(Duration) format;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white24,
              thumbColor: Colors.white,
            ),
            child: Slider(value: sliderValue, onChanged: onChanged, onChangeEnd: onChangeEnd),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Row(
              children: [
                Text(format(position), style: const TextStyle(color: Colors.white, fontSize: 12)),
                const Spacer(),
                Text(format(duration), style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton({required this.isPlaying, required this.isBuffering, required this.onTap});

  final bool isPlaying;
  final bool isBuffering;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 56,
        height: 56,
        child: isBuffering
            ? const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Icon(isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 32),
      ),
    );
  }
}

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({required this.volume, required this.onChanged});

  final double volume;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 3,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          activeTrackColor: Colors.white,
          inactiveTrackColor: Colors.white24,
          thumbColor: Colors.white,
        ),
        child: Slider(value: volume, onChanged: onChanged),
      ),
    );
  }
}

class _MuteButton extends StatelessWidget {
  const _MuteButton({required this.isMuted, required this.onTap});

  final bool isMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(isMuted ? Icons.volume_off : Icons.volume_up, color: Colors.white, size: 22),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.current, required this.onSelect});

  final PlaybackSpeed current;
  final void Function(PlaybackSpeed) onSelect;

  static String _label(PlaybackSpeed speed) {
    final r = speed.rate;
    if (r == r.truncateToDouble()) return '${r.toInt()}x';
    return '${r}x';
  }

  void _showSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Playback Speed',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ),
            ...PlaybackSpeed.allCases.map((speed) {
              final selected = speed == current;
              return ListTile(
                title: Text(_label(speed)),
                trailing: selected ? const Icon(Icons.check) : null,
                onTap: () {
                  onSelect(speed);
                  Navigator.of(context).pop();
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showSheet(context),
      child: const Icon(Icons.settings, color: Colors.white, size: 22),
    );
  }
}
