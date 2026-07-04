import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/company.dart';
import '../providers/auth_provider.dart';
import '../services/application_service.dart';
import '../utils/theme.dart';
import 'apply_dialog.dart';

class CompanyDetailScreen extends StatefulWidget {
  final CompanyModel company;
  const CompanyDetailScreen({super.key, required this.company});

  @override
  State<CompanyDetailScreen> createState() => _CompanyDetailScreenState();
}

class _CompanyDetailScreenState extends State<CompanyDetailScreen> {
  final ApplicationService _service = ApplicationService();
  bool _applied = false;
  bool _busy = false;

  CompanyModel get company => widget.company;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final applied = await _service.hasApplied(user.id, company.id);
    if (mounted) setState(() => _applied = applied);
  }

  Future<void> _apply() async {
    final auth = context.read<AuthProvider>();
    if (auth.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masuk sebagai pencari kerja untuk melamar.')));
      return;
    }
    setState(() => _busy = true);
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ApplyDialog(company: company),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok == true) {
      setState(() => _applied = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lamaran berhasil dikirim! Cek tab Lamaran Saya.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Perusahaan')),
      body: ListView(
        children: [
          Image.network(company.image, height: 200, width: double.infinity, fit: BoxFit.cover,
            errorBuilder: (_,__,___) => Container(height: 200, color: const Color(0xFFE2E8F0), child: const Icon(Icons.business, size: 64)),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(company.companyName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 18, color: Colors.black54),
                  const SizedBox(width: 4),
                  Expanded(child: Text('${company.city}, ${company.address}', style: const TextStyle(color: Colors.black54))),
                ]),
                const SizedBox(height: 20),
                const Text('Tentang Perusahaan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(company.description, style: const TextStyle(color: Colors.black87, height: 1.5)),
                const SizedBox(height: 20),
                const Text('Kontak', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _InfoTile(icon: Icons.email_outlined, text: company.email),
                _InfoTile(icon: Icons.phone_outlined, text: company.phone),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.userPrimary),
                    onPressed: (_applied || _busy) ? null : _apply,
                    icon: Icon(_applied ? Icons.check : Icons.send),
                    label: Text(_busy ? 'Mengirim...' : _applied ? 'Sudah Dilamar' : 'Lamar Sekarang'),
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

class _InfoTile extends StatelessWidget {
  final IconData icon; final String text;
  const _InfoTile({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [Icon(icon, size: 18, color: Colors.black54), const SizedBox(width: 10), Expanded(child: Text(text))]),
  );
}
