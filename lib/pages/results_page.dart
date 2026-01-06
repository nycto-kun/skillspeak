import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillspeak/utils/app_state.dart';
import 'package:skillspeak/utils/audio_player.dart';
import 'package:skillspeak/utils/api_service.dart';
import 'package:skillspeak/utils/tts_service.dart';
import 'package:skillspeak/utils/glass_components.dart';

class ResultsPage extends StatefulWidget {
  @override
  _ResultsPageState createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  bool _isPlaying = false;
  Duration? _duration;
  Duration? _position;

  @override
  void initState() {
    super.initState();
    AudioPlayerUtil.init();
    
    // Listen to player state changes
    AudioPlayerUtil.getPlayerState().listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state.playing);
      }
    });

    // Listen to duration changes
    AudioPlayerUtil.getDuration().listen((duration) {
      if (mounted) {
        setState(() => _duration = duration);
      }
    });

    // Listen to position changes
    AudioPlayerUtil.getPosition().listen((position) {
      if (mounted) {
        setState(() => _position = position);
      }
    });
  }

  @override
  void dispose() {
    AudioPlayerUtil.stopAudio();
    TtsService.stopSpeech();
    super.dispose();
  }

  Future<void> _playRecording() async {
    final results = Provider.of<AppState>(context, listen: false).analysisResults;
    if (results['filePath'] != null) {
      await AudioPlayerUtil.playAudio(results['filePath']);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio file not found locally.'))
      );
    }
  }

  Future<void> _playFeedback() async {
    final results = Provider.of<AppState>(context, listen: false).analysisResults;
    if (results['transcript'] != null && results['language'] != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Generating audio...'))
      );
      await TtsService.speakText(results['transcript'], results['language']);
    }
  }

  void _navigateToDashboard() {
    // Clears stack and starts fresh at Home
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  void _recordAgain() {
    // Pushes Record page but keeps Home in the background
    // This prevents the black screen issue by ensuring there is a page behind it.
    Navigator.pushNamedAndRemoveUntil(
      context, 
      '/record', 
      ModalRoute.withName('/home')
    );
  }

  // Helper to count filler words
  Map<String, int> _getFillerCounts(List<dynamic>? fillerList) {
    if (fillerList == null) return {};
    Map<String, int> counts = {};
    for (var word in fillerList) {
      String w = word.toString().toLowerCase();
      counts[w] = (counts[w] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final results = Provider.of<AppState>(context).analysisResults;
    final fillerCounts = _getFillerCounts(results['fillerWordsList']);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // 1. ADDED BACK BUTTON TO DASHBOARD
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          tooltip: "Back to Dashboard",
          onPressed: _navigateToDashboard,
        ),
        title: const Text('Analysis Results', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            tooltip: "Read Transcript",
            onPressed: _playFeedback,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. AUDIO PLAYER CARD
                if (results['filePath'] != null)
                  GlassCard(
                    child: Column(
                      children: [
                        const Text(
                          'Recording Playback', 
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: Icon(
                                _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill, 
                                color: Colors.white, 
                                size: 50
                              ),
                              onPressed: () {
                                _isPlaying ? AudioPlayerUtil.stopAudio() : _playRecording();
                              },
                            ),
                          ],
                        ),
                        if (_duration != null && _position != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
                            child: LinearProgressIndicator(
                              value: (_duration!.inMilliseconds > 0) 
                                  ? _position!.inMilliseconds / _duration!.inMilliseconds 
                                  : 0.0,
                              color: kAccentColor,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 20),

                // 2. SCORE CARDS ROW
                Row(
                  children: [
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Text(
                              "${results['wpm'] ?? 0}", 
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)
                            ),
                            const Text("WPM", style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: GlassCard(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          children: [
                            Text(
                              "${results['pronunciationScore'] ?? 0}%", 
                              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.greenAccent)
                            ),
                            const Text("Clarity Score", style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // 3. FILLER WORD BREAKDOWN
                const Text(
                  "Filler Word Breakdown", 
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 10),
                GlassCard(
                  child: SizedBox(
                    width: double.infinity,
                    child: fillerCounts.isEmpty
                      ? const Center(
                          child: Text("Great job! No filler words detected.", style: TextStyle(color: Colors.white70))
                        )
                      : Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: fillerCounts.entries.map((entry) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.redAccent.withOpacity(0.2), 
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    entry.key, 
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Colors.white24,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      "${entry.value}", 
                                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                  ),
                ),
                const SizedBox(height: 25),

                // 4. TRANSCRIPT
                const Text(
                  "Transcript", 
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 10),
                GlassCard(
                  child: Text(
                    results['transcript'] ?? "No transcript available.",
                    style: const TextStyle(color: Colors.white70, height: 1.5, fontSize: 16),
                  ),
                ),
                const SizedBox(height: 25),

                // 5. SMART SUGGESTIONS
                if (results['suggestions'] != null && (results['suggestions'] as List).isNotEmpty) ...[
                  const Text(
                    "Smart Suggestions", 
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                  const SizedBox(height: 10),
                  GlassCard(
                    child: Column(
                      children: (results['suggestions'] as List).map<Widget>((s) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb, color: Colors.amberAccent, size: 22),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                s.toString(), 
                                style: const TextStyle(color: Colors.white, height: 1.4)
                              )
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                ],
                
                const SizedBox(height: 30),
                
                // 2. FIXED BUTTONS SECTION
                Column(
                  children: [
                    GlassButton(
                      text: 'RECORD AGAIN',
                      onPressed: _recordAgain, // Uses fixed navigation logic
                    ),
                    const SizedBox(height: 15),
                    TextButton(
                      onPressed: _navigateToDashboard,
                      child: const Text(
                        "Back to Dashboard",
                        style: TextStyle(color: Colors.white70, decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}