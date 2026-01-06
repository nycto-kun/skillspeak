import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillspeak/utils/backend_service.dart';

class User {
  final int id;
  final String email;
  final String name;
  final String? preferredLanguage;
  final int totalSessions;
  final String createdAt;
  final String? lastLogin;
  final bool emailVerified;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.preferredLanguage,
    this.totalSessions = 0,
    required this.createdAt,
    this.lastLogin,
    required this.emailVerified,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'preferred_language': preferredLanguage,
    'total_sessions': totalSessions,
    'created_at': createdAt,
    'last_login': lastLogin,
    'email_verified': emailVerified,
  };

factory User.fromJson(Map<String, dynamic> json) => User(
  id: json['id'] ?? 0,
  email: json['email'] ?? '',
  name: json['name'] ?? '',
  preferredLanguage: json['preferred_language'],
  totalSessions: json['total_sessions'] ?? 0,
  createdAt: json['created_at'] ?? '',
  lastLogin: json['last_login'],
  emailVerified: _parseEmailVerified(json['email_verified']), // Use helper function
);

// Add this helper function to handle both bool and int types
static bool _parseEmailVerified(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) {
    return value.toLowerCase() == 'true' || value == '1';
  }
  return false;
}

  User copyWith({
    int? id,
    String? email,
    String? name,
    String? preferredLanguage,
    int? totalSessions,
    String? createdAt,
    String? lastLogin,
    bool? emailVerified,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      totalSessions: totalSessions ?? this.totalSessions,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      emailVerified: emailVerified ?? this.emailVerified,
    );
  }
}

