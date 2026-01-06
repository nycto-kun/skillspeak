import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillspeak/utils/app_state.dart';
import 'package:intl/intl.dart';
import 'package:skillspeak/utils/glass_components.dart';

class HistoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sessions = Provider.of<AppState>(context).sessionHistory;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Session History'),
        actions: [
          if (sessions.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _clearHistory(context),
            ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: SafeArea(
          child: sessions.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64, color: Colors.white38),
                      SizedBox(height: 20),
                      Text('No sessions yet', style: TextStyle(fontSize: 18, color: Colors.white70)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final session = sessions[index];
                    final date = session['date'] != null 
                        ? DateFormat('MMM dd, yyyy - HH:mm').format(DateTime.parse(session['date'])) 
                        : 'Unknown date';
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        onTap: () {
                          Provider.of<AppState>(context, listen: false).setAnalysisResults(session);
                          Navigator.pushNamed(context, '/results');
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(date, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 8),
                                  Text('Language: ${session['language']}', style: const TextStyle(color: Colors.white70)),
                                  Text('WPM: ${session['wpm']} • Score: ${session['pronunciationScore']}%', style: const TextStyle(color: Colors.white70)),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  void _clearHistory(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF667EEA),
        title: const Text('Clear History?', style: TextStyle(color: Colors.white)),
        content: const Text('This cannot be undone.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white60))),
          TextButton(
            onPressed: () {
              Provider.of<AppState>(context, listen: false).clearSessionHistory();
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}