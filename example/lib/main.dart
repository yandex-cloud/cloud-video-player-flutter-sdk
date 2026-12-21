// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:cloud_video_player_example/home/home_screen.dart';
import 'package:cloud_video_player_example/streams/streams_controller.dart';

void main() {
  runApp(const VideoPlayerApp());
}

class VideoPlayerApp extends StatefulWidget {
  const VideoPlayerApp({super.key});

  @override
  State<VideoPlayerApp> createState() => _VideoPlayerAppState();
}

class _VideoPlayerAppState extends State<VideoPlayerApp> {
  final StreamsController _streams = StreamsController();

  @override
  void initState() {
    super.initState();
    // Один фетч на запуск процесса: контроллер живёт над HomeScreen и не
    // пересоздаётся при навигации.
    _streams.load();
  }

  @override
  void dispose() {
    _streams.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: HomeScreen(streams: _streams));
  }
}
