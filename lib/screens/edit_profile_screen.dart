import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameC, _phoneC, _skillC, _disabilityC, _avatarC;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user!;
    _nameC = TextEditingController(text: u.name);
    _phoneC = TextEditingController(text: u.phone);
    _skillC = TextEditingController(text: u.skill);
    _disabilityC = TextEditingController(text: u.disability);
    _avatarC = TextEditingController(text: u.avatar);
  }

  @override
  void dispose() {
    _nameC.dispose(); _phoneC.dispose(); _skillC.dispose();
    _disabilityC.dispose(); _avatarC.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final updated = auth.user!.copyWith(
      name: _nameC.text.trim(),
      phone: _phoneC.text.trim(),
      skill: _skillC.text.trim(),
      disability: _disabilityC.text.trim(),
      avatar: _avatarC.text.trim(),
    );
    final err = await auth.updateProfile(updated);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil diperbarui')));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextFormField(controller: _nameC, decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => v == null || v.isEmpty ? 'Masukkan nama' : null),
            const SizedBox(height: 16),
            TextFormField(controller: _avatarC, decoration: const InputDecoration(labelText: 'URL Foto Profil (opsional)', prefixIcon: Icon(Icons.image_outlined))),
            const SizedBox(height: 16),
            TextFormField(controller: _skillC, decoration: const InputDecoration(labelText: 'Keahlian', prefixIcon: Icon(Icons.workspace_premium_outlined))),
            const SizedBox(height: 16),
            TextFormField(controller: _disabilityC, decoration: const InputDecoration(labelText: 'Jenis Disabilitas', prefixIcon: Icon(Icons.accessible_outlined))),
            const SizedBox(height: 16),
            TextFormField(controller: _phoneC, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(Icons.phone_outlined))),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.userPrimary),
              onPressed: loading ? null : _save,
              child: loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Simpan Perubahan'),
            ),
          ]),
        ),
      ),
    );
  }
}
