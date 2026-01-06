import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

class AudioRecorderUtil {
  static final Record _recorder = Record();
  static Timer? _timer;
  static int _recordDuration = 0;
  static String? _currentPath;

  static Future<bool> checkPermissions() async {
    if (Platform.isWindows) {
      // record handles permissions internally on Windows
      return true;
    } else {
      var status = await Permission.microphone.status;
      if (!status.isGranted) {
        status = await Permission.microphone.request();
      }
      return status.isGranted;
    }
  }

  static Future<String> startRecording() async {
    if (!await checkPermissions()) {
      throw Exception('Microphone permission not granted');
    }

    try {
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String filePath =
          '${appDocDir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(path: filePath);

      _currentPath = filePath;
      _recordDuration = 0;

      _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
        _recordDuration++;
      });

      return filePath;
    } catch (e) {
      throw Exception('Failed to start recording: $e');
    }
  }

  static Future<Map<String, dynamic>> stopRecording() async {
    try {
      _timer?.cancel();
      _timer = null;

      String? path = await _recorder.stop();

      if (path == null) {
        throw Exception('Recording path is null');
      }

      return {
        'path': path,
        'duration': _recordDuration,
        'audioFormat': 'm4a',
      };
    } catch (e) {
      throw Exception('Failed to stop recording: $e');
    }
  }

  static Future<void> cancelRecording() async {
    _timer?.cancel();
    _timer = null;
    await _recorder.stop();
  }

  static String formatDuration(int seconds) {
    int minutes = (seconds / 60).floor();
    int remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  static bool isRecording() {
    return _timer != null;
  }

  static int getCurrentDuration() {
    return _recordDuration;
  }
}
