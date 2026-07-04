import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../providers/auth_provider.dart';
import '../services/application_service.dart';
import '../utils/format.dart';
import '../utils/theme.dart';
import '../widgets/network_avatar.dart';

class CompanyApplicantsScreen extends StatefulWidget {
  final String? initialFilter;
  const CompanyApplicantsScreen({super.key, this.initialFilter});
  @override
  State<CompanyApplicantsScreen> createState() => _CompanyApplicantsScreenState();
}

class _CompanyApplicantsScreenState extends State<CompanyApplicantsScreen> {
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
    final company = context.read<AuthProvider>().company;
    if (company == null) { setState(() => _loading = false); return; }
    final list = await _service.getForCompany(company.id);
    if (mounted) setState(() { _apps = list; _loading = false; });
  }

  Future<void> _scheduleInterview(ApplicationModel app) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context, initialDate: now.add(const Duration(days: 3)),
      firstDate: now, lastDate: now.add(const Duration(days: 180)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 10, minute: 0));
    if (time == null || !mounted) return;
    final when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    final noteC = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Catatan Interview'),
        content: TextField(controller: noteC, maxLines: 3, decoration: const InputDecoration(hintText: 'Contoh: Online via Zoom / Kantor lantai 3')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true) return;
    await _service.setInterview(app.id, when, noteC.text.trim());
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jadwal interview ${app.userName} disimpan: ${formatDateTime(when.toIso8601String())}')));
    }
  }

  Future<void> _accept(ApplicationModel app) async {
    await _service.updateStatus(app.id, AppStatus.accepted);
    await _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${app.userName} diterima.')));
    }
  }

  void _openDetail(ApplicationModel app) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _ApplicantDetail(
        app: app,
        onInterview: () => _scheduleInterview(app),
        onAccept: () => _accept(app),
      ),
    )).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.companyPrimary;
    final list = _filter == null ? _apps : _apps.where((a) => a.status == _filter).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Pelamar Masuk')),
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: [
            _FChip(label: 'Semua', active: _filter == null, onTap: () => setState(() => _filter = null), accent: accent),
            _FChip(label: 'Pelamar', active: _filter == AppStatus.processing, onTap: () => setState(() => _filter = AppStatus.processing), accent: accent),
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
                        Center(child: Text('Belum ada pelamar')),
                      ])
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: list.length,
                        itemBuilder: (_, i) => _AppCard(
                          app: list[i], accent: accent,
                          onTap: () => _openDetail(list[i]),
                          onInterview: () => _scheduleInterview(list[i]),
                          onAccept: () => _accept(list[i]),
                        ),
                      ),
          ),
        ),
      ]),
    );
  }
}

class _FChip extends StatelessWidget {
  final String label; final bool active; final VoidCallback onTap; final Color accent;
  const _FChip({required this.label, required this.active, required this.onTap, required this.accent});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      selected: active, onSelected: (_) => onTap(), label: Text(label),
      selectedColor: accent,
      labelStyle: TextStyle(color: active ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
    ),
  );
}

class _AppCard extends StatelessWidget {
  final ApplicationModel app;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onInterview;
  final VoidCallback onAccept;
  const _AppCard({required this.app, required this.accent, required this.onTap, required this.onInterview, required this.onAccept});

  Color get _statusColor {
    switch (app.status) {
      case AppStatus.interview: return const Color(0xFF6D28D9);
      case AppStatus.accepted: return AppColors.success;
      default: return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              NetworkAvatar(url: app.userAvatar, radius: 24, fallbackText: app.userName),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(app.userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(app.userSkill.isEmpty ? 'Tanpa keahlian' : app.userSkill,
                    style: TextStyle(color: accent, fontSize: 12, fontWeight: FontWeight.w500)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: _statusColor.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(AppStatus.label(app.status), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _statusColor)),
              ),
            ]),
            if (app.interviewAt.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Interview: ${formatDateTime(app.interviewAt)}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
            if (app.status != AppStatus.accepted) ...[
              const SizedBox(height: 12),
              Row(children: [
                if (app.status != AppStatus.accepted)
                  Expanded(child: OutlinedButton.icon(
                    onPressed: onInterview,
                    icon: const Icon(Icons.event_available, size: 18),
                    label: Text(app.status == AppStatus.interview ? 'Ubah Jadwal' : 'Undang Interview'),
                  )),
                const SizedBox(width: 10),
                Expanded(child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                  onPressed: onAccept,
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Terima'),
                )),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}

class _ApplicantDetail extends StatelessWidget {
  final ApplicationModel app;
  final VoidCallback onInterview;
  final VoidCallback onAccept;
  const _ApplicantDetail({required this.app, required this.onInterview, required this.onAccept});
  @override
  Widget build(BuildContext context) {
    final accent = AppColors.companyPrimary;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pelamar')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [accent, AppColors.companyPrimaryDark]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(children: [
            NetworkAvatar(url: app.userAvatar, radius: 32, fallbackText: app.userName),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(app.userName, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(app.userSkill.isEmpty ? '-' : app.userSkill, style: const TextStyle(color: Colors.white70)),
            ])),
          ]),
        ),
        const SizedBox(height: 18),
        Card(child: Column(children: [
          _Tile(icon: Icons.badge_outlined, label: 'Status', value: AppStatus.label(app.status)),
          _Tile(icon: Icons.email_outlined, label: 'Email', value: app.userEmail.isEmpty ? '-' : app.userEmail),
          _Tile(icon: Icons.phone_outlined, label: 'Telepon', value: app.userPhone.isEmpty ? '-' : app.userPhone),
          _Tile(icon: Icons.accessible_outlined, label: 'Disabilitas', value: app.userDisability.isEmpty ? '-' : app.userDisability),
          _Tile(icon: Icons.calendar_today_outlined, label: 'Tanggal Lamar', value: formatDateTime(app.createdAt)),
          if (app.interviewAt.isNotEmpty)
            _Tile(icon: Icons.event, label: 'Jadwal Interview', value: '${formatDateTime(app.interviewAt)}${app.interviewNote.isNotEmpty ? "\n${app.interviewNote}" : ""}'),
          _Tile(icon: Icons.attach_file, label: 'CV', value: app.cvName.isEmpty ? 'Tidak ada CV' : app.cvName),
        ])),
        const SizedBox(height: 16),
        if (app.biodata.isNotEmpty) ...[
          const Text('Ringkasan / Motivasi', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Text(app.biodata))),
          const SizedBox(height: 16),
        ],
        if (app.status != AppStatus.accepted) Row(children: [
          Expanded(child: OutlinedButton.icon(
            onPressed: onInterview, icon: const Icon(Icons.event_available),
            label: Text(app.status == AppStatus.interview ? 'Ubah Jadwal' : 'Undang Interview'),
          )),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            onPressed: onAccept, icon: const Icon(Icons.check), label: const Text('Terima'),
          )),
        ]),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon; final String label; final String value;
  const _Tile({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.companyPrimary),
    title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
    subtitle: Text(value, style: const TextStyle(fontSize: 15, color: Colors.black87)),
  );
}
