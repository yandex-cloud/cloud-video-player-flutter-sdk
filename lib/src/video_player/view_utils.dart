// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Строит нативную поверхность плеера для текущей платформы.
///
/// На Android используется Hybrid Composition (`initSurfaceAndroidView`).
/// В этом режиме `SurfaceView` встраивается в иерархию окна приложения.
///
/// Обёрнуто в [DeferredUntilTransition], потому что Hybrid Composition
/// композитит на raster-потоке и лагает анимацию перехода, если view монтируется
/// во время анимации входа на экран. Откладываем до завершения перехода.
///
/// На iOS используется `UiKitView`. На остальных платформах — пустой [Container].
Widget buildNativePlayerView({
  required String viewType,
  required String playerId,
  required PlatformViewCreatedCallback onPlatformViewCreated,
}) {
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => Builder(
      builder: (context) => DeferredUntilTransition(
        child: PlatformViewLink(
          viewType: viewType,
          surfaceFactory: (context, controller) => AndroidViewSurface(
            controller: controller as AndroidViewController,
            gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
            hitTestBehavior: PlatformViewHitTestBehavior.opaque,
          ),
          onCreatePlatformView: (params) {
            return PlatformViewsService.initSurfaceAndroidView(
                id: params.id,
                viewType: viewType,
                layoutDirection: Directionality.of(context),
                creationParams: playerId,
                creationParamsCodec: const StandardMessageCodec(),
                onFocus: () => params.onFocusChanged(true),
              )
              ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
              ..addOnPlatformViewCreatedListener(onPlatformViewCreated)
              ..create();
          },
        ),
      ),
    ),
    TargetPlatform.iOS => UiKitView(
      viewType: viewType,
      creationParams: playerId,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: onPlatformViewCreated,
    ),
    _ => Container(),
  };
}

/// Откладывает построение [child] до завершения анимации перехода маршрута.
///
/// Hybrid Composition (Android) встраивает нативный `SurfaceView` в дерево
/// view. Если такой view монтируется во время анимации перехода между экранами,
/// переход начинает лагать. Этот виджет показывает [placeholder] пока идет анимация
/// перехода между экранами, и вставляет [child] только после того,
/// как переход полностью завершён.
///
/// Если анимации нет, то монтируемся сразу.
class DeferredUntilTransition extends StatefulWidget {
  const DeferredUntilTransition({super.key, required this.child, this.placeholder = const SizedBox.expand()});

  final Widget child;
  final Widget placeholder;

  @override
  State<DeferredUntilTransition> createState() => _DeferredUntilTransitionState();
}

class _DeferredUntilTransitionState extends State<DeferredUntilTransition> {
  Animation<double>? _animation;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final animation = ModalRoute.of(context)?.animation;

    if (animation != _animation) {
      _animation?.removeStatusListener(_onStatusChanged);
      _animation = animation;
      _animation?.addStatusListener(_onStatusChanged);
    }

    // Нет маршрута или переход уже завершён — монтируем сразу.
    if (animation == null || animation.isCompleted || animation.isDismissed) {
      _ready = true;
    }
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_ready && mounted) {
      setState(() => _ready = true);
    }
  }

  @override
  void dispose() {
    _animation?.removeStatusListener(_onStatusChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ready ? widget.child : widget.placeholder;
  }
}
