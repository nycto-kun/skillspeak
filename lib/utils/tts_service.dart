import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class TtsService {
  static const String baseUrl = 'https://skillspeak-api.onrender.com';
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _isPlaying = false;

  static Future<bool> speakText(String text, String language) async {
    try {
      if (_isPlaying) {
        await stopSpeech();
      }

      print('🔊 TTS: Generating speech for "${text.substring(0, min(50, text.length))}..." in $language');
      
      // Use the base64 endpoint
      final response = await http.get(
        Uri.parse('$baseUrl/text-to-speech?text=${Uri.encodeComponent(text)}&language=${Uri.encodeComponent(language)}'),
      );

      print('📡 TTS Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📡 TTS Response data: ${data.containsKey('success')}');
        
        if (data['success'] == true && data['audio_base64'] != null && data['audio_base64'].isNotEmpty) {
          print('✅ TTS: Audio data received, length: ${data['audio_base64'].length}');
          
          // Decode base64 audio
          final audioBytes = base64.decode(data['audio_base64']);
          print('✅ TTS: Audio decoded, bytes: ${audioBytes.length}');
          
          // Play the audio
          await _audioPlayer.stop();
          await _audioPlayer.play(BytesSource(audioBytes));
          
          _isPlaying = true;
          
          // Listen for completion
          _audioPlayer.onPlayerComplete.listen((event) {
            _isPlaying = false;
            print('✅ TTS: Audio playback completed');
          });
          
          print('✅ TTS: Audio playback started');
          return true;
        } else {
          print('❌ TTS: Server returned error: ${data['message']}');
          return false;
        }
      } else {
        print('❌ TTS: HTTP error ${response.statusCode} - ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ TTS Error: $e');
      return false;
    }
  }

  static Future<void> stopSpeech() async {
    await _audioPlayer.stop();
    _isPlaying = false;
    print('⏹️ TTS: Audio stopped');
  }

  static Future<void> pauseSpeech() async {
    await _audioPlayer.pause();
    _isPlaying = false;
  }

  static Future<void> resumeSpeech() async {
    await _audioPlayer.resume();
    _isPlaying = true;
  }

  static int min(int a, int b) => a < b ? a : b;
}