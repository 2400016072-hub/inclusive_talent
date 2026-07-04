import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';
import 'login_screen.dart';

class CompanyProfileScreen extends StatelessWidget {
  const CompanyProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final company = context.watch<AuthProvider>().company;
    if (company == null) return const Scaffold(body: Center(child: Text('Belum masuk')));
    final accent = AppColors.companyPrimary;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Perusahaan')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [accent, AppColors.companyPrimaryDark]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(company.image, width: 72, height: 72, fit: BoxFit.cover,
                errorBuilder: (_,__,___) => Container(width: 72, height: 72, color: Colors.white24, child: const Icon(Icons.apartment, color: Colors.white))),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(company.companyName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(company.city, style: const TextStyle(color: Colors.white70)),
            ])),
          ]),
        ),
        const SizedBox(height: 20),
        Text('Informasi', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: accent)),
        const SizedBox(height: 8),
        Card(child: Column(children: [
          _Tile(icon: Icons.email_outlined, label: 'Email', value: company.email, accent: accent),
          _Tile(icon: Icons.phone_outlined, label: 'Telepon', value: company.phone, accent: accent),
          _Tile(icon: Icons.location_on_outlined, label: 'Alamat', value: '${company.address}, ${company.city}', accent: accent),
          _Tile(icon: Icons.description_outlined, label: 'Deskripsi', value: company.description.isEmpty ? '-' : company.description, accent: accent),
        ])),
        const SizedBox(height: 28),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red, minimumSize: const Size.fromHeight(50), side: const BorderSide(color: Colors.red),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
          onPressed: () async {
            await context.read<AuthProvider>().logout();
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
          },
          icon: const Icon(Icons.logout), label: const Text('Keluar'),
        )),
      ]),
    );
  }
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
