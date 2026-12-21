// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:convert';

import 'package:cloud_video_player_example/streams/cloud_stream.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CloudStream.tryParse', () {
    test('parses an episode item', () {
      final stream = CloudStream.tryParse({
        'ttl': '2000000000',
        'player_url': 'https://example.com/player/episode/episode-1',
        'name': 'Sample episode',
        'episode_id': 'episode-1',
      });

      expect(stream, isNotNull);
      expect(stream!.kind, StreamKind.episode);
      expect(stream.id, 'episode-1');
      expect(stream.name, 'Sample episode');
      expect(stream.playerUrl, Uri.parse('https://example.com/player/episode/episode-1'));
    });

    test('parses a video item', () {
      final stream = CloudStream.tryParse({
        'player_url': 'https://example.com/player/video/video-1',
        'name': 'Sample video',
        'video_id': 'video-1',
      });

      expect(stream?.kind, StreamKind.video);
      expect(stream?.id, 'video-1');
    });

    test('parses an episode and a video from a JSON array', () {
      const body =
          '[{"ttl":"2000000000",'
          '"player_url":"https://example.com/player/episode/episode-1",'
          '"name":"Sample episode","episode_id":"episode-1"},'
          '{"ttl":"2000000000",'
          '"player_url":"https://example.com/player/video/video-1",'
          '"name":"Sample video","video_id":"video-1"}]';

      final decoded = jsonDecode(body) as List<Object?>;
      final streams = decoded.map(CloudStream.tryParse).nonNulls.toList();

      expect(streams, hasLength(2));
      expect(streams[0].kind, StreamKind.episode);
      expect(streams[1].kind, StreamKind.video);
    });

    test('prefers episode_id when both ids are present', () {
      final stream = CloudStream.tryParse({
        'player_url': 'https://example.com/x',
        'name': 'both',
        'episode_id': 'E',
        'video_id': 'V',
      });

      expect(stream?.kind, StreamKind.episode);
      expect(stream?.id, 'E');
    });

    test('returns null when player_url is missing', () {
      expect(CloudStream.tryParse({'name': 'n', 'video_id': 'V'}), isNull);
    });

    test('returns null when both id fields are missing', () {
      expect(CloudStream.tryParse({'player_url': 'https://example.com/x', 'name': 'n'}), isNull);
    });

    test('returns null for non-map input', () {
      expect(CloudStream.tryParse('nope'), isNull);
      expect(CloudStream.tryParse(null), isNull);
      expect(CloudStream.tryParse(<Object?>[]), isNull);
      expect(CloudStream.tryParse(7), isNull);
    });

    test('returns null for empty name, url or id', () {
      expect(CloudStream.tryParse({'player_url': '', 'name': 'n', 'video_id': 'V'}), isNull);
      expect(CloudStream.tryParse({'player_url': 'https://example.com/x', 'name': '', 'video_id': 'V'}), isNull);
      expect(CloudStream.tryParse({'player_url': 'https://example.com/x', 'name': 'n', 'video_id': ''}), isNull);
    });

    test('returns null when the id is not a string', () {
      expect(CloudStream.tryParse({'player_url': 'https://example.com/x', 'name': 'n', 'video_id': 7}), isNull);
    });

    test('returns null when player_url is unparseable', () {
      // Uri.tryParse is permissive — 'invalid url' and '' both parse fine.
      // 'http://[::1' (unterminated IPv6 literal) is one of the few rejects.
      expect(CloudStream.tryParse({'player_url': 'http://[::1', 'name': 'n', 'video_id': 'V'}), isNull);
    });

    test('returns null for non-https or schemeless player_url', () {
      // Относительная ссылка без схемы — Uri.tryParse её принимает.
      expect(CloudStream.tryParse({'player_url': 'example.com/player/video/x', 'name': 'n', 'video_id': 'V'}), isNull);
      // cleartext http — упал бы в нативе с usesCleartextTraffic=false.
      expect(CloudStream.tryParse({'player_url': 'http://example.com/x', 'name': 'n', 'video_id': 'V'}), isNull);
      expect(CloudStream.tryParse({'player_url': 'file:///etc/passwd', 'name': 'n', 'video_id': 'V'}), isNull);
      expect(CloudStream.tryParse({'player_url': 'https:///no-host', 'name': 'n', 'video_id': 'V'}), isNull);
    });

    test('kind labels render for the settings sheet', () {
      expect(StreamKind.episode.label, 'Episode');
      expect(StreamKind.video.label, 'Video');
    });
  });
}
