import 'package:flutter/material.dart';
import '../models/game_models.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsModel settings;

  const SettingsScreen({Key? key, required this.settings}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _vibration;
  late bool _sound;

  @override
  void initState() {
    super.initState();
    _vibration = widget.settings.vibration;
    _sound = widget.settings.sound;
  }

  void _save() {
    Navigator.pop(
      context,
      widget.settings.copyWith(
        vibration: _vibration,
        sound: _sound,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _save,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text("Vibration per key press"),
            value: _vibration,
            onChanged: (v) => setState(() => _vibration = v),
          ),
          SwitchListTile(
            title: const Text("Sound per key press"),
            value: _sound,
            onChanged: (v) => setState(() => _sound = v),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _save,
            child: const Text("Save & Back to Home"),
          ),
        ],
      ),
    );
  }
}
