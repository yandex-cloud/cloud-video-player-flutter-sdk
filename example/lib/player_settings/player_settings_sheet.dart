// Copyright 2026 Yandex LLC. All rights reserved.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'player_settings.dart';

class PlayerSettingsSheet extends StatefulWidget {
  const PlayerSettingsSheet({super.key, required this.settings});

  final PlayerSettings settings;

  static Future<void> show(BuildContext context, PlayerSettings settings) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => PlayerSettingsSheet(settings: settings),
    );
  }

  @override
  State<PlayerSettingsSheet> createState() => _PlayerSettingsSheetState();
}

class _PlayerSettingsSheetState extends State<PlayerSettingsSheet> {
  late int _pendingSourceIndex;
  late bool _pendingAutoplay;
  late bool _pendingIsMuted;
  late Duration _pendingStartPosition;
  late bool _pendingLifecycleEnabled;
  late bool _pendingResumeOnForeground;
  late bool _pendingAutoPictureInPicture;

  late final TextEditingController _startPositionController;

  @override
  void initState() {
    super.initState();
    _pendingSourceIndex = widget.settings.selectedIndex;
    _pendingAutoplay = widget.settings.autoplay;
    _pendingIsMuted = widget.settings.isMuted;
    _pendingStartPosition = widget.settings.startPosition;
    _pendingLifecycleEnabled = widget.settings.lifecycleEnabled;
    _pendingResumeOnForeground = widget.settings.resumeOnForeground;
    _pendingAutoPictureInPicture = widget.settings.autoPictureInPicture;
    _startPositionController = TextEditingController(text: _pendingStartPosition.inSeconds.toString());
  }

  @override
  void dispose() {
    _startPositionController.dispose();
    super.dispose();
  }

  bool get _hasChanges =>
      _pendingSourceIndex != widget.settings.selectedIndex ||
      _pendingAutoplay != widget.settings.autoplay ||
      _pendingIsMuted != widget.settings.isMuted ||
      _pendingStartPosition != widget.settings.startPosition ||
      _pendingLifecycleEnabled != widget.settings.lifecycleEnabled ||
      _pendingResumeOnForeground != widget.settings.resumeOnForeground ||
      _pendingAutoPictureInPicture != widget.settings.autoPictureInPicture;

  void _apply() {
    widget.settings.setSource(_pendingSourceIndex);
    widget.settings.setAutoplay(_pendingAutoplay);
    widget.settings.setMuted(_pendingIsMuted);
    widget.settings.setStartPosition(_pendingStartPosition);
    widget.settings.setLifecycleEnabled(_pendingLifecycleEnabled);
    widget.settings.setResumeOnForeground(_pendingResumeOnForeground);
    widget.settings.setAutoPictureInPicture(_pendingAutoPictureInPicture);
    Navigator.of(context).pop();
  }

  void _onStartPositionChanged(String value) {
    final seconds = int.tryParse(value) ?? 0;
    setState(() => _pendingStartPosition = Duration(seconds: seconds));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: ListView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 32, 16, 8),
                        child: Text(
                          'Source',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                        ),
                      ),
                      ...widget.settings.sources.indexed.map((entry) {
                        final (index, source) = entry;
                        final isSelected = _pendingSourceIndex == index;
                        return ListTile(
                          title: Text(source.title),
                          subtitle: source.subtitle != null ? Text(source.subtitle!) : null,
                          trailing: isSelected ? const Icon(Icons.check) : null,
                          onTap: () => setState(() => _pendingSourceIndex = index),
                        );
                      }),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: Text(
                          'Playback Config',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Autoplay'),
                        value: _pendingAutoplay,
                        activeTrackColor: Colors.black,
                        onChanged: (v) => setState(() => _pendingAutoplay = v),
                      ),
                      SwitchListTile(
                        title: const Text('Muted'),
                        value: _pendingIsMuted,
                        activeTrackColor: Colors.black,
                        onChanged: (v) => setState(() => _pendingIsMuted = v),
                      ),
                      ListTile(
                        title: const Text('Start position'),
                        trailing: SizedBox(
                          width: 80,
                          child: TextField(
                            controller: _startPositionController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            textAlign: TextAlign.center,
                            cursorColor: Colors.black,
                            decoration: const InputDecoration(
                              suffixText: 's',
                              isDense: true,
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.black)),
                            ),
                            onChanged: _onStartPositionChanged,
                            onSubmitted: (_) => FocusScope.of(context).unfocus(),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: Text(
                          'Lifecycle',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Auto pause / resume'),
                        subtitle: const Text('Pause when the app goes to background'),
                        value: _pendingLifecycleEnabled,
                        activeTrackColor: Colors.black,
                        onChanged: (v) => setState(() => _pendingLifecycleEnabled = v),
                      ),
                      SwitchListTile(
                        title: const Text('Resume on foreground'),
                        subtitle: const Text('Resume playback when returning to the app'),
                        value: _pendingResumeOnForeground,
                        activeTrackColor: Colors.black,
                        onChanged: _pendingLifecycleEnabled
                            ? (v) => setState(() => _pendingResumeOnForeground = v)
                            : null,
                      ),
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: Text(
                          'Picture-in-Picture',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey),
                        ),
                      ),
                      SwitchListTile(
                        title: const Text('Auto picture-in-picture'),
                        subtitle: const Text('Enter PiP automatically when the app goes to background'),
                        value: _pendingAutoPictureInPicture,
                        activeTrackColor: Colors.black,
                        onChanged: (v) => setState(() => _pendingAutoPictureInPicture = v),
                      ),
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
        ),
      ),
    );
  }
}
