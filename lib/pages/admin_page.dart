import 'package:flutter/material.dart';
import 'package:skillspeak/utils/backend_service.dart';
import 'package:skillspeak/utils/glass_components.dart';

class AdminPage extends StatefulWidget {
  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final statsResult = await BackendService.getAdminStats();
      if (statsResult['success']) _stats = statsResult['data'];
    } catch (e) {
      print('Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Admin')),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    GlassCard(
                      child: Column(
                        children: [
                          const Text("Total Users", style: TextStyle(color: Colors.white70)),
                          Text("${_stats['total_users'] ?? 0}", style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    GlassCard(
                      child: Column(
                        children: [
                          const Text("Total Sessions", style: TextStyle(color: Colors.white70)),
                          Text("${_stats['total_sessions'] ?? 0}", style: const TextStyle(fontSize: 32, color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}