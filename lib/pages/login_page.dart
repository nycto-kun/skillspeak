import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillspeak/utils/auth_service.dart';
import 'package:skillspeak/main.dart';
import 'package:skillspeak/utils/glass_components.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  bool _isLogin = true;
  String _errorMessage = '';

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        height: double.infinity,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.1),
                        border: Border.all(color: Colors.white.withOpacity(0.2)),
                      ),
                      child: const Icon(Icons.graphic_eq, size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Skillspeak',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin ? 'Welcome Back!' : 'Create Your Account',
                      style: const TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    const SizedBox(height: 32),

                    if (_errorMessage.isNotEmpty)
                      GlassCard(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: Colors.redAccent),
                            const SizedBox(width: 10),
                            Expanded(child: Text(_errorMessage, style: const TextStyle(color: Colors.white))),
                          ],
                        ),
                      ),
                    if (_errorMessage.isNotEmpty) const SizedBox(height: 16),

                    GlassCard(
                      child: Column(
                        children: [
                          if (!_isLogin) ...[
                            GlassTextField(
                              hint: 'Full Name',
                              controller: _nameController,
                              icon: Icons.person_outline,
                              validator: (value) => (!_isLogin && (value == null || value.isEmpty)) ? 'Please enter your name' : null,
                            ),
                            const SizedBox(height: 16),
                          ],

                          GlassTextField(
                            hint: 'Email',
                            controller: _emailController,
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) => (value == null || !value.contains('@')) ? 'Please enter a valid email' : null,
                          ),
                          const SizedBox(height: 16),

                          GlassTextField(
                            hint: 'Password',
                            controller: _passwordController,
                            isPassword: true,
                            icon: Icons.lock_outline,
                            validator: (value) => (value == null || value.length < 6) ? 'Password must be at least 6 characters' : null,
                          ),
                          const SizedBox(height: 24),

                          GlassButton(
                            text: _isLogin ? 'LOGIN' : 'SIGN UP',
                            isLoading: authService.isLoading,
                            onPressed: () => _submit(authService),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isLogin = !_isLogin;
                          _errorMessage = '';
                        });
                      },
                      child: Text(
                        _isLogin ? "Don't have an account? Sign up" : "Already have an account? Login",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit(AuthService authService) async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (mounted) setState(() => _errorMessage = '');

    try {
      if (_isLogin) {
        final result = await authService.login(email, password);
        if (result['success']) {
          await Future.delayed(Duration(milliseconds: 100));
          navigatorKey.currentState?.pushReplacementNamed('/home');
        } else {
          if (mounted) setState(() => _errorMessage = result['error'] ?? 'An error occurred');
        }
      } else {
        final name = _nameController.text.trim();
        final result = await authService.register(email, password, name);
        if (result['success'] && result['requiresVerification'] == true) {
          _navigateToVerification(email, password, name);
        } else if (result['success']) {
          navigatorKey.currentState?.pushReplacementNamed('/home');
        } else {
          if (mounted) setState(() => _errorMessage = result['error'] ?? 'An error occurred');
        }
      }
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'An error occurred: $e');
    }
  }

  void _navigateToVerification(String email, String password, String name) {
    navigatorKey.currentState?.pushReplacementNamed(
      '/verification',
      arguments: {'email': email, 'password': password, 'name': name},
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}