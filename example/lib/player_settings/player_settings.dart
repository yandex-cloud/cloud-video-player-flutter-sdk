// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:cloud_video_player/cloud_video_player.dart';
import 'source_provider.dart';

class PlayerSettings extends ChangeNotifier {
  PlayerSettings({required List<Source> sources}) : assert(sources.isNotEmpty), _sources = sources;

  final List<Source> _sources;
  int _selectedIndex = 0;

  bool _autoplay = false;
  bool _isMuted = false;
  Duration _startPosition = Duration.zero;
  bool _lifecycleEnabled = true;
  bool _resumeOnForeground = true;
  bool _autoPictureInPicture = false;

  List<Source> get sources => List.unmodifiable(_sources);

  int get selectedIndex => _selectedIndex;

  Source get selectedSource => _sources[_selectedIndex];

  bool get autoplay => _autoplay;

  bool get isMuted => _isMuted;

  Duration get startPosition => _startPosition;

  bool get lifecycleEnabled => _lifecycleEnabled;

  bool get resumeOnForeground => _resumeOnForeground;

  bool get autoPictureInPicture => _autoPictureInPicture;

  PlaybackConfig get playbackConfig =>
      PlaybackConfig(autoplay: _autoplay, isMuted: _isMuted, startPosition: _startPosition);

  void setSource(int index) {
    assert(index >= 0 && index < _sources.length);
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void setAutoplay(bool value) {
    if (_autoplay == value) return;
    _autoplay = value;
    notifyListeners();
  }

  void setMuted(bool value) {
    if (_isMuted == value) return;
    _isMuted = value;
    notifyListeners();
  }

  void setStartPosition(Duration value) {
    if (_startPosition == value) return;
    _startPosition = value;
    notifyListeners();
  }

  void setLifecycleEnabled(bool value) {
    if (_lifecycleEnabled == value) return;
    _lifecycleEnabled = value;
    notifyListeners();
  }

  void setResumeOnForeground(bool value) {
    if (_resumeOnForeground == value) return;
    _resumeOnForeground = value;
    notifyListeners();
  }

  void setAutoPictureInPicture(bool value) {
    if (_autoPictureInPicture == value) return;
    _autoPictureInPicture = value;
    notifyListeners();
  }
}
