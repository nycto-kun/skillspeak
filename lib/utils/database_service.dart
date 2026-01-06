import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Session {
  final String id;
  final String userId;
  final String language;
  final String transcript;
  final int wpm;
  final int fillerWords;
  final List<String> fillerWordsList;
  final int pronunciationScore;
  final List<String> suggestions;
  final String filePath;
  final int duration;
  final DateTime date;

  Session({
    required this.id,
    required this.userId,
    required this.language,
    required this.transcript,
    required this.wpm,
    required this.fillerWords,
    required this.fillerWordsList,
    required this.pronunciationScore,
    required this.suggestions,
    required this.filePath,
    required this.duration,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'language': language,
    'transcript': transcript,
    'wpm': wpm,
    'fillerWords': fillerWords,
    'fillerWordsList': fillerWordsList,
    'pronunciationScore': pronunciationScore,
    'suggestions': suggestions,
    'filePath': filePath,
    'duration': duration,
    'date': date.toIso8601String(),
  };

  factory Session.fromJson(Map<String, dynamic> json) => Session(
    id: json['id'],
    userId: json['userId'],
    language: json['language'],
    transcript: json['transcript'],
    wpm: json['wpm'],
    fillerWords: json['fillerWords'],
    fillerWordsList: List<String>.from(json['fillerWordsList']),
    pronunciationScore: json['pronunciationScore'],
    suggestions: List<String>.from(json['suggestions']),
    filePath: json['filePath'],
    duration: json['duration'],
    date: DateTime.parse(json['date']),
  );
}

class UserPreferences {
  final String userId;
  final String language;
  final bool autoPlay;
  final bool showTutorial;

  UserPreferences({
    required this.userId,
    this.language = 'English',
    this.autoPlay = true,
    this.showTutorial = true,
  });

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'language': language,
    'autoPlay': autoPlay,
    'showTutorial': showTutorial,
  };

  factory UserPreferences.fromJson(Map<String, dynamic> json) => UserPreferences(
    userId: json['userId'],
    language: json['language'] ?? 'English',
    autoPlay: json['autoPlay'] ?? true,
    showTutorial: json['showTutorial'] ?? true,
  );
}

class DatabaseService {
  static const String _sessionsKey = 'user_sessions';
  static const String _preferencesKey = 'user_preferences';

  Future<void> saveSession(Session session) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = prefs.getStringList('${_sessionsKey}_${session.userId}') ?? [];
      
      sessionsJson.add(json.encode(session.toJson()));
      await prefs.setStringList('${_sessionsKey}_${session.userId}', sessionsJson);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving session: $e');
      }
    }
  }

  Future<List<Session>> getSessions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = prefs.getStringList('${_sessionsKey}_$userId') ?? [];
      
      return sessionsJson.map((jsonStr) {
        return Session.fromJson(Map<String, dynamic>.from(json.decode(jsonStr)));
      }).toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error loading sessions: $e');
      }
      return [];
    }
  }

  Future<void> deleteSession(String userId, String sessionId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionsJson = prefs.getStringList('${_sessionsKey}_$userId') ?? [];
      
      final updatedSessions = sessionsJson.where((jsonStr) {
        final session = Session.fromJson(Map<String, dynamic>.from(json.decode(jsonStr)));
        return session.id != sessionId;
      }).toList();
      
      await prefs.setStringList('${_sessionsKey}_$userId', updatedSessions);
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting session: $e');
      }
    }
  }

  Future<void> clearUserSessions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('${_sessionsKey}_$userId');
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing sessions: $e');
      }
    }
  }

  Future<void> savePreferences(UserPreferences preferences) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '${_preferencesKey}_${preferences.userId}', 
        json.encode(preferences.toJson())
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error saving preferences: $e');
      }
    }
  }

  Future<UserPreferences> getPreferences(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final preferencesJson = prefs.getString('${_preferencesKey}_$userId');
      
      if (preferencesJson != null) {
        return UserPreferences.fromJson(
          Map<String, dynamic>.from(json.decode(preferencesJson))
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading preferences: $e');
      }
    }
    
    return UserPreferences(userId: userId);
  }
}