import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/network_avatar.dart';
import 'edit_profile_screen.dart';
import 'my_applications_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const Scaffold(body: Center(child: Text('Belum masuk')));
    final accent = AppColors.userPrimary;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [accent, AppColors.userPrimaryDark]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(children: [
            NetworkAvatar(url: user.avatar, radius: 34, fallbackText: user.name),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(user.email, style: const TextStyle(color: Colors.white70)),
            ])),
          ]),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen())),
            icon: const Icon(Icons.edit), label: const Text('Edit Profil'),
          )),
          const SizedBox(width: 12),
          Expanded(child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), foregroundColor: accent, side: BorderSide(color: accent)),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MyApplicationsScreen())),
            icon: const Icon(Icons.assignment_outlined), label: const Text('Lamaran'),
          )),
        ]),
        const SizedBox(height: 20),
        _Section(title: 'Kontak', accent: accent, children: [
          _Tile(icon: Icons.phone_outlined, label: 'Telepon', value: user.phone.isEmpty ? '-' : user.phone, accent: accent),
          _Tile(icon: Icons.email_outlined, label: 'Email', value: user.email, accent: accent),
        ]),
        const SizedBox(height: 12),
        _Section(title: 'Profesional', accent: accent, children: [
          _Tile(icon: Icons.work_outline, label: 'Peran', value: user.role.isEmpty ? '-' : user.role, accent: accent),
          _Tile(icon: Icons.workspace_premium_outlined, label: 'Keahlian', value: user.skill.isEmpty ? '-' : user.skill, accent: accent),
          _Tile(icon: Icons.accessible_outlined, label: 'Disabilitas', value: user.disability.isEmpty ? '-' : user.disability, accent: accent),
        ]),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red, minimumSize: const Size.fromHeight(50),
              side: const BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
            },
            icon: const Icon(Icons.logout), label: const Text('Keluar'),
          ),
        ),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  final String title; final Color accent; final List<Widget> children;
  const _Section({required this.title, required this.accent, required this.children});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: accent)),
      const SizedBox(height: 8),
      Card(child: Column(children: children)),
    ],
  );
}

class _Tile extends StatelessWidget {
  final IconData icon; final String label; final String value; final Color accent;
  const _Tile({required this.icon, required this.label, required this.value, required this.accent});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: accent),
    title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    subtitle: Text(value, style: const TextStyle(fontSize: 15, color: Colors.black87)),
  );
}
