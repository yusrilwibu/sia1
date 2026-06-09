import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';

class KhsScreen extends StatefulWidget {
  final VoidCallback? onGoToKrs;
  const KhsScreen({super.key, this.onGoToKrs});
  @override
  State<KhsScreen> createState() => _KhsScreenState();
}

class _KhsScreenState extends State<KhsScreen> {
  Map<String, List<Map<String, dynamic>>> _grouped = {};
  bool _canView = false;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = DatabaseService();
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final canView = await db.canViewKhs(mhsId);
    Map<String, List<Map<String, dynamic>>> grouped = {};
    if (canView) grouped = await db.getNilaiGroupedByMahasiswa(mhsId);
    if (mounted) setState(() { _canView = canView; _grouped = grouped; _loading = false; });
  }

  List<Map<String, dynamic>> get _allNilai => _grouped.values.expand((e) => e).toList();

  double get _ipk {
    if (_allNilai.isEmpty) return 0;
    double total = 0;
    int sks = 0;
    for (final n in _allNilai) {
      final s = (n['sks'] as int?) ?? 0;
      total += ((n['bobot'] as num?) ?? 0) * s;
      sks += s;
    }
    return sks > 0 ? total / sks : 0;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (!_canView) {
      return Scaffold(
        backgroundColor: const Color(0xFFF2F2F2),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.lock_outline, size: 64, color: Color(0xFFFF8F00)),
              const SizedBox(height: 16),
              const Text('KHS Terkunci', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              const Text(
                'Kartu Hasil Studi (KHS) akan tampil setelah Anda mengisi KRS dan disetujui oleh Prodi.\n\nNilai akhir dari dosen akan muncul di sini setelah KRS disetujui.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF666666), fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 20),
              if (widget.onGoToKrs != null)
                FilledButton.icon(
                  onPressed: widget.onGoToKrs,
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Isi KRS Sekarang'),
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1565C0)),
                )
              else
                const Text('Buka menu KRS di sidebar untuk mengajukan mata kuliah.', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Kartu Hasil Studi (KHS)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
              IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
            ]),
            const Text('Hasil akhir dari dosen — Semester Ganjil & Genap', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
            const SizedBox(height: 16),
            Container(
              width: double.infinity, padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF0D47A1)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(children: [
                const Icon(Icons.school, color: Colors.white, size: 40),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Indeks Prestasi Kumulatif', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text(_ipk.toStringAsFixed(2), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                  Text('${_allNilai.length} mata kuliah • ${_allNilai.fold(0, (s, n) => s + ((n['sks'] as int?) ?? 0))} SKS',
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
              ]),
            ),
            const SizedBox(height: 20),
            if (_grouped.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Belum ada nilai dari dosen.')))
            else
              ..._grouped.entries.map((entry) => _buildSemesterSection(entry.key, entry.value)),
            const SizedBox(height: 24),
            _UjianSusulanSection(onReload: _load),
          ]),
        ),
      ),
    );
  }

  Widget _buildSemesterSection(String label, List<Map<String, dynamic>> items) {
    double ips = 0;
    int sks = 0;
    for (final n in items) {
      final s = (n['sks'] as int?) ?? 0;
      ips += ((n['bobot'] as num?) ?? 0) * s;
      sks += s;
    }
    final ipsVal = sks > 0 ? ips / sks : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: label.contains('Genap') ? const Color(0xFFE8F5E9) : const Color(0xFFE3F2FD),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: label.contains('Genap') ? const Color(0xFF81C784) : const Color(0xFF90CAF9)),
          ),
          child: Row(children: [
            Icon(label.contains('Genap') ? Icons.wb_sunny_outlined : Icons.ac_unit_outlined,
                size: 18, color: label.contains('Genap') ? const Color(0xFF2E7D32) : const Color(0xFF1565C0)),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
            Text('IPS: ${ipsVal.toStringAsFixed(2)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                color: label.contains('Genap') ? const Color(0xFF2E7D32) : const Color(0xFF1565C0))),
          ]),
        ),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)), border: Border.all(color: const Color(0xFFDDDDDD))),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(color: Color(0xFFF5F5F5)),
              child: const Row(children: [
                Expanded(flex: 1, child: Text('Kode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                Expanded(flex: 3, child: Text('Mata Kuliah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                Expanded(child: Text('SKS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center)),
                Expanded(child: Text('Nilai', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center)),
                Expanded(child: Text('Bobot', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11), textAlign: TextAlign.center)),
              ]),
            ),
            ...items.map((n) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
              child: Row(children: [
                Expanded(flex: 1, child: Text(n['kode'] as String? ?? '', style: const TextStyle(fontSize: 11))),
                Expanded(flex: 3, child: Text(n['mata_kuliah'] as String? ?? '', style: const TextStyle(fontSize: 11))),
                Expanded(child: Text('${n['sks']}', style: const TextStyle(fontSize: 11), textAlign: TextAlign.center)),
                Expanded(child: Text(n['nilai'] as String? ?? '-', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)), textAlign: TextAlign.center)),
                Expanded(child: Text('${n['bobot']}', style: const TextStyle(fontSize: 11), textAlign: TextAlign.center)),
              ]),
            )),
          ]),
        ),
      ]),
    );
  }
}

class _UjianSusulanSection extends StatefulWidget {
  final VoidCallback onReload;
  const _UjianSusulanSection({required this.onReload});

  @override
  State<_UjianSusulanSection> createState() => _UjianSusulanSectionState();
}

class _UjianSusulanSectionState extends State<_UjianSusulanSection> {
  List<Map<String, dynamic>> _list = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final all = await DatabaseService().getUjianSusulan();
    if (mounted) setState(() => _list = all.where((u) => u['mahasiswa_id'] == mhsId).toList());
  }

  Future<void> _ajukan() async {
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final mkCtrl = TextEditingController();
    final alasanCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajukan Ujian Susulan'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: mkCtrl, decoration: const InputDecoration(labelText: 'Mata Kuliah', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: alasanCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Alasan', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (mkCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Ajukan'),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      await DatabaseService().saveUjianSusulan({
        'id': DatabaseService().generateId('us'),
        'mahasiswa_id': mhsId,
        'mata_kuliah': mkCtrl.text.trim(),
        'alasan': alasanCtrl.text.trim(),
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });
      mkCtrl.dispose();
      alasanCtrl.dispose();
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Pengajuan ujian susulan berhasil dikirim'),
          backgroundColor: Color(0xFF2E7D32),
        ));
      }
    } else {
      mkCtrl.dispose();
      alasanCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: Text('Ujian Susulan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
        TextButton.icon(onPressed: _ajukan, icon: const Icon(Icons.add, size: 16), label: const Text('Ajukan')),
      ]),
      if (_list.isEmpty)
        const Text('Belum ada pengajuan ujian susulan.', style: TextStyle(color: Color(0xFF888888), fontSize: 12))
      else
        ..._list.map((u) => Card(
          margin: const EdgeInsets.only(bottom: 6),
          child: ListTile(
            dense: true,
            title: Text(u['mata_kuliah'] as String? ?? '', style: const TextStyle(fontSize: 13)),
            subtitle: Text(u['alasan'] as String? ?? '', style: const TextStyle(fontSize: 11)),
            trailing: Chip(label: Text((u['status'] as String? ?? 'pending').toUpperCase(), style: const TextStyle(fontSize: 9))),
          ),
        )),
    ]);
  }
}
