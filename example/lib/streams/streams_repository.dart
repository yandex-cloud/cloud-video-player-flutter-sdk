// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'cloud_stream.dart';

sealed class StreamsResult {
  const StreamsResult();
}

/// Стримы успешно получены.
final class StreamsOk extends StreamsResult {
  const StreamsOk(this.streams);

  final List<CloudStream> streams;
}

/// Загрузка не удалась, `message` — причина ошибки.
final class StreamsError extends StreamsResult {
  const StreamsError(this.message);

  final String message;
}

/// Загружает список стримов. Без кеша: репозиторий создаётся заново на каждый
/// запуск процесса, `ttl` из payload не используется.
class StreamsRepository {
  StreamsRepository({http.Client? client}) : _client = client ?? http.Client(), _ownsClient = client == null;

  static final Uri _endpoint = Uri.parse('https://playerweb-assessors.s3.yandex.net/cloud_streams_non_drm');
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;
  final bool _ownsClient;

  /// Загружает список стримов. Никогда не бросает исключение — любая ошибка
  /// заворачивается в StreamsError.
  Future<StreamsResult> fetch() async {
    try {
      // .timeout() ограничивает только время ожидания, а не сам запрос: у
      // http.Client нет отмены на уровне запроса, и сокет живёт до client.close().
      // Ок для одного запроса при старте, но при ретраях нужна настоящая отмена.
      final response = await _client.get(_endpoint, headers: const {'Cache-Control': 'no-cache'}).timeout(_timeout);

      if (response.statusCode != 200) {
        return StreamsError('HTTP ${response.statusCode}');
      }

      // Эндпоинт отдаёт application/octet-stream, поэтому декодируем байты
      // явно, а не полагаемся на определение кодировки в response.body.
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) {
        return const StreamsError('Expected a JSON array');
      }

      final parsed = decoded.map(CloudStream.tryParse).toList();
      final streams = parsed.nonNulls.toList();
      final dropped = parsed.length - streams.length;
      if (dropped > 0) {
        // Иначе непонятно, почему в облаке N записей, а в списке меньше.
        debugPrint('StreamsRepository: отброшено $dropped из ${parsed.length} записей');
      }
      if (streams.isEmpty) {
        // Нечего играть — это отказ, а не пустой успех.
        return const StreamsError('No playable streams');
      }

      return StreamsOk(streams);
    } catch (error) {
      // Граница, которая по контракту всегда возвращает StreamsResult: ловим и
      // Error тоже, иначе load() повиснет с вечным спиннером вместо экрана
      // ошибки.
      return StreamsError('$error');
    }
  }

  /// Закрывает HTTP-клиент, только если создали его сами: переданный снаружи
  /// клиент может переиспользоваться и закрывать его не наше дело.
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
