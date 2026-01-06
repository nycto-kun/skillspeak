import 'package:flutter/foundation.dart';
import 'package:skillspeak/utils/backend_service.dart';

class AppState with ChangeNotifier {
  String _currentLanguage = 'English';
  bool _isRecording = false;
  String _recordingTime = '00:00';
  Map<String, dynamic> _analysisResults = {};
  List<Map<String, dynamic>> _sessionHistory = [];
  bool _isLoading = false;

  String get currentLanguage => _currentLanguage;
  bool get isRecording => _isRecording;
  String get recordingTime => _recordingTime;
  Map<String, dynamic> get analysisResults => _analysisResults;
  List<Map<String, dynamic>> get sessionHistory => _sessionHistory;
  bool get isLoading => _isLoading;

  // Initialize user data when user logs in
  Future<void> initializeUserData(int userId) async {
    await loadUserSessions();
  }

  // Clear user data when user logs out
  void clearUserData() {
    _sessionHistory.clear();
    _analysisResults = {};
    _currentLanguage = 'English';
    notifyListeners();
  }

  Future<void> loadUserSessions() async {
    _setLoading(true);
    
    try {
      final result = await BackendService.getUserSessions();
      if (result['success']) {
        _sessionHistory = List<Map<String, dynamic>>.from(result['data']);
        _sessionHistory.sort((a, b) => b['date'].compareTo(a['date']));
        notifyListeners();
      }
    } catch (e) {
      print('Error loading sessions: $e');
    } finally {
      _setLoading(false);
    }
  }

  void setCurrentLanguage(String language) {
    _currentLanguage = language;
    notifyListeners();
  }

  void setIsRecording(bool recording) {
    _isRecording = recording;
    notifyListeners();
  }

  void setRecordingTime(String time) {
    _recordingTime = time;
    notifyListeners();
  }

  void setAnalysisResults(Map<String, dynamic> results) {
    _analysisResults = results;
    notifyListeners();
  }

  Future<void> addToSessionHistory(Map<String, dynamic> session) async {
    try {
      final result = await BackendService.saveSession(
        language: session['language'] ?? _currentLanguage,
        transcript: session['transcript'] ?? '',
        wpm: session['wpm'] ?? 0,
        fillerWords: session['fillerWords'] ?? 0,
        fillerWordsList: List<String>.from(session['fillerWordsList'] ?? []),
        pronunciationScore: session['pronunciationScore'] ?? 0,
        suggestions: List<String>.from(session['suggestions'] ?? []),
        filePath: session['filePath'] ?? '',
        duration: session['duration'] ?? 0,
      );

      if (result['success']) {
        // Reload sessions to get the updated list
        await loadUserSessions();
      } else {
        print('Failed to save session: ${result['error']}');
      }
    } catch (e) {
      print('Error saving session: $e');
    }
  }

  Future<void> clearSessionHistory() async {
    // Note: This would require a new endpoint in the backend
    // For now, we'll handle this by deleting sessions one by one
    _setLoading(true);
    
    try {
      // Delete all sessions one by one
      for (final session in _sessionHistory) {
        await BackendService.deleteSession(session['id']);
      }
      
      await loadUserSessions(); // Reload empty list
    } catch (e) {
      print('Error clearing sessions: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteSession(int sessionId) async {
    try {
      final result = await BackendService.deleteSession(sessionId);
      if (result['success']) {
        await loadUserSessions(); // Reload updated list
      }
    } catch (e) {
      print('Error deleting session: $e');
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}