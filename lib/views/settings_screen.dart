import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/game_models.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsModel settings;

  const SettingsScreen({super.key, required this.settings});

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
      widget.settings.copyWith(vibration: _vibration, sound: _sound),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.grey.shade100,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Color(0xFF2C3E50)),
          onPressed: _save,
        ),
        title: Text(
          "Settings",
          style: GoogleFonts.paytoneOne(
            fontSize: 24,
            color: const Color(0xFF2C3E50),
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Vibration Setting
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              title: Text(
                "Vibration",
                style: GoogleFonts.paytoneOne(
                  color: const Color(0xFF2C3E50),
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                "Haptic feedback on key press",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              value: _vibration,
              onChanged: (v) => setState(() => _vibration = v),
              activeColor: const Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 16),

          // Sound Setting
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              title: Text(
                "Sound",
                style: GoogleFonts.paytoneOne(
                  color: const Color(0xFF2C3E50),
                  fontSize: 16,
                ),
              ),
              subtitle: Text(
                "Audio feedback on key press",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              value: _sound,
              onChanged: (v) => setState(() => _sound = v),
              activeColor: const Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(height: 32),

          // Save Button
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                elevation: 8,
                shadowColor: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                "SAVE & RETURN",
                style: GoogleFonts.paytoneOne(
                  fontSize: 16,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}