// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';

import 'package:cloud_video_player/cloud_video_player.dart';
import 'package:cloud_video_player/src/player_engine/pigeon/messages.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

var _nextPlayerId = 0;

/// Фейковая нативная сторона плеера.
///
/// У каждого экземпляра свой идентификатор плеера, поэтому обработчики каналов
/// одного теста не доходят до другого.
class _FakePlatform {
  _FakePlatform() : _playerId = 'player${_nextPlayerId++}' {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.allMessagesHandler = _handle;
    addTearDown(() => messenger.allMessagesHandler = null);
  }

  final String _playerId;

  /// Методы `PlayerEngineHostApi`, на которые нативная сторона отвечает ошибкой.
  final failingHostCalls = <String>{};

  /// Ответы на вызовы `PlayerEngineHostApi` приходят только после завершения этого future.
  Future<void> hostRepliesReleased = Future.value();

  Future<ByteData?> _handle(String channel, MessageHandler? handler, ByteData? message) async {
    if (channel.contains('PlayerEngineEventsApi.')) {
      return pigeonMethodCodec.encodeSuccessEnvelope(null);
    }
    if (!channel.startsWith('dev.flutter.pigeon.cloud_video_player.')) {
      return handler?.call(message);
    }
    const codec = PlayerEngineFactoryHostApi.pigeonChannelCodec;
    if (channel.endsWith('PlayerEngineFactoryHostApi.create')) {
      return codec.encodeMessage(<Object?>[_playerId]);
    }
    final method = RegExp(r'HostApi\.(\w+)').firstMatch(channel)!.group(1)!;
    if (channel.contains('.PlayerEngineHostApi.')) await hostRepliesReleased;
    if (failingHostCalls.contains(method)) {
      // Так нативный pigeon сообщает об ошибке: [code, message, details].
      return codec.encodeMessage(<Object?>['$method-failed', 'native $method failed', null]);
    }
    return codec.encodeMessage(<Object?>[]);
  }
}

Future<VideoPlayerController> _initializedController() async {
  final controller = VideoPlayerController.environment(const TelemetryEnvironment(from: 'test'));
  addTearDown(controller.dispose);
  await controller.initialize();
  return controller;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final source = Uri.parse('https://example.com/video.m3u8');

  test('a setSource error from native is reported in value.errorDescription', () async {
    _FakePlatform().failingHostCalls.add('setSource');
    final controller = await _initializedController();

    await controller.setSource(source, const PlaybackConfig());
    await Future<void>.delayed(Duration.zero);

    expect(controller.value.errorDescription, 'native setSource failed');
  });

  group('native error for a call made before dispose', () {
    test('setSource completes normally', () async {
      final platform = _FakePlatform()..failingHostCalls.add('setSource');
      final controller = await _initializedController();
      final nativeReply = Completer<void>();
      platform.hostRepliesReleased = nativeReply.future;

      final setSource = controller.setSource(source, const PlaybackConfig());
      await controller.dispose();
      nativeReply.complete();

      await expectLater(setSource, completes);
    });

    test('setPlaybackSpeed completes normally', () async {
      final platform = _FakePlatform()..failingHostCalls.add('setPlaybackSpeed');
      final controller = await _initializedController();
      final nativeReply = Completer<void>();
      platform.hostRepliesReleased = nativeReply.future;

      final setPlaybackSpeed = controller.setPlaybackSpeed(const PlaybackSpeed(rate: 2));
      await controller.dispose();
      nativeReply.complete();

      await expectLater(setPlaybackSpeed, completes);
    });
  });
}
