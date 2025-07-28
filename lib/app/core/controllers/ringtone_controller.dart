import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

class RingtoneController {
  static FlutterRingtonePlayer player = FlutterRingtonePlayer();
  static bool _isPlaying = false;
  // Start playing ringtone
  static Future<void> startRinging() async {
    _isPlaying = true;

    player.play(
      android: AndroidSounds.ringtone,
      ios: IosSounds.electronic,
      looping: true, // Play in loop
      volume: 1.0,
      asAlarm: false, // Play as alarm to bypass silent mode
    );
    await Future.delayed(const Duration(seconds: 30));
    if (_isPlaying) {
      await stopRinging();
    }
  }

  // Stop playing ringtone
  static Future<void> stopRinging() async {
    _isPlaying = false;
    await player.stop();
  }
}
