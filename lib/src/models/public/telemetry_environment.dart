// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';

/// Настройки отправки телеметрии плеера.
///
/// Укажите идентификатор приложения в параметре `from`. При необходимости передайте
/// идентификатор пользователя и настройки эндпоинта.
@immutable
class TelemetryEnvironment {
  /// Задает настройки отправки телеметрии.
  const TelemetryEnvironment({required this.from, this.userId, this.telemetryEndpoint});

  /// Идентификатор приложения, которое отправляет телеметрию.
  final String from;

  /// Идентификатор пользователя.
  final String? userId;

  /// Настройки эндпоинта. Если параметр не задан, плеер использует эндпоинт по умолчанию.
  final TelemetryEndpoint? telemetryEndpoint;
}

/// Конфигурация HTTP-эндпоинта для отправки телеметрии.
///
/// Определяет URL, HTTP-метод и заголовки запроса.
@immutable
class TelemetryEndpoint {
  /// Задает параметры запроса для отправки телеметрии.
  const TelemetryEndpoint({
    required this.uri,
    this.method = HTTPMethod.post,
    this.headers = const {"Content-Type": "application/json"},
  });

  /// URL эндпоинта для отправки телеметрии.
  final Uri uri;

  /// HTTP-метод запроса.
  final HTTPMethod method;

  /// Заголовки HTTP-запроса.
  final Map<String, String> headers;
}

/// HTTP-методы для выполнения запросов.
enum HTTPMethod {
  /// Метод GET для получения данных.
  get('GET'),

  /// Метод POST для отправки данных.
  post('POST'),

  /// Метод PUT для полного обновления ресурса.
  put('PUT'),

  /// Метод PATCH для частичного обновления ресурса.
  patch('PATCH'),

  /// Метод DELETE для удаления ресурса.
  delete('DELETE'),

  /// Метод HEAD для получения заголовков без тела ответа.
  head('HEAD'),

  /// Метод OPTIONS для получения поддерживаемых методов.
  options('OPTIONS');

  const HTTPMethod(this.rawValue);

  /// Строковое представление HTTP-метода.
  final String rawValue;
}
