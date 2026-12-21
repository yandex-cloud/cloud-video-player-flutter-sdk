# SDK видеоплеера Yandex Cloud Video для Flutter

С помощью плагина `cloud_video_player` вы можете встроить [видеоплеер Yandex Cloud Video](https://yandex.cloud/ru/docs/video/concepts/player)
в приложение на Flutter для Android и iOS.

## Требования

Для работы с SDK установите [Flutter](https://docs.flutter.dev/install) версии 3.41.0 или выше.
Плагину требуется Dart версии 3.11.0 или выше.

### Android

Убедитесь, что в приложении задан `minSdk` не ниже 23 и в настройках Gradle подключён репозиторий Maven Central.
В стандартном проекте Flutter он уже указан в файле `android/build.gradle.kts`.

```kotlin
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
```

### iOS

В Xcode установите для приложения **iOS Deployment Target** 15.0 или выше.
Плагин поддерживает только [Swift Package Manager](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

Начиная с Flutter 3.44, Swift Package Manager включён по умолчанию.
Если вы используете более раннюю версию Flutter или отключали Swift Package Manager, включите его до установки плагина.

```bash
flutter config --enable-swift-package-manager
```

## Подключение SDK видеоплеера

Подключите плагин из [репозитория на GitHub](https://github.com/yandex-cloud/cloud-video-player-flutter-sdk).
Скоро плагин можно будет установить и через [pub.dev](https://pub.dev/).

Выберите один из способов подключения — [Flutter CLI](#flutter-cli) или [pubspec.yaml](#pubspecyaml).

### Flutter CLI

Добавьте плагин из корневого каталога проекта.

```bash
flutter pub add "cloud_video_player:{git: {url: https://github.com/yandex-cloud/cloud-video-player-flutter-sdk.git, ref: 0.1.0}}"
```

### pubspec.yaml

1. В файле `pubspec.yaml` добавьте `cloud_video_player` в раздел `dependencies`.

   ```yaml
   dependencies:
     cloud_video_player:
       git:
         url: https://github.com/yandex-cloud/cloud-video-player-flutter-sdk.git
         ref: 0.1.0
   ```

2. Сохраните файл и выполните `flutter pub get` в корневом каталоге проекта.

## Импорт библиотеки

Импортируйте библиотеку в файле Dart, в котором будете использовать видеоплеер.

```dart
import 'package:cloud_video_player/cloud_video_player.dart';
```

Посмотрите [пример подключения плеера](example/lib/video_player/video_player_screen.dart)
и [инструкцию по запуску приложения](example/README.md).

Инструкции по работе с SDK для Flutter и примеры кода см. в [документации Yandex Cloud Video](https://yandex.cloud/ru/docs/video/sdk/flutter-sdk).

## Поддержка

По вопросам работы SDK пишите в техническую поддержку Yandex Cloud на [support@yandex.cloud](mailto:support@yandex.cloud).