class AuthService with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String? get error => _error;

  AuthService() {
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    _setLoading(true);
    _error = null;
    
    try {
      final isLoggedIn = await BackendService.isLoggedIn();
      print('🔐 AuthService: isLoggedIn = $isLoggedIn');
      
      if (isLoggedIn) {
        await loadUserProfile();
      } else {
        print('🔐 No user logged in');
        _currentUser = null;
      }
    } catch (e) {
      _error = 'Failed to load user session: $e';
      print('❌ Error loading current user: $e');
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> register(String email, String password, String name) async {
    _setLoading(true);
    _error = null;
    
    try {
      print('👤 AuthService: Starting registration');
      
      final result = await BackendService.register(email, password, name);
      
      if (result['success'] == true) {
        print('✅ AuthService: Registration successful, email verification required');
        
        // Don't load profile yet - user needs to verify email first
        return {
          'success': true, 
          'requiresVerification': true,
          'message': result['data']['message'] ?? 'Registration successful'
        };
      } else {
        _error = result['error'] ?? 'Registration failed';
        print('❌ AuthService: Registration failed: $_error');
        return {'success': false, 'error': _error};
      }
    } catch (e) {
      _error = 'Registration failed: $e';
      print('❌ AuthService: Registration exception: $e');
      return {'success': false, 'error': _error};
    } finally {
      _setLoading(false);
    }
  }

  // Email verification methods
  Future<Map<String, dynamic>> verifyEmail(String email, String otp) async {
    _setLoading(true);
    _error = null;
    
    try {
      print('✅ AuthService: Verifying email for: $email');
      
      final result = await BackendService.verifyEmail(email, otp);
      
      if (result['success'] == true) {
        print('✅ AuthService: Email verified successfully');
        return {'success': true};
      } else {
        _error = result['error'] ?? 'Verification failed';
        print('❌ AuthService: Email verification failed: $_error');
        return {'success': false, 'error': _error};
      }
    } catch (e) {
      _error = 'Verification failed: $e';
      print('❌ AuthService: Verification exception: $e');
      return {'success': false, 'error': _error};
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, dynamic>> resendVerificationEmail(String email) async {
    _setLoading(true);
    _error = null;
    
    try {
      print('📧 AuthService: Resending verification email to: $email');
      
      final result = await BackendService.sendVerificationEmail(email);
      
      if (result['success'] == true) {
        print('✅ AuthService: Verification email sent successfully');
        return {'success': true};
      } else {
        _error = result['error'] ?? 'Failed to resend verification email';
        print('❌ AuthService: Failed to resend verification email: $_error');
        return {'success': false, 'error': _error};
      }
    } catch (e) {
      _error = 'Failed to resend verification email: $e';
      print('❌ AuthService: Resend verification exception: $e');
      return {'success': false, 'error': _error};
    } finally {
      _setLoading(false);
    }
  }
  
  Future<Map<String, dynamic>> login(String email, String password) async {
    _setLoading(true);
    _error = null;
    
    try {
      print('👤 AuthService: Starting login');
      
      final result = await BackendService.login(email, password);
      
      if (result['success'] == true) {
        print('✅ AuthService: Login successful, loading profile...');
        await loadUserProfile();
        
        // Test protected endpoint
        try {
          final protectedTest = await BackendService.testProtectedEndpoint();
          print('🔐 Protected endpoint test: ${protectedTest['success'] ? 'PASS' : 'FAIL'}');
        } catch (e) {
          print('⚠️ Protected endpoint test failed: $e');
        }
        
        return {'success': true};
      } else {
        _error = result['error'] ?? 'Login failed';
        print('❌ AuthService: Login failed: $_error');
        return {'success': false, 'error': _error};
      }
    } catch (e) {
      _error = 'Login failed: $e';
      print('❌ AuthService: Login exception: $e');
      return {'success': false, 'error': _error};
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    
    try {
      print('👤 AuthService: Logging out...');
      await BackendService.logout();
      _currentUser = null;
      _error = null;
      print('✅ AuthService: User logged out successfully');
    } catch (e) {
      _error = 'Logout failed: $e';
      print('❌ AuthService: Logout exception: $e');
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> loadUserProfile() async {
    _setLoading(true);
    _error = null;
    
    try {
      print('👤 AuthService: Loading user profile...');
      final result = await BackendService.getUserProfile();
      
      if (result['success'] == true && result['data'] != null) {
        _currentUser = User.fromJson(result['data']);
        print('✅ AuthService: Profile loaded: ${_currentUser?.name}');
        print('✅ AuthService: Email verified: ${_currentUser?.emailVerified}');
      } else {
        _error = result['error'] ?? 'Failed to load profile';
        print('❌ AuthService: Failed to load profile: $_error');
        // If profile load fails, user might be logged out
        await _clearAuthState();
      }
    } catch (e) {
      _error = 'Error loading profile: $e';
      print('❌ AuthService: Error loading profile: $e');
      await _clearAuthState();
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  void updateProfile(Map<String, dynamic> updates) {
    if (_currentUser != null) {
      // Create updated user object
      final updatedUser = User(
        id: _currentUser!.id,
        email: updates['email'] ?? _currentUser!.email,
        name: updates['name'] ?? _currentUser!.name,
        preferredLanguage: updates['preferredLanguage'] ?? _currentUser!.preferredLanguage,
        totalSessions: updates['totalSessions'] ?? _currentUser!.totalSessions,
        createdAt: _currentUser!.createdAt,
        lastLogin: updates['lastLogin'] ?? _currentUser!.lastLogin,
        emailVerified: updates['emailVerified'] ?? _currentUser!.emailVerified,
      );
      
      _currentUser = updatedUser;
      notifyListeners();
      print('✅ AuthService: User profile updated locally');
    }
  }

  Future<Map<String, dynamic>> updateProfileBackend({
    String? name,
    String? newPassword,
    String? preferredLanguage,
  }) async {
    _setLoading(true);
    _error = null;
    
    try {
      print('👤 AuthService: Updating profile on backend...');
      
      final result = await BackendService.updateUserProfile(
        name: name,
        newPassword: newPassword,
        preferredLanguage: preferredLanguage,
      );
      
      if (result['success'] == true) {
        print('✅ AuthService: Profile updated on backend');
        
        // Reload user profile to get updated data
        await loadUserProfile();
        
        return {'success': true};
      } else {
        _error = result['error'] ?? 'Profile update failed';
        print('❌ AuthService: Profile update failed: $_error');
        return {'success': false, 'error': _error};
      }
    } catch (e) {
      _error = 'Profile update failed: $e';
      print('❌ AuthService: Profile update exception: $e');
      return {'success': false, 'error': _error};
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _clearAuthState() async {
    _currentUser = null;
    try {
      await BackendService.logout();
    } catch (e) {
      print('⚠️ Error during cleanup logout: $e');
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}