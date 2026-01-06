import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:skillspeak/utils/app_state.dart';
import 'package:skillspeak/utils/api_service.dart';
import 'package:skillspeak/utils/auth_service.dart';
import 'package:skillspeak/utils/glass_components.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.history), onPressed: () => Navigator.pushNamed(context, '/history')),
          IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.pushNamed(context, '/settings')),
          IconButton(icon: const Icon(Icons.person), onPressed: () => Navigator.pushNamed(context, '/profile')),
          IconButton(icon: const Icon(Icons.logout), onPressed: () => _showLogoutDialog(context)),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: SafeArea(
          child: Consumer<AppState>(
            builder: (context, appState, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hello, ${user?.name ?? 'User'}!",
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const Text(
                      "Let's practice your speech.",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 20),

                    GlassCard(
                      child: Column(
                        children: [
                          const Icon(Icons.mic, size: 60, color: Colors.white),
                          const SizedBox(height: 10),
                          const Text("Ready to record?", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 5),
                          const Text("We analyze WPM, fillers & clarity.", style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 20),
                          GlassButton(
                            text: 'START RECORDING',
                            onPressed: () => Navigator.pushNamed(context, '/record'),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () => _uploadAudioFile(context, appState.currentLanguage),
                            child: const Text("Or upload an audio file", style: TextStyle(color: Colors.white70, decoration: TextDecoration.underline)),
                          )
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),

                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: appState.currentLanguage,
                          dropdownColor: const Color(0xFF667EEA),
                          isExpanded: true,
                          icon: const Icon(Icons.language, color: Colors.white),
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          items: ['English', 'Tagalog', 'Spanish', 'French', 'Japanese']
                              .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                              .toList(),
                          onChanged: (val) => appState.setCurrentLanguage(val!),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Text('Recent Sessions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 10),

                    Expanded(
                      child: appState.sessionHistory.isEmpty
                          ? const Center(child: Text('No sessions yet.', style: TextStyle(color: Colors.white54)))
                          : ListView.builder(
                              itemCount: appState.sessionHistory.length,
                              itemBuilder: (context, index) {
                                var session = appState.sessionHistory[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: GlassCard(
                                    padding: const EdgeInsets.all(15),
                                    onTap: () {
                                      appState.setAnalysisResults(session);
                                      Navigator.pushNamed(context, '/results');
                                    },
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle),
                                          child: const Icon(Icons.graphic_eq, color: Colors.white),
                                        ),
                                        const SizedBox(width: 15),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(session['date']?.substring(0, 10) ?? 'Unknown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                              Text('${session['wpm']} WPM • ${session['language']}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                            ],
                                          ),
                                        ),
                                        const Icon(Icons.chevron_right, color: Colors.white54),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _uploadAudioFile(BuildContext context, String language) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.audio, allowMultiple: false);
      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const AlertDialog(
            backgroundColor: Color(0xFF667EEA),
            content: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: Colors.white), SizedBox(height: 20), Text('Processing...', style: TextStyle(color: Colors.white))]),
          ),
        );

        try {
          Map<String, dynamic> results = await ApiService.analyzeAudioFile(file, language);
          Map<String, dynamic> session = {
            ...results,
            'date': DateTime.now().toString(),
            'filePath': file.path,
            'language': language,
            'duration': 0,
          };
          Provider.of<AppState>(context, listen: false).addToSessionHistory(session);
          Provider.of<AppState>(context, listen: false).setAnalysisResults(results);
          Navigator.pop(context);
          Navigator.pushReplacementNamed(context, '/results');
        } catch (e) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to analyze: $e')));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to pick file: $e')));
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF667EEA),
        title: const Text('Logout?', style: TextStyle(color: Colors.white)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white60))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Provider.of<AuthService>(context, listen: false).logout();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}