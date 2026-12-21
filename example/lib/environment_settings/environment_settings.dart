// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/foundation.dart';
import 'package:cloud_video_player/cloud_video_player.dart';
import 'envitonment_provider.dart';

class EnvironmentSettings extends ChangeNotifier {
  EnvironmentSettings() : _environments = EnvironmentProvider().fetchEnvironments();

  final List<EnvironmentItem> _environments;
  int _selectedIndex = 0;

  List<EnvironmentItem> get environments => List.unmodifiable(_environments);

  int get selectedIndex => _selectedIndex;

  TelemetryEnvironment get activeEnvironment => _environments[_selectedIndex].environment;

  void selectEnvironment(int index) {
    assert(index >= 0 && index < _environments.length);
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }
}
