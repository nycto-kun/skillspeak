import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillspeak/utils/app_state.dart';
import 'package:skillspeak/utils/api_service.dart';
import 'package:skillspeak/utils/audio_recorder.dart';
import 'package:skillspeak/utils/glass_components.dart';
import 'dart:io';

class RecordingPage extends StatefulWidget {
  @override
  _RecordingPageState createState() => _RecordingPageState();
}

class _RecordingPageState extends State<RecordingPage> {
  String _recordingPath = '';
  int _recordingDuration = 0;
  Timer? _timer;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    Provider.of<AppState>(context, listen: false).setIsRecording(false);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _recordingDuration++);
      Provider.of<AppState>(context, listen: false)
          .setRecordingTime(AudioRecorderUtil.formatDuration(_recordingDuration));
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _startRecording() async {
    try {
      String filePath = await AudioRecorderUtil.startRecording();
      setState(() {
        _recordingPath = filePath;
        _recordingDuration = 0;
        _isRecording = true;
      });
      _startTimer();
      Provider.of<AppState>(context, listen: false).setIsRecording(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _stopRecording() async {
    try {
      Map<String, dynamic> result = await AudioRecorderUtil.stopRecording();
      _stopTimer();
      setState(() => _isRecording = false);
      Provider.of<AppState>(context, listen: false).setIsRecording(false);
      _analyzeRecording(result['path']);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  Future<void> _analyzeRecording(String filePath) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        backgroundColor: Color(0xFF667EEA),
        content: Column(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(color: Colors.white), SizedBox(height: 20), Text('Analyzing...', style: TextStyle(color: Colors.white))]),
      ),
    );

    try {
      String language = Provider.of<AppState>(context, listen: false).currentLanguage;
      Map<String, dynamic> results = await ApiService.analyzeAudioFile(File(filePath), language);
      Map<String, dynamic> session = {
        ...results,
        'date': DateTime.now().toString(),
        'filePath': filePath,
        'language': language,
        'duration': _recordingDuration,
      };
      Provider.of<AppState>(context, listen: false).addToSessionHistory(session);
      Provider.of<AppState>(context, listen: false).setAnalysisResults(results);
      Navigator.pop(context);
      Navigator.pushReplacementNamed(context, '/results');
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void dispose() {
    _stopTimer();
    if (_isRecording) AudioRecorderUtil.cancelRecording();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Record Speech'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            if (_isRecording) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  backgroundColor: const Color(0xFF667EEA),
                  title: const Text('Stop?', style: TextStyle(color: Colors.white)),
                  content: const Text('Stop recording and go back?', style: TextStyle(color: Colors.white70)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white60))),
                    TextButton(onPressed: () {
                      AudioRecorderUtil.cancelRecording();
                      _stopTimer();
                      setState(() => _isRecording = false);
                      Navigator.pop(context);
                      Navigator.pop(context);
                    }, child: const Text('Stop', style: TextStyle(color: Colors.white))),
                  ],
                ),
              );
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Text(
                AudioRecorderUtil.formatDuration(_recordingDuration),
                style: const TextStyle(fontSize: 60, fontWeight: FontWeight.w200, color: Colors.white, fontFeatures: [FontFeature.tabularFigures()]),
              ),
              const SizedBox(height: 10),
              Text(
                _isRecording ? "Recording in progress..." : "Tap below to start",
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const Spacer(),
              Center(
                child: RippleRecordButton(
                  isRecording: _isRecording,
                  onTap: _isRecording ? _stopRecording : _startRecording,
                ),
              ),
              const Spacer(),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _buildGlassChip('Filler Detection'),
                  _buildGlassChip('Pace Analysis'),
                  _buildGlassChip('Pronunciation'),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlassChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    );
  }
}