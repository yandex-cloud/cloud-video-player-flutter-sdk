// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_video_player_example/streams/cloud_stream.dart';
import 'package:cloud_video_player_example/streams/streams_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('StreamsRepository.fetch', () {
    test('returns StreamsOk with parsed streams on 200', () async {
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode([
            {
              'ttl': '2000000000',
              'player_url': 'https://example.com/player/episode/episode-1',
              'name': 'Sample episode',
              'episode_id': 'episode-1',
            },
            {'player_url': 'https://example.com/player/video/video-1', 'name': 'Sample video', 'video_id': 'video-1'},
          ]),
          200,
        ),
      );
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      final streams = (result as StreamsOk).streams;
      expect(streams, hasLength(2));
      expect(streams[0].kind, StreamKind.episode);
      expect(streams[1].kind, StreamKind.video);
    });

    test('returns StreamsError with the status code on a 404', () async {
      final client = MockClient((request) async => http.Response('Not Found', 404));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      final error = result as StreamsError;
      expect(error.message, contains('404'));
    });

    test('returns StreamsError with the status code on a 500', () async {
      final client = MockClient((request) async => http.Response('Internal Server Error', 500));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      final error = result as StreamsError;
      expect(error.message, contains('500'));
    });

    test('returns StreamsError when the body is not valid JSON', () async {
      // Реалистичный случай: публичный Wi-Fi отдаёт HTML-страницу авторизации
      // вместо JSON, но с кодом 200.
      final client = MockClient(
        (request) async => http.Response('<!DOCTYPE html><html><body>Sign in to Wi-Fi</body></html>', 200),
      );
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      expect(result, isA<StreamsError>());
    });

    test('returns StreamsError when the JSON is not an array', () async {
      final client = MockClient((request) async => http.Response(jsonEncode({'a': 1}), 200));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      final error = result as StreamsError;
      expect(error.message, 'Expected a JSON array');
    });

    test('returns StreamsError when the array is empty', () async {
      final client = MockClient((request) async => http.Response(jsonEncode(<Object?>[]), 200));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      final error = result as StreamsError;
      expect(error.message, 'No playable streams');
    });

    test('returns StreamsError when every item is malformed', () async {
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode([
            {'name': 'missing player_url and ids'},
            {'player_url': 'not-a-url', 'name': 'missing ids'},
          ]),
          200,
        ),
      );
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      final error = result as StreamsError;
      expect(error.message, 'No playable streams');
    });

    test('drops malformed items but keeps the valid ones', () async {
      // Одна битая запись не должна ломать весь список.
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode([
            {'player_url': 'https://example.com/player/video/video-1', 'name': 'valid_video', 'video_id': 'video-1'},
            {'name': 'missing player_url and ids'},
            {
              'player_url': 'https://example.com/player/episode/episode-1',
              'name': 'valid_episode',
              'episode_id': 'episode-1',
            },
          ]),
          200,
        ),
      );
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      final streams = (result as StreamsOk).streams;
      expect(streams, hasLength(2));
      expect(streams.map((stream) => stream.name), ['valid_video', 'valid_episode']);
    });

    test('returns StreamsError when the client throws a SocketException', () async {
      final client = MockClient((request) async => throw const SocketException('Failed host lookup'));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      expect(result, isA<StreamsError>());
    });

    test('returns StreamsError when the client throws a ClientException', () async {
      final client = MockClient((request) async => throw http.ClientException('Connection closed'));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      expect(result, isA<StreamsError>());
    });

    test('returns StreamsError when the request times out', () async {
      // .timeout() тут ни при чём — обработчик сам бросает TimeoutException,
      // это дешевле, чем реально ждать 15 секунд таймаута.
      final client = MockClient((request) async => throw TimeoutException('Request timed out'));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      expect(result, isA<StreamsError>());
    });

    test('returns StreamsError when the client throws an Error, not an Exception', () async {
      // Регрессионный тест: fetch() обязан ловить и Error, не только
      // Exception. У load() в StreamsController нет try/catch вокруг await —
      // если Error вылетит наружу, UI застрянет на спиннере вместо экрана
      // ошибки.
      final client = MockClient((request) async => throw StateError('unexpected state'));
      final repository = StreamsRepository(client: client);

      final result = await repository.fetch();

      expect(result, isA<StreamsError>());
    });

    test('requests the expected URL with a no-cache header', () async {
      late final http.Request capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(jsonEncode(<Object?>[]), 200);
      });
      final repository = StreamsRepository(client: client);

      await repository.fetch();

      expect(capturedRequest.url, Uri.parse('https://playerweb-assessors.s3.yandex.net/cloud_streams_non_drm'));
      expect(capturedRequest.headers['Cache-Control'], 'no-cache');
    });
  });

  group('StreamsRepository.dispose', () {
    test('does not close an injected client', () {
      // Закрывает тот, кто создал: клиент передан снаружи — закрывать его не
      // наша забота.
      final client = _RecordingClient();
      final repository = StreamsRepository(client: client);

      repository.dispose();

      expect(client.closed, isFalse);
    });
  });
}

class _RecordingClient extends http.BaseClient {
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      http.StreamedResponse(const Stream<List<int>>.empty(), 200);

  @override
  void close() => closed = true;
}
