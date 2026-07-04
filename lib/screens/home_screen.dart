import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/company.dart';
import '../models/application.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../services/application_service.dart';
import '../utils/theme.dart';
import '../widgets/network_avatar.dart';
import 'company_detail_screen.dart';
import 'my_applications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _api = ApiService();
  final ApplicationService _appService = ApplicationService();
  late Future<List<CompanyModel>> _companies;
  List<ApplicationModel> _apps = [];

  @override
  void initState() {
    super.initState();
    _companies = _api.getCompanies();
    _loadApps();
  }

  Future<void> _loadApps() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final list = await _appService.getForUser(user.id);
    if (mounted) setState(() => _apps = list);
  }

  Future<void> _refresh() async {
    setState(() => _companies = _api.getCompanies());
    await _loadApps();
    await _companies;
  }

  void _openApps(String? filter) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MyApplicationsScreen(initialFilter: filter),
    )).then((_) => _loadApps());
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final processing = _apps.where((a) => a.status == AppStatus.processing).length;
    final interview = _apps.where((a) => a.status == AppStatus.interview).length;
    final accepted = _apps.where((a) => a.status == AppStatus.accepted).length;
    final accent = AppColors.userPrimary;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, AppColors.userPrimaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(children: [
                NetworkAvatar(url: user?.avatar ?? '', radius: 26, fallbackText: user?.name ?? 'U'),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Halo,', style: TextStyle(color: Colors.white70)),
                    Text(user?.name ?? 'Pengguna', maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ]),
                ),
                const Icon(Icons.diversity_3, color: Colors.white70),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Expanded(child: Text('Ringkasan Lamaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                    TextButton(onPressed: () => _openApps(null), child: const Text('Lihat semua')),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    _StatCard(label: 'Diproses', count: processing, color: AppColors.warning, icon: Icons.hourglass_bottom, onTap: () => _openApps(AppStatus.processing)),
                    const SizedBox(width: 12),
                    _StatCard(label: 'Interview', count: interview, color: const Color(0xFF2563EB), icon: Icons.event_available, onTap: () => _openApps(AppStatus.interview)),
                    const SizedBox(width: 12),
                    _StatCard(label: 'Diterima', count: accepted, color: AppColors.success, icon: Icons.check_circle, onTap: () => _openApps(AppStatus.accepted)),
                  ]),
                  const SizedBox(height: 24),
                  const Text('Rekomendasi Perusahaan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  FutureBuilder<List<CompanyModel>>(
                    future: _companies,
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Padding(padding: EdgeInsets.only(top: 40), child: Center(child: CircularProgressIndicator()));
                      }
                      if (snap.hasError) return Text(snap.error.toString());
                      final list = (snap.data ?? []).take(5).toList();
                      return Column(children: list.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _MiniCompanyCard(company: c),
                      )).toList());
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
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

class _MiniCompanyCard extends StatelessWidget {
  final CompanyModel company;
  const _MiniCompanyCard({required this.company});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(company.image, width: 48, height: 48, fit: BoxFit.cover,
            errorBuilder: (_,__,___) => Container(width: 48, height: 48, color: const Color(0xFFE2E8F0), child: const Icon(Icons.business, color: Color(0xFF64748B))),
          ),
        ),
        title: Text(company.companyName, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(company.city, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CompanyDetailScreen(company: company)),
        ),
      ),
    );
  }
}
