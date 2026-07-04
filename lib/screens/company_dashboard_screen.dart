import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/auth_provider.dart';
import '../services/application_service.dart';
import '../utils/theme.dart';
import 'company_applicants_screen.dart';

class CompanyDashboardScreen extends StatefulWidget {
  const CompanyDashboardScreen({super.key});
  @override
  State<CompanyDashboardScreen> createState() => _CompanyDashboardScreenState();
}

class _CompanyDashboardScreenState extends State<CompanyDashboardScreen> {
  final ApplicationService _service = ApplicationService();
  List<ApplicationModel> _apps = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final company = context.read<AuthProvider>().company;
    if (company == null) { setState(() => _loading = false); return; }
    final list = await _service.getForCompany(company.id);
    if (mounted) setState(() { _apps = list; _loading = false; });
  }

  void _open(String? filter) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CompanyApplicantsScreen(initialFilter: filter),
    )).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final company = context.watch<AuthProvider>().company;
    final processing = _apps.where((a) => a.status == AppStatus.processing).length;
    final interview = _apps.where((a) => a.status == AppStatus.interview).length;
    final accepted = _apps.where((a) => a.status == AppStatus.accepted).length;
    final accent = AppColors.companyPrimary;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, AppColors.companyPrimaryDark],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28),
              ),
            ),
            child: Row(children: [
              const CircleAvatar(radius: 26, backgroundColor: Colors.white24, child: Icon(Icons.apartment, color: Colors.white)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Selamat datang,', style: TextStyle(color: Colors.white70)),
                Text(company?.companyName ?? 'Perusahaan', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ])),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Expanded(child: Text('Ringkasan Pelamar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                TextButton(onPressed: () => _open(null), child: const Text('Lihat semua')),
              ]),
              const SizedBox(height: 8),
              if (_loading) const Center(child: CircularProgressIndicator())
              else Row(children: [
                _StatCard(label: 'Pelamar', count: _apps.length, color: accent, icon: Icons.people, onTap: () => _open(null)),
                const SizedBox(width: 12),
                _StatCard(label: 'Interview', count: interview, color: const Color(0xFF6D28D9), icon: Icons.event_available, onTap: () => _open(AppStatus.interview)),
                const SizedBox(width: 12),
                _StatCard(label: 'Diterima', count: accepted, color: AppColors.success, icon: Icons.check_circle, onTap: () => _open(AppStatus.accepted)),
              ]),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.companySoft, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.hourglass_bottom, color: AppColors.companyPrimary),
                  const SizedBox(width: 12),
                  Expanded(child: Text('$processing lamaran baru menunggu ditinjau. Buka tab "Pelamar" untuk mengelola.',
                      style: const TextStyle(color: AppColors.companyPrimaryDark))),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  const _StatCard({required this.label, required this.count, required this.color, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.18)),
          ),
          child: Column(children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text('$count', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ]),
        ),
      ),
    );
  }
}
