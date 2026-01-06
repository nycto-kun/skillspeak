import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://skillspeak-api.onrender.com';
  // Analyze audio file
  static Future<Map<String, dynamic>> analyzeAudioFile(
      File audioFile, String language) async {
    try {
      var request = http.MultipartRequest(
          'POST', Uri.parse('$baseUrl/analyze-file'));
      
      request.files.add(
          await http.MultipartFile.fromPath('audio', audioFile.path));
      request.fields['language'] = language;

      var response = await request.send();
      String responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return json.decode(responseBody);
      } else {
        // Fallback to mock data if API is not available
        return await _getMockAnalysis(language);
      }
    } catch (e) {
      // Fallback to mock data
      print('API Error: $e');
      return await _getMockAnalysis(language);
    }
  }

  // Get text-to-speech feedback
  static Future<String> getTextToSpeech(String text, String language) async {
    try {
      var response = await http.get(
        Uri.parse('$baseUrl/text-to-speech?text=${Uri.encodeComponent(text)}&language=$language'),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> result = json.decode(response.body);
        return result['audio_url'] ?? '';
      } else {
        return '';
      }
    } catch (e) {
      return '';
    }
  }

  // Health check
  static Future<bool> healthCheck() async {
    try {
      var response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Mock data for demonstration when API is unavailable
  static Future<Map<String, dynamic>> _getMockAnalysis(String language) async {
    await Future.delayed(const Duration(seconds: 2));
    
    Map<String, List<String>> languageFillerWords = {
      'English': ['um', 'uh', 'like', 'you know', 'actually'],
      'Tagalog': ['ano', 'alam mo', 'parang', 'eh'],
      'Spanish': ['eh', 'este', 'o sea', 'bueno'],
      'French': ['euh', 'alors', 'donc', 'en fait'],
      'Japanese': ['あの', 'ええと', 'まあ', 'その'],
    };

    Map<String, List<String>> languageSuggestions = {
      'English': [
        'Try to reduce filler words like "um" and "like"',
        'Maintain a consistent pace throughout your speech',
        'Practice difficult words: specifically, development, statistics',
        'Use pauses effectively instead of filler words'
      ],
      'Tagalog': [
        'Bawasan ang paggamit ng "ano" at "alam mo"',
        'Panatilihin ang tamang bilis ng pagsasalita',
        'Magsanay sa mahihirap na salita',
        'Gumamit ng mga pause sa halip na filler words'
      ],
      'Spanish': [
        'Intenta reducir el uso de "eh" y "este"',
        'Mantén un ritmo constante en tu discurso',
        'Practica palabras difíciles',
        'Usa pausas en lugar de palabras de relleno'
      ],
      'French': [
        'Essayez de réduire l\'utilisation de "euh" et "alors"',
        'Maintenez un rythme constant dans votre discours',
        'Pratiquez des mots difficiles',
        'Utilisez des pauses au lieu de mots de remplissage'
      ],
      'Japanese': [
        '「あの」や「ええと」のようなフィラー言葉を減らしましょう',
        'スピーチのペースを一定に保ちましょう',
        '難しい言葉を練習しましょう',
        'フィラー言葉の代わりに間を活用しましょう'
      ],
    };

    final fillerWordsList = languageFillerWords[language] ?? ['um', 'uh', 'like'];
    final suggestions = languageSuggestions[language] ?? [
      'Try to reduce filler words',
      'Maintain a consistent pace',
      'Practice difficult words'
    ];

    return {
      "transcript": "This is a sample transcription of your speech in $language. It demonstrates how the app would work with a real backend API. In a real implementation, this would be the actual text extracted from your audio recording.",
      "language": language,
      "wpm": 120 + DateTime.now().millisecond % 60,
      "fillerWords": DateTime.now().millisecond % 10 + 2,
      "fillerWordsList": fillerWordsList.sublist(0, DateTime.now().millisecond % 3 + 2),
      "pronunciationScore": 70 + DateTime.now().millisecond % 30,
      "suggestions": suggestions,
    };
  }
}