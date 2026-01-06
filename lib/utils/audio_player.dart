import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';

class AudioPlayerUtil {
  static final AudioPlayer _player = AudioPlayer();

  static Future<void> init() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
  }

  static Future<void> playAudio(String filePath) async {
    try {
      await _player.setFilePath(filePath);
      await _player.play();
    } catch (e) {
      throw Exception('Failed to play audio: $e');
    }
  }

  static Future<void> stopAudio() async {
    await _player.stop();
  }

  static Future<void> pauseAudio() async {
    await _player.pause();
  }

  static Stream<PlayerState> getPlayerState() {
    return _player.playerStateStream;
  }

  static Stream<Duration?> getDuration() {
    return _player.durationStream;
  }

  static Stream<Duration> getPosition() {
    return _player.positionStream;
  }

  static Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  static Future<void> dispose() async {
    await _player.dispose();
  }
}