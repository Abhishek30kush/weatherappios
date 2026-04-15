import 'package:vibration/vibration.dart';

class VibrationService {
  // Vibrates in a strong SOS or Alarm pattern
  static Future<void> vibrateDangerPattern() async {
    if (await Vibration.hasVibrator() ?? false) {
      if (await Vibration.hasCustomVibrationsSupport() ?? false) {
        // Vibrate pattern: wait, vibrate, wait, vibrate...
        // e.g. Wait 0, Vibrate 1000, Wait 500, Vibrate 1000, Wait 500, Vibrate 2000
        Vibration.vibrate(
          pattern: [0, 1000, 500, 1000, 500, 2000, 500, 1000, 500, 1000],
          intensities: [0, 255, 0, 255, 0, 255, 0, 255, 0, 255],
        );
      } else {
        // Fallback for simple vibration
        Vibration.vibrate(duration: 3000); // Vibrate for 3 seconds
      }
    }
  }

  static Future<void> stopVibration() async {
    Vibration.cancel();
  }
}
