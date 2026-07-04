import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/auth_provider.dart';
import '../services/application_service.dart';
import '../utils/format.dart';
import '../utils/theme.dart';

class MyApplicationsScreen extends StatefulWidget {
  final String? initialFilter; // null = semua
  const MyApplicationsScreen({super.key, this.initialFilter});

  @override
  State<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends State<MyApplicationsScreen> {
  final _service = ApplicationService();
  List<ApplicationModel> _apps = [];
  bool _loading = true;
  String? _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _load();
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final list = await _service.getForUser(user.id);
    if (mounted) setState(() { _apps = list; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.userPrimary;
    final list = _filter == null
        ? _apps
        : _apps.where((a) => a.status == _filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Lamaran Saya')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              _FChip(label: 'Semua', active: _filter == null, onTap: () => setState(() => _filter = null), accent: accent),
              _FChip(label: 'Diproses', active: _filter == AppStatus.processing, onTap: () => setState(() => _filter = AppStatus.processing), accent: accent),
              _FChip(label: 'Interview', active: _filter == AppStatus.interview, onTap: () => setState(() => _filter = AppStatus.interview), accent: accent),
              _FChip(label: 'Diterima', active: _filter == AppStatus.accepted, onTap: () => setState(() => _filter = AppStatus.accepted), accent: accent),
            ]),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : list.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 120),
                          Icon(Icons.inbox_outlined, size: 56, color: Colors.black26),
                          SizedBox(height: 12),
                          Center(child: Text('Belum ada lamaran')),
                        ])
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: list.length,
                          itemBuilder: (_, i) => _AppCard(app: list[i], accent: accent),
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Color accent;
  const _FChip({required this.label, required this.active, required this.onTap, required this.accent});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: active,
        onSelected: (_) => onTap(),
        label: Text(label),
        selectedColor: accent,
        labelStyle: TextStyle(color: active ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  final ApplicationModel app;
  final Color accent;
  const _AppCard({required this.app, required this.accent});

  Color get _color {
    switch (app.status) {
      case AppStatus.interview: return const Color(0xFF2563EB);
      case AppStatus.accepted: return AppColors.success;
      default: return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(app.companyImage, width: 44, height: 44, fit: BoxFit.cover,
                  errorBuilder: (_,__,___) => Container(width:44,height:44,color: const Color(0xFFE2E8F0), child: const Icon(Icons.business)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.companyName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Dilamar: ${formatDate(app.createdAt)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              )),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: _color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(AppStatus.label(app.status), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _color)),
              ),
            ]),
            if (app.status == AppStatus.interview && app.interviewAt.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  const Icon(Icons.event, size: 18, color: Color(0xFF2563EB)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Jadwal Interview: ${formatDateTime(app.interviewAt)}${app.interviewNote.isNotEmpty ? "\n${app.interviewNote}" : ""}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF1E3A8A)))),
                ]),
              ),
            ],
            if (app.cvName.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.attach_file, size: 16, color: Colors.black45),
                const SizedBox(width: 6),
                Expanded(child: Text('CV: ${app.cvName}', style: const TextStyle(fontSize: 12, color: Colors.black54))),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}
