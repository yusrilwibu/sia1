import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/database_service.dart';
import '../../auth/providers/auth_provider.dart';

class UjianSusulanPage extends StatefulWidget {
  const UjianSusulanPage({super.key});
  @override
  State<UjianSusulanPage> createState() => _UjianSusulanPageState();
}

class _UjianSusulanPageState extends State<UjianSusulanPage> {
  List<Map<String, dynamic>> _list = [];
  List<Map<String, dynamic>> _mahasiswa = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = DatabaseService();
    final list = await db.getUjianSusulan();
    final mhs = await db.getUsersByRole('mahasiswa');
    if (mounted) setState(() { _list = list; _mahasiswa = mhs; _loading = false; });
  }

  String _namaMhs(String? id) {
    if (id == null) return '-';
    try { return _mahasiswa.firstWhere((m) => m['id'] == id)['nama'] as String; } catch (_) { return id; }
  }

  Future<void> _updateStatus(Map<String, dynamic> item, String status) async {
    item['status'] = status;
    item['admin_id'] = context.read<AuthProvider>().userData?['id'];
    item['reviewed_at'] = DateTime.now().toIso8601String();
    await DatabaseService().saveUjianSusulan(item);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final pending = _list.where((u) => u['status'] == 'pending').toList();
    final others = _list.where((u) => u['status'] != 'pending').toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Persetujuan Ujian Susulan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Tinjau dan setujui/tolak pengajuan ujian susulan dari mahasiswa.', style: TextStyle(color: Color(0xFF666666))),
        const SizedBox(height: 16),
        if (pending.isEmpty && others.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Belum ada pengajuan ujian susulan.')))
        else ...[
          if (pending.isNotEmpty) ...[
            const Text('Menunggu Persetujuan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...pending.map((u) => _card(u, showActions: true)),
            const SizedBox(height: 20),
          ],
          if (others.isNotEmpty) ...[
            const Text('Riwayat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...others.map((u) => _card(u)),
          ],
        ],
      ]),
    );
  }

  Widget _card(Map<String, dynamic> u, {bool showActions = false}) {
    final status = u['status'] as String? ?? 'pending';
    final color = status == 'approved' ? const Color(0xFF2E7D32) : status == 'rejected' ? const Color(0xFFE53935) : const Color(0xFFFF8F00);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(_namaMhs(u['mahasiswa_id'] as String?), style: const TextStyle(fontWeight: FontWeight.bold))),
            Chip(label: Text(status.toUpperCase(), style: const TextStyle(fontSize: 10)), backgroundColor: color.withOpacity(0.15)),
          ]),
          Text('Mata Kuliah: ${u['mata_kuliah']}', style: const TextStyle(fontSize: 13)),
          Text('Alasan: ${u['alasan']}', style: const TextStyle(fontSize: 12, color: Color(0xFF666666))),
          if (showActions) ...[
            const SizedBox(height: 12),
            Row(children: [
              ElevatedButton(onPressed: () => _updateStatus(u, 'approved'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)), child: const Text('Setujui')),
              const SizedBox(width: 8),
              OutlinedButton(onPressed: () => _updateStatus(u, 'rejected'), child: const Text('Tolak')),
            ]),
          ],
        ]),
      ),
    );
  }
}
