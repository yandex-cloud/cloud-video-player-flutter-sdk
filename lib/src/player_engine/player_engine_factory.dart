// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:cloud_video_player/src/player_engine/player_engine.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';
import 'package:cloud_video_player/src/models/public/models.dart';

class PlayerEngineFactory {
  final _api = PlayerEngineFactoryHostApi();

  Future<PlayerEngine> create(TelemetryEnvironment environment) async {
    final telemetry = environment.telemetryEndpoint;
    final telemetryDto = telemetry == null
        ? null
        : TelemetryEndpointDTO(
            url: telemetry.uri.toString(),
            method: telemetry.method.rawValue,
            headers: telemetry.headers,
          );
    final environmentDto = EnvironmentDTO(
      from: environment.from,
      userId: environment.userId,
      telemetryEndpoint: telemetryDto,
    );
    final playerId = await _api.create(environmentDto);
    final engine = PlayerEngine(playerId: playerId);
    return engine;
  }

  Future<void> dispose(String playerId) async {
    await _api.dispose(playerId);
  }
}
