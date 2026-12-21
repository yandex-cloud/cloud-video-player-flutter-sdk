// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    copyrightHeader: 'pigeons/copyright_header.txt',
    dartPackageName: 'cloud_video_player',
    dartOut: 'lib/src/player_engine/pigeon/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/ru/yandex/video/cloud_video_player/pigeon/messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'ru.yandex.video.cloud_video_player.pigeon'),
    swiftOut: "ios/cloud_video_player/Sources/cloud_video_player/Pigeon/messages.g.swift",
    swiftOptions: SwiftOptions(),
  ),
)
class EnvironmentDTO {
  EnvironmentDTO({required this.from, this.userId, this.telemetryEndpoint});

  final String from;
  final String? userId;
  final TelemetryEndpointDTO? telemetryEndpoint;
}

class TelemetryEndpointDTO {
  TelemetryEndpointDTO({required this.url, required this.method, required this.headers});

  final String url;
  final String method;
  final Map<String, String> headers;
}

class PlayerErrorDTO {
  PlayerErrorDTO({required this.description});

  final String description;
}

class PlaybackConfigDTO {
  PlaybackConfigDTO({this.autoplay = false, this.isMuted = false, this.startPosition = 0});

  final bool autoplay;
  final bool isMuted;
  final int startPosition;
}

class DurationRangeDTO {
  DurationRangeDTO({required this.from, required this.to});

  final int from;
  final int to;
}

enum VideoTypeDTO { vod, live, event, unknown }

enum PlayerStateDTO { idle, fatal, buffering, play, pause, ended, preparing, cancelled, finished }

@HostApi()
abstract class PlayerEngineFactoryHostApi {
  String create(EnvironmentDTO environment);
  void dispose(String playerId);
}

@HostApi()
abstract class PlayerEngineHostApi {
  void setSource(String url, PlaybackConfigDTO config);
  void play();
  void pause();
  void seekTo(int ms);
  void setMute(bool isMuted);
  void setVolume(double volume);
  bool canSetPlaybackSpeed(double rate);
  void setPlaybackSpeed(double rate);
  int getDuration();
  int getCurrentTime();
  VideoTypeDTO getVideoType();
  String getVideoSessionID();
  double getVolume();
  double getPlaybackSpeed();
  List<DurationRangeDTO> getBufferedTimeRange();
  List<DurationRangeDTO> getSeekableTimeRange();
}

@HostApi()
abstract class VideoPlayerSurfaceHostApi {
  void dispose();
  void setAutoPictureInPicture(bool isEnabled);
  void enterPipMode();
}

@HostApi()
abstract class VideoPlayerSkinHostApi {
  void dispose();
  // Синхронизирует состояние кнопки полноэкранного режима на Android.
  // Полноэкранный режим переключает VideoPlayerSkin по событию isFullScreen
  void setFullScreen(bool isFullScreen);
  void setAutoPictureInPicture(bool isEnabled);
  void enterPipMode();
  void setupLogo(Uint8List imageData);
}

@EventChannelApi()
abstract class PlayerEngineEventsApi {
  PlayerStateDTO playerState();
  bool mute();
  double volume();
  PlayerErrorDTO playerError();
  List<DurationRangeDTO> seekableTime();
  List<DurationRangeDTO> bufferedTime();
  int currentTime();

  // Скин на Android сообщает о переключении полноэкранного режима кнопкой плеера
  bool isFullScreen();
  double playbackSpeed();

  // На Android и iOS значение true означает, что режим Picture-in-Picture активен
  bool isInPip();
}
