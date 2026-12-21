// Copyright 2026 Yandex LLC. All rights reserved.

/// Тип контента, выводится из того, какое id-поле пришло в payload.
enum StreamKind {
  episode,
  video;

  String get label => switch (this) {
    StreamKind.episode => 'Episode',
    StreamKind.video => 'Video',
  };
}

/// Запись из списка видео в примере приложения
class CloudStream {
  const CloudStream({required this.playerUrl, required this.name, required this.id, required this.kind});

  final Uri playerUrl;
  final String name;
  final String id;
  final StreamKind kind;

  /// Разбирает один элемент удалённого JSON-массива.
  ///
  /// Возвращает null для всего непригодного, чтобы одна битая запись не ломала
  /// весь список. Неизвестные поля (включая `ttl`) игнорируются. Если пришли
  /// оба id — выигрывает `episode_id`.
  static CloudStream? tryParse(Object? json) {
    if (json is! Map<String, Object?>) return null;

    final rawUrl = json['player_url'];
    final name = json['name'];
    if (rawUrl is! String) return null;
    if (name is! String || name.isEmpty) return null;

    // Список приходит из сети, поэтому принимаем только HTTPS-ссылки с именем хоста
    final url = Uri.tryParse(rawUrl);
    if (url == null || !url.isScheme('https') || url.host.isEmpty) return null;

    return switch (json) {
      {'episode_id': final String id} when id.isNotEmpty => CloudStream(
        playerUrl: url,
        name: name,
        id: id,
        kind: StreamKind.episode,
      ),
      {'video_id': final String id} when id.isNotEmpty => CloudStream(
        playerUrl: url,
        name: name,
        id: id,
        kind: StreamKind.video,
      ),
      _ => null,
    };
  }
}
