import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import '../widgets/network_avatar.dart';

class TalentDetailScreen extends StatelessWidget {
  final UserModel user;
  const TalentDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final isCompany = context.watch<AuthProvider>().isCompany;
    final accent =
        isCompany ? AppColors.companyPrimary : AppColors.userPrimary;
    final soft =
        isCompany ? AppColors.companySoft : AppColors.userSoft;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Kandidat')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, accent.withOpacity(0.75)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                NetworkAvatar(
                    url: user.avatar, radius: 36, fallbackText: user.name),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(user.skill,
                          style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _Section(title: 'Informasi Kontak', accent: accent, children: [
            _Tile(icon: Icons.email_outlined, label: 'Email', value: user.email, accent: accent),
            _Tile(icon: Icons.phone_outlined, label: 'Telepon', value: user.phone.isEmpty ? '-' : user.phone, accent: accent),
          ]),
          const SizedBox(height: 16),
          _Section(title: 'Profesional', accent: accent, children: [
            _Tile(icon: Icons.work_outline, label: 'Peran', value: user.role.isEmpty ? '-' : user.role, accent: accent),
            _Tile(icon: Icons.workspace_premium_outlined, label: 'Keahlian', value: user.skill.isEmpty ? '-' : user.skill, accent: accent),
            _Tile(icon: Icons.accessible_outlined, label: 'Disabilitas', value: user.disability.isEmpty ? '-' : user.disability, accent: accent),
          ]),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.verified_outlined, color: accent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isCompany
                        ? 'Anda dapat mengundang kandidat ini melalui tab Pelamar.'
                        : 'Profil kandidat inklusif dari komunitas kami.',
                    style: TextStyle(color: accent.withOpacity(0.9)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Color accent;
  final List<Widget> children;
  const _Section({required this.title, required this.accent, required this.children});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700, color: accent)),
        const SizedBox(height: 8),
        Card(child: Column(children: children)),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  const _Tile({required this.icon, required this.label, required this.value, required this.accent});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: accent),
      title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      subtitle: Text(value, style: const TextStyle(fontSize: 15, color: Colors.black87)),
    );
  }
}
