import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../models/company.dart';
import '../providers/auth_provider.dart';
import 'home_shell.dart';
import 'company_home_shell.dart';

class RegisterScreen extends StatefulWidget {
  final bool asCompany;
  const RegisterScreen({super.key, this.asCompany = false});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late bool _asCompany;

  // Common
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();
  final _phoneC = TextEditingController();
  bool _obscure = true;

  // User
  final _nameC = TextEditingController();
  final _skillC = TextEditingController();
  final _disabilityC = TextEditingController();
  String _role = 'Job Seeker';
  final _roles = const ['Job Seeker', 'Officer', 'Specialist'];

  // Company
  final _companyNameC = TextEditingController();
  final _cityC = TextEditingController();
  final _addressC = TextEditingController();
  final _descC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _asCompany = widget.asCompany;
  }

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    _phoneC.dispose();
    _nameC.dispose();
    _skillC.dispose();
    _disabilityC.dispose();
    _companyNameC.dispose();
    _cityC.dispose();
    _addressC.dispose();
    _descC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    String? err;
    if (_asCompany) {
      final company = CompanyModel(
        id: '',
        companyName: _companyNameC.text.trim(),
        email: _emailC.text.trim(),
        password: _passC.text,
        phone: _phoneC.text.trim(),
        address: _addressC.text.trim(),
        city: _cityC.text.trim(),
        description: _descC.text.trim(),
        image:
            'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_companyNameC.text.trim())}&background=7C3AED&color=fff',
        createdAt: '',
      );
      err = await auth.registerCompany(company);
    } else {
      final user = UserModel(
        id: '',
        name: _nameC.text.trim(),
        email: _emailC.text.trim(),
        password: _passC.text,
        avatar:
            'https://ui-avatars.com/api/?name=${Uri.encodeComponent(_nameC.text.trim())}&background=2563EB&color=fff',
        role: _role,
        skill: _skillC.text.trim(),
        phone: _phoneC.text.trim(),
        disability: _disabilityC.text.trim(),
        createdAt: '',
      );
      err = await auth.register(user);
    }
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pendaftaran berhasil!')));
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (_) =>
                _asCompany ? const CompanyHomeShell() : const HomeShell()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;
    final accent =
        _asCompany ? const Color(0xFF1D4ED8) : const Color(0xFF6D28D9);
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RoleToggle(
                  asCompany: _asCompany,
                  onChanged: (v) => setState(() => _asCompany = v),
                ),
                const SizedBox(height: 20),
                if (_asCompany) ..._companyFields() else ..._userFields(),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailC,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Masukkan email' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneC,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Telepon',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Masukkan telepon' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passC,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => v == null || v.length < 4
                      ? 'Minimal 4 karakter'
                      : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: accent),
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Text('Daftar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _userFields() {
    return [
      TextFormField(
        controller: _nameC,
        decoration: const InputDecoration(
          labelText: 'Nama Lengkap',
          prefixIcon: Icon(Icons.person_outline),
        ),
        validator: (v) => v == null || v.isEmpty ? 'Masukkan nama' : null,
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(
        value: _role,
        decoration: const InputDecoration(
          labelText: 'Peran',
          prefixIcon: Icon(Icons.badge_outlined),
        ),
        items: _roles
            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
            .toList(),
        onChanged: (v) => setState(() => _role = v ?? _role),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _skillC,
        decoration: const InputDecoration(
          labelText: 'Keahlian',
          prefixIcon: Icon(Icons.workspace_premium_outlined),
        ),
        validator: (v) =>
            v == null || v.isEmpty ? 'Masukkan keahlian' : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _disabilityC,
        decoration: const InputDecoration(
          labelText: 'Disabilitas (opsional)',
          prefixIcon: Icon(Icons.accessible_outlined),
        ),
      ),
    ];
  }

  List<Widget> _companyFields() {
    return [
      TextFormField(
        controller: _companyNameC,
        decoration: const InputDecoration(
          labelText: 'Nama Perusahaan',
          prefixIcon: Icon(Icons.apartment),
        ),
        validator: (v) =>
            v == null || v.isEmpty ? 'Masukkan nama perusahaan' : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _cityC,
        decoration: const InputDecoration(
          labelText: 'Kota',
          prefixIcon: Icon(Icons.location_city_outlined),
        ),
        validator: (v) => v == null || v.isEmpty ? 'Masukkan kota' : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _addressC,
        decoration: const InputDecoration(
          labelText: 'Alamat',
          prefixIcon: Icon(Icons.location_on_outlined),
        ),
        validator: (v) => v == null || v.isEmpty ? 'Masukkan alamat' : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _descC,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Deskripsi Perusahaan',
          prefixIcon: Icon(Icons.description_outlined),
        ),
        validator: (v) =>
            v == null || v.isEmpty ? 'Masukkan deskripsi' : null,
      ),
    ];
  }
}

class _RoleToggle extends StatelessWidget {
  final bool asCompany;
  final ValueChanged<bool> onChanged;
  const _RoleToggle({required this.asCompany, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _seg('Pencari Kerja', Icons.person, !asCompany,
              () => onChanged(false), const Color(0xFF6D28D9)),
          _seg('Perusahaan', Icons.apartment, asCompany,
              () => onChanged(true), const Color(0xFF1D4ED8)),
        ],
      ),
    );
  }

  Widget _seg(String label, IconData icon, bool active, VoidCallback onTap,
      Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 6,
                        offset: const Offset(0, 2))
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: active ? color : Colors.black45),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? color : Colors.black45)),
            ],
          ),
        ),
      ),
    );
  }
}
