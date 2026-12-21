// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'environment_settings.dart';

class EnvironmentSettingsSheet extends StatefulWidget {
  const EnvironmentSettingsSheet({super.key, required this.settings});

  final EnvironmentSettings settings;

  static Future<void> show(BuildContext context, EnvironmentSettings settings) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => EnvironmentSettingsSheet(settings: settings),
    );
  }

  @override
  State<EnvironmentSettingsSheet> createState() => _EnvironmentSettingsSheetState();
}

class _EnvironmentSettingsSheetState extends State<EnvironmentSettingsSheet> {
  late int _pendingIndex;

  @override
  void initState() {
    super.initState();
    _pendingIndex = widget.settings.selectedIndex;
  }

  bool get _hasChanges => _pendingIndex != widget.settings.selectedIndex;

  void _apply() {
    widget.settings.selectEnvironment(_pendingIndex);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ListView(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 32, 16, 8),
                    child: Text(
                      'Environment',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                    ),
                  ),
                  ...widget.settings.environments.indexed.map((entry) {
                    final (index, item) = entry;
                    final isSelected = _pendingIndex == index;
                    return ListTile(
                      title: Text(item.title),
                      subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
                      trailing: isSelected ? const Icon(Icons.check) : null,
                      onTap: () => setState(() => _pendingIndex = index),
                    );
                  }),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _hasChanges ? Colors.black : Colors.grey,
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                  onPressed: _hasChanges ? _apply : null,
                  child: const Text('Apply'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
