import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skillspeak/utils/auth_service.dart';
import 'package:skillspeak/utils/glass_components.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text('Profile')),
      body: Container(
        decoration: const BoxDecoration(gradient: kBackgroundGradient),
        child: user == null 
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white24,
                          child: Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(user.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(user.email, style: const TextStyle(fontSize: 16, color: Colors.white70)),
                      const SizedBox(height: 32),

                      GlassCard(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem('Sessions', user.totalSessions.toString()),
                            _buildStatItem('Language', user.preferredLanguage ?? 'English'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      GlassCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            _buildMenuItem(Icons.person, 'Edit Profile', () => _showEditProfileDialog(context)),
                            _buildMenuItem(Icons.language, 'Preferences', () => Navigator.pushNamed(context, '/settings')),
                            _buildMenuItem(Icons.logout, 'Logout', () => _showLogoutDialog(context), isDestructive: true),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      leading: Icon(icon, color: isDestructive ? Colors.redAccent : Colors.white),
      title: Text(title, style: TextStyle(color: isDestructive ? Colors.redAccent : Colors.white)),
      trailing: Icon(Icons.arrow_forward_ios, color: isDestructive ? Colors.redAccent : Colors.white54, size: 16),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    // Reuse the logout dialog logic
    Provider.of<AuthService>(context, listen: false).logout();
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  void _showEditProfileDialog(BuildContext context) {
    // You can convert this to a Glass Dialog if preferred, sticking to standard for simplicity here
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser!;
    final nameController = TextEditingController(text: user.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF667EEA),
        title: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nameController, 
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: Colors.white70)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white60))),
          TextButton(
            onPressed: () {
              authService.updateProfileBackend(name: nameController.text.trim());
              Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}