// Copyright 2026 Yandex LLC. All rights reserved.

import '../streams/cloud_stream.dart';

class Source {
  const Source({required this.url, required this.title, this.subtitle});

  final Uri url;
  final String title;
  final String? subtitle;
}

class SourceProvider {
  /// [includeBrokenSamples] добавляет в конец два заведомо нерабочих источника
  /// для проверки обработки ошибок плеера.
  List<Source> buildSources(List<CloudStream> streams, {bool includeBrokenSamples = false}) => [
    ...streams.map(_toSource),
    if (includeBrokenSamples) ..._brokenSamples,
  ];

  static final List<Source> _brokenSamples = [
    Source(url: Uri.parse('invalid url'), title: 'Invalid URL', subtitle: 'Malformed URL'),
    Source(url: Uri.parse(''), title: 'Empty URL', subtitle: 'Empty string'),
  ];

  Source _toSource(CloudStream stream) =>
      Source(url: stream.playerUrl, title: stream.name, subtitle: '${stream.kind.label} · ${stream.id}');
}
