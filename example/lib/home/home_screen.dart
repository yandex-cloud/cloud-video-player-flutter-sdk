// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_video_player_example/environment_settings/environment_settings.dart';
import 'package:cloud_video_player_example/environment_settings/environment_settings_sheet.dart';
import 'package:cloud_video_player_example/player_settings/source_provider.dart';
import 'package:cloud_video_player_example/streams/streams_controller.dart';
import 'package:cloud_video_player_example/video_player/video_player_screen.dart';
import 'video_player_type.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.streams});

  final StreamsController streams;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _settings = EnvironmentSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  Widget _buildBody(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return switch (widget.streams.state) {
      StreamsIdle() || StreamsLoading() => Center(child: CircularProgressIndicator(color: onSurface)),
      StreamsFailed(:final message) => _ErrorState(message: message, onRetry: () => unawaited(widget.streams.load())),
      StreamsReady(:final sources) => ListView(
        children: [
          _PlayerTypeItem(type: VideoPlayerType.skin, title: 'Skin', settings: _settings, sources: sources),
          _PlayerTypeItem(type: VideoPlayerType.surface, title: 'Surface', settings: _settings, sources: sources),
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloud Video Player', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => EnvironmentSettingsSheet.show(context, _settings),
          ),
        ],
      ),
      body: ListenableBuilder(listenable: widget.streams, builder: (context, _) => _buildBody(context)),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 48, color: colorScheme.onSurfaceVariant),
              const SizedBox(height: 16),
              const Text("Couldn't load streams", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.onSurface,
                  foregroundColor: colorScheme.surface,
                ),
                onPressed: onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerTypeItem extends StatelessWidget {
  const _PlayerTypeItem({required this.type, required this.title, required this.settings, required this.sources});

  final VideoPlayerType type;
  final String title;
  final EnvironmentSettings settings;
  final List<Source> sources;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VideoPlayerScreen(type: type, environment: settings.activeEnvironment, sources: sources),
        ),
      ),
    );
  }
}
