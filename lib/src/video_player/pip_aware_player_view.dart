// Copyright 2026 Yandex LLC. All rights reserved.

import 'dart:async';
import 'package:flutter/material.dart';

/// Оборачивает нативную поверхность плеера и переносит её в полноэкранный оверлей
/// на время Picture-in-Picture.
///
/// На Android в PiP попадает всё окно Activity (весь Flutter-UI), а не отдельная
/// view. Чтобы в PiP-окне было только видео, при входе в PiP единственный
/// экземпляр platform view переносится в [OverlayEntry] поверх всего приложения
/// (скрывая AppBar, контролы и прочий UI), а на месте остаётся плейсхолдер.
/// При выходе из PiP видео возвращается на место.
///
/// Так как обёртка находится на уровне самой platform view, она корректно
/// сочетается с полноэкранным оверлеем скина: native view пересоздаётся на новой
/// позиции в дереве, настройки переприменяются через `setupViewApi`.
///
/// Состояние PiP приходит через [pictureInPictureChanges] (поток контроллера) —
/// общий для всех подписчиков, так что одновременная подписка из приложения и
/// отсюда не создаёт конфликтующих нативных подписок.
///
/// Используется в `VideoPlayerSurface` и `VideoPlayerSkin` на Android
class PipAwarePlayerView extends StatefulWidget {
  const PipAwarePlayerView({super.key, required this.pictureInPictureChanges, required this.videoPlayerViewBuilder});

  final Stream<bool> pictureInPictureChanges;

  /// Строит нативную поверхность плеера. Вызывается ровно в одном месте за раз —
  /// либо на месте в дереве, либо в PiP-оверлее.
  final WidgetBuilder videoPlayerViewBuilder;

  @override
  State<PipAwarePlayerView> createState() => _PipAwarePlayerViewState();
}

class _PipAwarePlayerViewState extends State<PipAwarePlayerView> {
  StreamSubscription<bool>? _pipSub;
  OverlayEntry? _overlayEntry;
  bool _isInPip = false;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(PipAwarePlayerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pictureInPictureChanges != widget.pictureInPictureChanges) {
      _pipSub?.cancel();
      _pipSub = null;
      _subscribe();
    }
  }

  @override
  void dispose() {
    _pipSub?.cancel();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    final entry = _overlayEntry;
    _overlayEntry = null;
    entry?.remove();
    entry?.dispose();
  }

  void _subscribe() {
    _pipSub = widget.pictureInPictureChanges.listen((isInPip) {
      // Событие из EventChannel может прийти уже после dispose (отмена подписки
      // асинхронна на стороне платформы). Не трогаем Overlay/setState, если вью
      // больше не в дереве. _enterPip/_exitPip вызываются только отсюда, поэтому
      // одной проверки достаточно — между ней и setState нет async-gap.
      if (!mounted) return;
      if (_isInPip == isInPip) return;
      if (isInPip) {
        _enterPip();
      } else {
        _exitPip();
      }
    });
  }

  void _enterPip() {
    final entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: Colors.black)),
          Positioned.fill(child: widget.videoPlayerViewBuilder(context)),
        ],
      ),
    );
    _overlayEntry = entry;
    Overlay.of(context).insert(entry);
    setState(() => _isInPip = true);
  }

  void _exitPip() {
    _removeOverlay();
    setState(() => _isInPip = false);
  }

  @override
  Widget build(BuildContext context) {
    // В PiP видео живёт в оверлее, на месте остаётся плейсхолдер того же размера.
    if (_isInPip) return const SizedBox.expand();
    return widget.videoPlayerViewBuilder(context);
  }
}
