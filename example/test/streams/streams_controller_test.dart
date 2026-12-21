// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';

import 'package:cloud_video_player_example/streams/cloud_stream.dart';
import 'package:cloud_video_player_example/streams/streams_controller.dart';
import 'package:cloud_video_player_example/streams/streams_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final episode = CloudStream(
    playerUrl: Uri.parse('https://example.com/player/episode/episode-1'),
    name: 'Sample episode',
    id: 'episode-1',
    kind: StreamKind.episode,
  );
  final video = CloudStream(
    playerUrl: Uri.parse('https://example.com/player/video/video-1'),
    name: 'Sample video',
    id: 'video-1',
    kind: StreamKind.video,
  );

  group('StreamsController', () {
    test('initial state is StreamsIdle', () {
      // Раньше это состояние рендерилось как «Unknown error» — стартовое
      // состояние должно быть явно отличимо от ошибки.
      final controller = StreamsController(repository: _FakeStreamsRepository());

      expect(controller.state, isA<StreamsIdle>());
    });

    group('load()', () {
      test('transitions to StreamsLoading synchronously and notifies', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);
        var notified = false;
        controller.addListener(() => notified = true);

        final loadFuture = controller.load();

        // Состояние проверяем до того, как future резолвится: переход
        // должен случиться синхронно, а не после await.
        expect(controller.state, isA<StreamsLoading>());
        expect(notified, isTrue);

        fake.lastCompleter.complete(const StreamsOk(<CloudStream>[]));
        await loadFuture;
      });

      test('success maps to StreamsReady with broken samples appended', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);
        final streams = [episode, video];

        final loadFuture = controller.load();
        fake.lastCompleter.complete(StreamsOk(streams));
        await loadFuture;

        final state = controller.state as StreamsReady;
        expect(state.sources, hasLength(streams.length + 2));
        // Последние два элемента — фикстуры includeBrokenSamples: true, это
        // подтверждает, что контроллер передаёт этот флаг в SourceProvider.
        expect(state.sources[state.sources.length - 2].title, 'Invalid URL');
        expect(state.sources.last.title, 'Empty URL');
      });

      test('StreamsReady.sources is unmodifiable', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);

        final loadFuture = controller.load();
        fake.lastCompleter.complete(const StreamsOk(<CloudStream>[]));
        await loadFuture;

        final state = controller.state as StreamsReady;
        expect(() => state.sources.clear(), throwsUnsupportedError);
      });

      test('failure maps to StreamsFailed with the repository message', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);

        final loadFuture = controller.load();
        fake.lastCompleter.complete(const StreamsError('HTTP 500'));
        await loadFuture;

        final state = controller.state as StreamsFailed;
        expect(state.message, 'HTTP 500');
      });

      test('ignores a concurrent call while a request is in flight', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);

        final firstLoad = controller.load();
        final secondLoad = controller.load();
        // completeAllPending, а не lastCompleter: если guard сломан и
        // появился лишний fetch(), его completer тоже должен завершиться,
        // иначе await ниже повиснет до таймаута вместо быстрого падения.
        fake.completeAllPending(const StreamsOk(<CloudStream>[]));
        await firstLoad;
        await secondLoad;

        expect(fake.fetchCalls, 1);
      });

      test('after completion starts a new fetch', () async {
        // Guard блокирует только параллельные вызовы, а не защёлкивается
        // навсегда — иначе кнопка Retry перестала бы работать.
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);

        final firstLoad = controller.load();
        fake.lastCompleter.complete(const StreamsOk(<CloudStream>[]));
        await firstLoad;

        final secondLoad = controller.load();
        fake.lastCompleter.complete(const StreamsOk(<CloudStream>[]));
        await secondLoad;

        expect(fake.fetchCalls, 2);
      });

      test('a failed reload replaces a previous successful state', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);

        final firstLoad = controller.load();
        fake.lastCompleter.complete(StreamsOk([episode]));
        await firstLoad;
        expect(controller.state, isA<StreamsReady>());

        final secondLoad = controller.load();
        fake.lastCompleter.complete(const StreamsError('HTTP 500'));
        await secondLoad;

        expect(controller.state, isA<StreamsFailed>());
      });

      test('on a disposed controller is a no-op', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);
        controller.dispose();

        // Мёртвый контроллер не трогаем: load() должен тихо выйти до
        // fetch() и до notifyListeners(), который бы бросил FlutterError
        // после dispose().
        await controller.load();

        expect(fake.fetchCalls, 0);
      });
    });

    group('dispose()', () {
      test('while a request is in flight does not notify or throw', () async {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);
        final loadFuture = controller.load();

        var notifiedAfterDispose = false;
        controller.addListener(() => notifiedAfterDispose = true);
        controller.dispose();
        fake.lastCompleter.complete(const StreamsOk(<CloudStream>[]));

        // load() продолжает выполняться после dispose(): guard на _disposed
        // должен помешать notifyListeners() и не дать бросить FlutterError.
        await loadFuture;

        expect(notifiedAfterDispose, isFalse);
      });

      test('disposes the repository', () {
        final fake = _FakeStreamsRepository();
        final controller = StreamsController(repository: fake);

        controller.dispose();

        expect(fake.disposed, isTrue);
      });
    });
  });
}

class _FakeStreamsRepository implements StreamsRepository {
  final List<Completer<StreamsResult>> _completers = [];
  bool disposed = false;

  int get fetchCalls => _completers.length;

  Completer<StreamsResult> get lastCompleter => _completers.last;

  @override
  Future<StreamsResult> fetch() {
    final completer = Completer<StreamsResult>();
    _completers.add(completer);
    return completer.future;
  }

  /// Резолвит вообще все незавершённые fetch()-вызовы, а не только
  /// последний: если guard снят и появляется лишний параллельный fetch(),
  /// его completer иначе никто не завершит и await на нём повиснет до
  /// таймаута теста вместо быстрого и понятного падения ассерта.
  void completeAllPending(StreamsResult result) {
    for (final completer in _completers) {
      if (!completer.isCompleted) completer.complete(result);
    }
  }

  @override
  void dispose() {
    disposed = true;
  }
}
