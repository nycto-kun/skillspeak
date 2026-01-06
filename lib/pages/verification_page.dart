import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillspeak/utils/auth_service.dart';
import 'package:skillspeak/utils/glass_components.dart';

class VerificationPage extends StatefulWidget {
  final String email;
  final String password;
  final String name;

  const VerificationPage({Key? key, required this.email, required this.password, required this.name}) : super(key: key);

  @override
  _VerificationPageState createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  final _otpCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> _verify() async {
    setState(() => _isLoading = true);
    final auth = Provider.of<AuthService>(context, listen: false);
    final res = await auth.verifyEmail(widget.email, _otpCtrl.text.trim());
    
    if (res['success']) {
       final loginRes = await auth.login(widget.email, widget.password);
       if (loginRes['success']) {
         Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
       } else {
         Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
       }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['error'] ?? 'Failed')));
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Verify Email')),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Icon(Icons.mark_email_read, size: 60, color: Colors.white),
                const SizedBox(height: 20),
                Text('Code sent to ${widget.email}', style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                const SizedBox(height: 40),
                GlassTextField(hint: 'Enter 6-digit Code', controller: _otpCtrl, keyboardType: TextInputType.number),
                const SizedBox(height: 20),
                GlassButton(text: 'VERIFY', onPressed: _verify, isLoading: _isLoading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}