// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';

import '../player_settings/source_provider.dart';
import 'streams_repository.dart';

/// Состояние загрузки списка стримов. Sealed, чтобы UI разбирал его
/// исчерпывающим switch и стартовое состояние нельзя было спутать с ошибкой.
sealed class StreamsState {
  const StreamsState();
}

/// Загрузка ещё не начиналась.
final class StreamsIdle extends StreamsState {
  const StreamsIdle();
}

/// Запрос в полёте.
final class StreamsLoading extends StreamsState {
  const StreamsLoading();
}

/// Список получен и готов к показу.
final class StreamsReady extends StreamsState {
  const StreamsReady(this.sources);

  final List<Source> sources;
}

/// Загрузка не удалась, `message` показывается пользователю.
final class StreamsFailed extends StreamsState {
  const StreamsFailed(this.message);

  final String message;
}

/// Держит единственную загрузку списка стримов на запуск процесса.
class StreamsController extends ChangeNotifier {
  StreamsController({StreamsRepository? repository, SourceProvider? sourceProvider})
    : _repository = repository ?? StreamsRepository(),
      _sourceProvider = sourceProvider ?? SourceProvider();

  final StreamsRepository _repository;
  final SourceProvider _sourceProvider;

  StreamsState _state = const StreamsIdle();
  bool _disposed = false;

  StreamsState get state => _state;

  Future<void> load() async {
    // Повторные вызовы во время запроса игнорируем: кнопка Retry не должна
    // плодить параллельные загрузки. Мёртвый контроллер не трогаем вовсе.
    if (_disposed || _state is StreamsLoading) return;

    _state = const StreamsLoading();
    notifyListeners();

    final result = await _repository.fetch();

    // Контроллер мог быть уничтожен, пока шёл запрос: notifyListeners() после
    // dispose() бросает FlutterError.
    if (_disposed) return;

    _state = switch (result) {
      StreamsOk(:final streams) => StreamsReady(
        List.unmodifiable(_sourceProvider.buildSources(streams, includeBrokenSamples: true)),
      ),
      StreamsError(:final message) => StreamsFailed(message),
    };
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _repository.dispose();
    super.dispose();
  }
}
