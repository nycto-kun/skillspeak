import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillspeak/utils/app_state.dart';
import 'package:skillspeak/utils/api_service.dart';
import 'package:skillspeak/utils/glass_components.dart';

class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Settings')),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Consumer<AppState>(
              builder: (context, appState, child) {
                return ListView(
                  children: [
                    const Text('Language', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 10),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: appState.currentLanguage,
                          dropdownColor: const Color(0xFF667EEA),
                          isExpanded: true,
                          style: const TextStyle(color: Colors.white),
                          items: ['English', 'Tagalog', 'Spanish', 'French', 'Japanese']
                              .map((val) => DropdownMenuItem(value: val, child: Text(val)))
                              .toList(),
                          onChanged: (val) => appState.setCurrentLanguage(val!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text('Filler Words', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 10),
                    GlassCard(
                      child: Column(
                        children: [
                          _buildFillerRow('English', ['um', 'uh', 'like', 'you know', 'actually']),
                          _buildFillerRow('Tagalog', ['ano', 'alam mo', 'parang', 'eh']),
                          _buildFillerRow('Spanish', ['eh', 'este', 'o sea', 'bueno']),
                          _buildFillerRow('French', ['euh', 'alors', 'donc', 'en fait']),
                          _buildFillerRow('Japanese', ['あの', 'ええと', 'まあ', 'その']),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    GlassButton(
                      text: 'TEST API CONNECTION',
                      onPressed: () async {
                         bool connected = await ApiService.healthCheck();
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(connected ? "Connected!" : "Failed")));
                      },
                    )
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFillerRow(String lang, List<String> words) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$lang: ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          Expanded(child: Text(words.join(", "), style: const TextStyle(color: Colors.white70))),
        ],
      ),
    );
  }
}