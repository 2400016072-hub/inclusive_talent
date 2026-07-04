import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../utils/theme.dart';
import '../widgets/network_avatar.dart';
import 'talent_detail_screen.dart';

class TalentsScreen extends StatefulWidget {
  const TalentsScreen({super.key});

  @override
  State<TalentsScreen> createState() => _TalentsScreenState();
}

class _TalentsScreenState extends State<TalentsScreen> {
  final ApiService _api = ApiService();
  late Future<List<UserModel>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _api.getUsers();
  }

  Future<void> _refresh() async {
    setState(() => _future = _api.getUsers());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final isCompany = context.watch<AuthProvider>().isCompany;
    final accent =
        isCompany ? AppColors.companyPrimary : AppColors.userPrimary;
    return Scaffold(
      appBar: AppBar(title: const Text('Talenta Disabilitas')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<UserModel>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ListView(children: [
                const SizedBox(height: 120),
                Center(child: Text(snap.error.toString())),
                const SizedBox(height: 12),
                Center(
                    child: OutlinedButton(
                        onPressed: _refresh,
                        child: const Text('Coba Lagi'))),
              ]);
            }
            final all = snap.data ?? [];
            final list = all
                .where((u) =>
                    u.name.toLowerCase().contains(_query.toLowerCase()) ||
                    u.skill.toLowerCase().contains(_query.toLowerCase()))
                .toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari nama atau keahlian...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 12),
                ...list.map((u) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _TalentCard(user: u, accent: accent),
                    )),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: Text('Tidak ada hasil')),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TalentCard extends StatelessWidget {
  final UserModel user;
  final Color accent;
  const _TalentCard({required this.user, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => TalentDetailScreen(user: user)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              NetworkAvatar(
                  url: user.avatar, radius: 28, fallbackText: user.name),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(user.skill,
                        style: TextStyle(
                            color: accent, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _Chip(text: user.role, color: accent.withOpacity(0.10)),
                        if (user.disability.isNotEmpty)
                          _Chip(
                              text: user.disability,
                              color: const Color(0xFFFDF2F8)),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final Color color;
  const _Chip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: const TextStyle(fontSize: 12, color: Colors.black87)),
    );
  }
}
