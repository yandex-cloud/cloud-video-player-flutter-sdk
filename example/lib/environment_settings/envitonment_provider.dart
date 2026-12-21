// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:cloud_video_player/cloud_video_player.dart';

class EnvironmentItem {
  const EnvironmentItem({required this.title, required this.subtitle, required this.environment});

  final String title;
  final String? subtitle;
  final TelemetryEnvironment environment;
}

class EnvironmentProvider {
  final _from = 'cloud_video_player';
  List<EnvironmentItem> fetchEnvironments() {
    return [
      EnvironmentItem(
        title: 'Default',
        subtitle: 'SDK default endpoint',
        environment: TelemetryEnvironment(from: _from, telemetryEndpoint: null),
      ),
      EnvironmentItem(
        title: 'Production Log',
        subtitle: 'https://log.video.cloud.yandex.net/log',
        environment: TelemetryEnvironment(
          from: _from,
          telemetryEndpoint: TelemetryEndpoint(
            uri: Uri.parse('https://log.video.cloud.yandex.net/log'),
            method: .post,
            headers: {'Content-Type': 'application/json'},
          ),
        ),
      ),
    ];
  }
}
