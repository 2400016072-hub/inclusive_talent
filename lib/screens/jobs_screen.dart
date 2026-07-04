import 'package:flutter/material.dart';
import '../models/company.dart';
import '../services/api_service.dart';
import 'company_detail_screen.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final ApiService _api = ApiService();
  late Future<List<CompanyModel>> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _api.getCompanies();
  }

  Future<void> _refresh() async {
    setState(() => _future = _api.getCompanies());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lowongan Inklusif')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<CompanyModel>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return _ErrorView(
                  message: snap.error.toString(), onRetry: _refresh);
            }
            final all = snap.data ?? [];
            final list = all
                .where((c) =>
                    c.companyName
                        .toLowerCase()
                        .contains(_query.toLowerCase()) ||
                    c.city.toLowerCase().contains(_query.toLowerCase()))
                .toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari perusahaan atau kota...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 8),
                Text('${list.length} perusahaan tersedia',
                    style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: Text('Tidak ada hasil')),
                  ),
                ...list.map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CompanyCard(company: c),
                    )),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompanyCard extends StatelessWidget {
  final CompanyModel company;
  const _CompanyCard({required this.company});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => CompanyDetailScreen(company: company)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  company.image,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 64,
                    height: 64,
                    color: const Color(0xFFE2E8F0),
                    child: const Icon(Icons.business,
                        color: Color(0xFF64748B)),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(company.companyName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 15, color: Colors.black45),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text('${company.city}, ${company.address}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.black54)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(company.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, color: Colors.black45)),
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

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 120),
        const Icon(Icons.cloud_off, size: 48, color: Colors.black26),
        const SizedBox(height: 12),
        Center(
            child: Text(message, textAlign: TextAlign.center)),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton(
              onPressed: onRetry, child: const Text('Coba Lagi')),
        ),
      ],
    );
  }
}
