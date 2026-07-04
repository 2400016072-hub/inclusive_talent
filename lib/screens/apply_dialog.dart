import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/application.dart';
import '../models/company.dart';
import '../providers/auth_provider.dart';
import '../services/application_service.dart';
import '../utils/theme.dart';

class ApplyDialog extends StatefulWidget {
  final CompanyModel company;
  const ApplyDialog({super.key, required this.company});

  @override
  State<ApplyDialog> createState() => _ApplyDialogState();
}

class _ApplyDialogState extends State<ApplyDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameC;
  late TextEditingController _emailC;
  late TextEditingController _phoneC;
  late TextEditingController _skillC;
  late TextEditingController _disabilityC;
  late TextEditingController _bioC;
  String? _cvName;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user!;
    _nameC = TextEditingController(text: u.name);
    _emailC = TextEditingController(text: u.email);
    _phoneC = TextEditingController(text: u.phone);
    _skillC = TextEditingController(text: u.skill);
    _disabilityC = TextEditingController(text: u.disability);
    _bioC = TextEditingController();
  }

  @override
  void dispose() {
    _nameC.dispose(); _emailC.dispose(); _phoneC.dispose();
    _skillC.dispose(); _disabilityC.dispose(); _bioC.dispose();
    super.dispose();
  }

  Future<void> _pickCv() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx'],
        withData: false,
      );
      if (res != null && res.files.isNotEmpty) {
        setState(() => _cvName = res.files.first.name);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memilih file')));
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final user = context.read<AuthProvider>().user!;
    await ApplicationService().apply(ApplicationModel(
      id: '',
      userId: user.id,
      userName: _nameC.text.trim(),
      userAvatar: user.avatar,
      userSkill: _skillC.text.trim(),
      userEmail: _emailC.text.trim(),
      userPhone: _phoneC.text.trim(),
      userDisability: _disabilityC.text.trim(),
      companyId: widget.company.id,
      companyName: widget.company.companyName,
      companyImage: widget.company.image,
      status: AppStatus.processing,
      createdAt: '',
      biodata: _bioC.text.trim(),
      cvName: _cvName ?? '',
    ));
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final accent = AppColors.userPrimary;
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Icon(Icons.send_outlined, color: accent),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Lamar ke ${widget.company.companyName}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                ]),
                const SizedBox(height: 4),
                const Text('Lengkapi biodata Anda dan unggah CV.',
                    style: TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 16),
                TextFormField(controller: _nameC, decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline)),
                  validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null),
                const SizedBox(height: 12),
                TextFormField(controller: _emailC, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined))),
                const SizedBox(height: 12),
                TextFormField(controller: _phoneC, decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(Icons.phone_outlined))),
                const SizedBox(height: 12),
                TextFormField(controller: _skillC, decoration: const InputDecoration(labelText: 'Keahlian', prefixIcon: Icon(Icons.workspace_premium_outlined))),
                const SizedBox(height: 12),
                TextFormField(controller: _disabilityC, decoration: const InputDecoration(labelText: 'Jenis Disabilitas', prefixIcon: Icon(Icons.accessible_outlined))),
                const SizedBox(height: 12),
                TextFormField(controller: _bioC, maxLines: 3, decoration: const InputDecoration(labelText: 'Ringkasan / Motivasi', alignLabelWithHint: true)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.userSoft, borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Icon(Icons.attach_file, color: accent),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_cvName ?? 'Belum ada file CV', style: const TextStyle(fontSize: 13))),
                    TextButton(onPressed: _pickCv, child: const Text('Pilih CV')),
                  ]),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: const Text('Batal'))),
                  const SizedBox(width: 12),
                  Expanded(child: ElevatedButton.icon(
                    onPressed: _busy ? null : _submit,
                    icon: const Icon(Icons.send),
                    label: Text(_busy ? 'Mengirim...' : 'Kirim Lamaran'),
                  )),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
