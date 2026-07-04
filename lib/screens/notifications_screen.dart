import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/auth_provider.dart';
import '../services/application_service.dart';
import '../utils/format.dart';
import '../utils/theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ApplicationService _service = ApplicationService();
  List<ApplicationModel> _apps = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) { setState(() => _loading = false); return; }
    final list = await _service.getForUser(user.id);
    if (mounted) setState(() { _apps = list; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi Lamaran')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _apps.isEmpty
                ? ListView(children: const [
                    SizedBox(height: 120),
                    Icon(Icons.notifications_off_outlined, size: 56, color: Colors.black26),
                    SizedBox(height: 12),
                    Center(child: Text('Belum ada notifikasi lamaran', style: TextStyle(color: Colors.black54))),
                  ])
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _apps.length,
                    itemBuilder: (_, i) => _NotifCard(app: _apps[i]),
                  ),
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final ApplicationModel app;
  const _NotifCard({required this.app});

  ({Color color, IconData icon, String desc}) get _meta {
    switch (app.status) {
      case AppStatus.interview:
        return (color: const Color(0xFF2563EB), icon: Icons.event_available,
          desc: 'Anda diundang interview oleh ${app.companyName}.${app.interviewAt.isNotEmpty ? "\nJadwal: ${formatDateTime(app.interviewAt)}" : ""}${app.interviewNote.isNotEmpty ? "\n${app.interviewNote}" : ""}');
      case AppStatus.accepted:
        return (color: AppColors.success, icon: Icons.check_circle,
          desc: 'Selamat! Lamaran Anda di ${app.companyName} diterima.');
      default:
        return (color: AppColors.warning, icon: Icons.hourglass_bottom,
          desc: 'Lamaran Anda ke ${app.companyName} sedang diproses.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = _meta;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: m.color.withOpacity(0.12), shape: BoxShape.circle),
            child: Icon(m.icon, color: m.color)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(AppStatus.label(app.status), style: TextStyle(fontWeight: FontWeight.bold, color: m.color)),
            const SizedBox(height: 4),
            Text(m.desc, style: const TextStyle(fontSize: 13, color: Colors.black87)),
          ])),
        ]),
      ),
    );
  }
}
