// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_video_player/cloud_video_player.dart';

class VideoPlayerValueSection extends StatelessWidget {
  const VideoPlayerValueSection({super.key, required this.controller});

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StatusRow(value: value),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              FutureBuilder<String?>(
                future: controller.getVideoSessionID(),
                builder: (context, snapshot) {
                  final vsid = snapshot.data;
                  return GestureDetector(
                    onTap: vsid == null
                        ? null
                        : () {
                            Clipboard.setData(ClipboardData(text: vsid));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('VSID copied'), duration: Duration(seconds: 1)),
                            );
                          },
                    child: _InfoRow(label: 'VSID', value: vsid ?? 'null'),
                  );
                },
              ),
              _InfoRow(label: 'Position', value: _formatDuration(value.position)),
              _InfoRow(label: 'Duration', value: _formatDuration(value.duration)),
              _InfoRow(
                label: 'Buffered',
                value: value.buffered.isEmpty
                    ? '-'
                    : value.buffered.map((r) => '${_formatDuration(r.from)}-${_formatDuration(r.to)}').join(', '),
              ),
              _InfoRow(label: 'Speed', value: '${value.playbackSpeed}x'),
              _InfoRow(label: 'Volume', value: value.volume.toStringAsFixed(2)),
              _InfoRow(label: 'Error', value: value.errorDescription ?? '-'),
            ],
          ),
        );
      },
    );
  }

  static String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final ms = (d.inMilliseconds.remainder(1000) ~/ 10).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s.$ms' : '$m:$s.$ms';
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.value});

  final VideoPlayerValue value;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _Chip(label: 'initialized', active: value.isInitialized),
        _Chip(label: 'playing', active: value.isPlaying),
        _Chip(label: 'buffering', active: value.isBuffering),
        _Chip(label: 'completed', active: value.isCompleted),
        _Chip(label: 'looping', active: value.isLooping),
        _Chip(label: 'muted', active: value.isMuted),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? Colors.black : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: active ? Colors.white : Colors.grey),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
