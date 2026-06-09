import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';
import 'krs_print_service.dart';

class KrsScreen extends StatefulWidget {
  const KrsScreen({super.key});
  @override
  State<KrsScreen> createState() => _KrsScreenState();
}

class _KrsScreenState extends State<KrsScreen> {
  static const _minMk = 6;

  List<Map<String, dynamic>> _krs = [];
  List<Map<String, dynamic>> _kelas = [];
  Map<String, dynamic>? _taAktif;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = DatabaseService();
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final krs = await db.getKrsByMahasiswa(mhsId);
    final kelas = await db.getKelasByMahasiswa(mhsId);
    final ta = await db.getTahunAkademikAktif();
    if (mounted) setState(() { _krs = krs; _kelas = kelas; _taAktif = ta; _loading = false; });
  }

  List<Map<String, dynamic>> get _taKrs {
    final taId = _taAktif?['id'] ?? '';
    return _krs.where((k) => k['tahun_akademik_id'] == taId).toList();
  }

  Future<void> _tambahKrs(Map<String, dynamic> mk, Map<String, dynamic> kelas) async {
    final auth = context.read<AuthProvider>();
    final ok = await DatabaseService().saveKrs({
      'id': DatabaseService().generateId('krs'),
      'mahasiswa_id': auth.userData?['id'],
      'kelas_id': kelas['id'],
      'kode_mk': mk['kode'],
      'nama_mk': mk['nama'],
      'sks': mk['sks'],
      'dosen_id': kelas['dosen_id'],
      'tahun_akademik_id': _taAktif?['id'] ?? '',
      'status': 'draft',
      'created_at': DateTime.now().toIso8601String(),
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok ? '${mk['nama']} ditambahkan ke KRS' : 'Mata kuliah sudah terdaftar'),
      backgroundColor: ok ? const Color(0xFF2E7D32) : Colors.red,
    ));
    if (ok) _load();
  }

  Future<void> _ajukanProdi() async {
    final draft = _taKrs.where((k) => k['status'] == 'draft' || k['status'] == null).length;
    if (draft < _minMk) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Minimal $_minMk mata kuliah untuk diajukan. Saat ini: $draft'),
        backgroundColor: Colors.orange,
      ));
      return;
    }
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    await DatabaseService().submitKrsToProdi(mhsId);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('KRS berhasil diajukan ke Prodi. Menunggu persetujuan.'),
      backgroundColor: Color(0xFF2E7D32),
    ));
    _load();
  }

  Future<void> _cetakKrs() async {
    final approved = _taKrs.where((k) => k['status'] == 'disetujui').toList();
    if (approved.length < _minMk) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Minimal $_minMk MK disetujui prodi. Saat ini: ${approved.length}'),
        backgroundColor: Colors.orange,
      ));
      return;
    }
    final auth = context.read<AuthProvider>();
    final user = auth.userData!;
    final dosenMap = <String, String>{};
    for (final k in approved) {
      final d = await DatabaseService().getUserById(k['dosen_id'] as String? ?? '');
      dosenMap[k['kode_mk'] as String] = d?['nama'] as String? ?? '-';
    }
    if (!mounted) return;
    await KrsPrintService.showPrintPreview(
      context,
      npm: user['username'] as String,
      nama: user['nama'] as String,
      jurusan: user['jurusan'] as String? ?? '-',
      kelas: user['kelas'] as String? ?? '-',
      semester: user['semester'] as String? ?? '-',
      tahunAkademik: '${_taAktif?['tahun'] ?? ''} ${_taAktif?['semester'] ?? ''}',
      krsItems: approved,
      dosenByKode: dosenMap,
    );
  }

  int get _totalSks => _taKrs.fold(0, (s, k) => s + ((k['sks'] as int?) ?? 0));
  int get _draftCount => _taKrs.where((k) => k['status'] == 'draft' || k['status'] == null).length;
  int get _approvedCount => _taKrs.where((k) => k['status'] == 'disetujui').length;
  bool get _hasPending => _taKrs.any((k) => k['status'] == 'menunggu_prodi');

  String _statusLabel(String? s) {
    switch (s) {
      case 'disetujui': return 'Disetujui Prodi';
      case 'menunggu_prodi': return 'Menunggu Prodi';
      case 'draft': return 'Draft';
      case 'ditolak': return 'Ditolak';
      default: return 'Draft';
    }
  }

  Color _statusColor(String? s) {
    switch (s) {
      case 'disetujui': return const Color(0xFF2E7D32);
      case 'menunggu_prodi': return const Color(0xFFFF8F00);
      case 'ditolak': return const Color(0xFFE53935);
      default: return const Color(0xFF1565C0);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kartu Rencana Studi (KRS)', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text('Isi KRS lalu ajukan ke Prodi untuk persetujuan', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
            ])),
            ElevatedButton.icon(
              onPressed: _approvedCount >= _minMk ? _cetakKrs : null,
              icon: const Icon(Icons.print, size: 18),
              label: const Text('Cetak KRS'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0)),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            _statCard('MK KRS', '${_taKrs.length}', Icons.menu_book, const Color(0xFF1565C0)),
            const SizedBox(width: 12),
            _statCard('Disetujui', '$_approvedCount/$_minMk', Icons.check_circle, _approvedCount >= _minMk ? const Color(0xFF2E7D32) : const Color(0xFFFF8F00)),
            const SizedBox(width: 12),
            _statCard('Total SKS', '$_totalSks', Icons.school, const Color(0xFF7E57C2)),
          ]),
          if (_draftCount >= _minMk && !_hasPending) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _ajukanProdi,
                icon: const Icon(Icons.send),
                label: Text('Ajukan KRS ke Prodi ($_draftCount MK)'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF6A1B9A), padding: const EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ],
          if (_hasPending) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFFFE082))),
              child: const Row(children: [
                Icon(Icons.hourglass_top, color: Color(0xFFFF8F00)),
                SizedBox(width: 8),
                Expanded(child: Text('KRS sedang menunggu persetujuan Prodi.', style: TextStyle(fontSize: 12, color: Color(0xFF795548)))),
              ]),
            ),
          ],
          const SizedBox(height: 20),
          const Text('Mata Kuliah Terdaftar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          if (_taKrs.isEmpty)
            _emptyCard('Belum ada mata kuliah. Pilih dari daftar di bawah.')
          else
            ..._taKrs.map((k) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: _statusColor(k['status'] as String?).withValues(alpha: 0.15),
                    child: Text('${k['sks']}', style: TextStyle(fontSize: 11, color: _statusColor(k['status'] as String?), fontWeight: FontWeight.bold))),
                title: Text('${k['kode_mk']} — ${k['nama_mk']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                subtitle: Text(_statusLabel(k['status'] as String?), style: TextStyle(fontSize: 11, color: _statusColor(k['status'] as String?))),
                trailing: (k['status'] == 'draft' || k['status'] == null)
                    ? IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFE53935)), onPressed: () async { await DatabaseService().deleteKrs(k['id'] as String); _load(); })
                    : const Icon(Icons.verified, color: Color(0xFF2E7D32), size: 20),
              ),
            )),
          const SizedBox(height: 24),
          const Text('Pilih Mata Kuliah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          if (_kelas.isEmpty)
            _emptyCard('Anda belum dimasukkan ke kelas.')
          else if (_hasPending)
            _emptyCard('Tidak dapat menambah MK saat menunggu persetujuan Prodi.')
          else
            ..._kelas.expand((kelas) {
              final mks = List<Map<String, dynamic>>.from((kelas['mata_kuliah'] as List?) ?? []);
              return mks.map((mk) {
                final sudah = _taKrs.any((k) => k['kode_mk'] == mk['kode']);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text('${mk['kode']} — ${mk['nama']}', style: const TextStyle(fontSize: 13)),
                    subtitle: Text('${kelas['nama']} • ${mk['sks']} SKS'),
                    trailing: sudah
                        ? const Chip(label: Text('Terdaftar', style: TextStyle(fontSize: 10)))
                        : FilledButton(onPressed: () => _tambahKrs(mk, kelas), child: const Text('Ambil', style: TextStyle(fontSize: 12))),
                  ),
                );
              });
            }),
        ]),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFDDDDDD))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF888888))),
      ]),
    ),
  );

  Widget _emptyCard(String msg) => Container(
    width: double.infinity, padding: const EdgeInsets.all(24), margin: const EdgeInsets.only(top: 8),
    decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(12)),
    child: Center(child: Text(msg, style: const TextStyle(color: Color(0xFF888888)))),
  );
}
