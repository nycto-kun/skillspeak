import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BackendService {
  static const String baseUrl = 'https://skillspeak-api.onrender.com';
  
  // SharedPreferences keys
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';
  
  // Get headers with auth token
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey) ?? '';
    
    print('🔑 Using token: ${token.isNotEmpty ? token.substring(0, 20) + "..." : "NO TOKEN"}');
    
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
  
  // Connection test method
  static Future<Map<String, dynamic>> testConnection() async {
    try {
      print('🔌 Testing connection to: $baseUrl');
      final response = await http.get(Uri.parse('$baseUrl/health'));
      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Connected to API successfully'};
      } else {
        return {'success': false, 'error': 'API returned status ${response.statusCode}'};
      }
    } catch (e) {
      print('❌ Connection error: $e');
      return {'success': false, 'error': 'Failed to connect: $e'};
    }
  }

  // Email verification methods
  static Future<Map<String, dynamic>> sendVerificationEmail(String email) async {
    try {
      print('📧 Sending verification email to: $email');
      final response = await http.post(
        Uri.parse('$baseUrl/send-verification-email'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email}),
      );
      
      print('📡 Send verification email response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Send verification email exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> verifyEmail(String email, String otp) async {
    try {
      print('✅ Verifying email: $email with OTP: $otp');
      final response = await http.post(
        Uri.parse('$baseUrl/verify-email'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'otp': otp}),
      );
      
      print('📡 Verify email response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Verify email exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // Auth methods
  static Future<Map<String, dynamic>> register(String email, String password, String name) async {
    try {
      print('🔄 Attempting registration for: $email');
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'name': name,
        }),
      );
      
      print('📡 Registration response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // For email verification, we don't save auth data yet
        // The user needs to verify their email first
        
        print('✅ Registration successful, email verification required');
        return {'success': true, 'data': data, 'requiresVerification': true};
      } else {
        final error = json.decode(response.body);
        print('❌ Registration failed: ${error['detail']}');
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Registration exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }
  
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('🔄 Attempting login for: $email');
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );
      
      print('📡 Login response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Save auth data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, data['token']);
        await prefs.setInt(_userIdKey, data['user_id']);
        await prefs.setString(_userEmailKey, email);
        await prefs.setString(_userNameKey, data['name']);
        
        // Verify save
        final savedToken = prefs.getString(_tokenKey);
        print('💾 Login token saved: ${savedToken != null ? "YES" : "NO"}');
        
        print('✅ Login successful');
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        print('❌ Login failed: ${error['detail']}');
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Login exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userNameKey);
    print('🔐 Logged out and cleared local storage');
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final hasToken = token != null && token.isNotEmpty;
    print('🔐 isLoggedIn check: $hasToken');
    return hasToken;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  // User profile methods
  static Future<Map<String, dynamic>> getUserProfile() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/user/profile'),
        headers: headers,
      );
      
      print('📡 Get profile response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Get profile exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> updateUserProfile({
    String? name,
    String? preferredLanguage,
    String? newPassword,
  }) async {
    try {
      final headers = await _getHeaders();
      
      final updateData = <String, dynamic>{};
      if (name != null && name.isNotEmpty) updateData['name'] = name;
      if (preferredLanguage != null && preferredLanguage.isNotEmpty) 
        updateData['preferred_language'] = preferredLanguage;
      if (newPassword != null && newPassword.isNotEmpty) 
        updateData['new_password'] = newPassword;
      
      print('🔄 Updating profile with data: $updateData');
      
      final response = await http.put(
        Uri.parse('$baseUrl/user/profile'),
        headers: headers,
        body: json.encode(updateData),
      );
      
      print('📡 Update profile response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        // Update local storage if name changed
        if (name != null && name.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_userNameKey, name);
        }
        
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['detail'] ?? 'Unknown error';
        return {'success': false, 'error': errorMessage};
      }
    } catch (e) {
      print('❌ Update profile exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // Session methods
static Future<Map<String, dynamic>> saveSession({
  required String language,
  required String transcript,
  required int wpm,
  required int fillerWords,
  required List<String> fillerWordsList,
  required int pronunciationScore,
  required List<String> suggestions,
  required String filePath,
  required int duration,
}) async {
  try {
    final token = await getToken();
    if (token == null) {
      return {'success': false, 'error': 'Not authenticated'};
    }
    
    print('💾 Saving session to backend...');
    print('📊 Session data:');
    print('  Language: $language');
    print('  WPM: $wpm');
    print('  Filler Words: $fillerWords');
    print('  Duration: $duration');
    print('  File Path: $filePath');
    
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/sessions'),
    );
    
    request.headers['Authorization'] = 'Bearer $token';
    
    // Add form fields
    request.fields.addAll({
      'language': language,
      'transcript': transcript,
      'wpm': wpm.toString(),
      'filler_words': fillerWords.toString(),
      'pronunciation_score': pronunciationScore.toString(),
      'duration': duration.toString(),
      'file_path': filePath,
      'filler_words_list': json.encode(fillerWordsList),
      'suggestions': json.encode(suggestions),
    });
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    print('📡 Save session response: ${response.statusCode} - ${response.body}');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('✅ Session saved successfully with ID: ${data['session_id']}');
      return {'success': true, 'data': data};
    } else {
      final errorData = json.decode(response.body);
      final errorMessage = errorData['detail'] ?? 'Unknown error';
      print('❌ Failed to save session: $errorMessage');
      return {'success': false, 'error': errorMessage};
    }
  } catch (e) {
    print('❌ Save session exception: $e');
    return {'success': false, 'error': 'Connection failed: $e'};
  }
}

  static Future<Map<String, dynamic>> getUserSessions() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/sessions'),
        headers: headers,
      );
      
      print('📡 Get sessions response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Get sessions exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> deleteSession(int sessionId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/sessions/$sessionId'),
        headers: headers,
      );
      
      print('📡 Delete session response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Delete session exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // Admin methods
  static Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/admin/stats'),
        headers: headers,
      );
      
      print('📡 Admin stats response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ Admin stats exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getAllUsers() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/admin/users'),
        headers: headers,
      );
      
      print('📡 All users response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ All users exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  static Future<Map<String, dynamic>> getAllSessions() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/admin/sessions'),
        headers: headers,
      );
      
      print('📡 All sessions response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'error': error['detail']};
      }
    } catch (e) {
      print('❌ All sessions exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // Test if we can access protected endpoints
  static Future<Map<String, dynamic>> testProtectedEndpoint() async {
    try {
      final headers = await _getHeaders();
      print('🔐 Testing protected endpoint with headers: $headers');
      
      final response = await http.get(
        Uri.parse('$baseUrl/user/profile'),
        headers: headers,
      );
      
      print('📡 Protected endpoint response: ${response.statusCode} - ${response.body}');
      
      if (response.statusCode == 200) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        return {'success': false, 'error': 'Status ${response.statusCode}'};
      }
    } catch (e) {
      print('❌ Protected endpoint exception: $e');
      return {'success': false, 'error': 'Connection failed: $e'};
    }
  }

  // Debug method to check stored auth data
  static Future<void> debugAuthStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final userId = prefs.getInt(_userIdKey);
    final email = prefs.getString(_userEmailKey);
    final name = prefs.getString(_userNameKey);
    
    print('=== AUTH STORAGE DEBUG ===');
    print('Token: ${token != null ? token.substring(0, 20) + "..." : "NULL"}');
    print('User ID: $userId');
    print('Email: $email');
    print('Name: $name');
    print('========================');
  }
}