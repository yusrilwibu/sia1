import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';

class InputNilaiScreen extends StatefulWidget {
  const InputNilaiScreen({super.key});
  @override
  State<InputNilaiScreen> createState() => _InputNilaiScreenState();
}

class _InputNilaiScreenState extends State<InputNilaiScreen> {
  List<Map<String, dynamic>> _kelas = [];
  List<Map<String, dynamic>> _mahasiswa = [];
  List<Map<String, dynamic>> _tahunAkademik = [];
  String? _kelasId;
  String? _tahunAkademikId;
  Map<String, dynamic>? _selectedMk;
  bool _loading = true;

  static const _gradeOptions = [
    {'nilai': 'A', 'bobot': 4.0},
    {'nilai': 'A-', 'bobot': 3.75},
    {'nilai': 'B+', 'bobot': 3.5},
    {'nilai': 'B', 'bobot': 3.0},
    {'nilai': 'B-', 'bobot': 2.75},
    {'nilai': 'C+', 'bobot': 2.5},
    {'nilai': 'C', 'bobot': 2.0},
    {'nilai': 'D', 'bobot': 1.0},
    {'nilai': 'E', 'bobot': 0.0},
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = DatabaseService();
    final dosenId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final kelas = await db.getKelasByDosen(dosenId);
    final mhs = await db.getUsersByRole('mahasiswa');
    final ta = await db.getTahunAkademik();
    final aktif = await db.getTahunAkademikAktif();
    if (mounted) {
      setState(() {
        _kelas = kelas;
        _mahasiswa = mhs;
        _tahunAkademik = ta;
        _kelasId ??= kelas.isNotEmpty ? kelas.first['id'] as String? : null;
        _tahunAkademikId ??= aktif?['id'] as String? ?? (ta.isNotEmpty ? ta.last['id'] as String? : null);
        _selectedMk = _mataKuliahList.isNotEmpty ? _mataKuliahList.first : null;
        _loading = false;
      });
    }
  }

  Map<String, dynamic>? get _activeKelas {
    try { return _kelas.firstWhere((k) => k['id'] == _kelasId); } catch (_) { return null; }
  }

  Map<String, dynamic>? get _activeTa {
    if (_tahunAkademikId == null) return null;
    try { return _tahunAkademik.firstWhere((t) => t['id'] == _tahunAkademikId); } catch (_) { return null; }
  }

  String get _taLabel {
    final ta = _activeTa;
    if (ta == null) return '-';
    return '${ta['tahun']} — ${ta['semester']}';
  }

  List<Map<String, dynamic>> get _mataKuliahList =>
      List<Map<String, dynamic>>.from((_activeKelas?['mata_kuliah'] as List?) ?? []);

  List<Map<String, dynamic>> get _mhsInKelas {
    final ids = List<String>.from((_activeKelas?['mahasiswa_ids'] as List?) ?? []);
    return _mahasiswa.where((m) => ids.contains(m['id'])).toList();
  }

  Future<void> _simpanNilai(Map<String, dynamic> mhs, String nilai, double bobot) async {
    if (_selectedMk == null || _kelasId == null || _tahunAkademikId == null) return;
    final ta = _activeTa;
    final dosen = context.read<AuthProvider>();
    final existing = (await DatabaseService().getNilaiByMahasiswa(mhs['id'] as String))
        .where((n) =>
            n['kode'] == _selectedMk!['kode'] &&
            n['tahun_akademik_id'] == _tahunAkademikId)
        .toList();
    final id = existing.isNotEmpty ? existing.first['id'] as String : DatabaseService().generateId('nilai');
    await DatabaseService().saveNilai({
      'id': id,
      'mahasiswa_id': mhs['id'],
      'kelas_id': _kelasId,
      'mata_kuliah': _selectedMk!['nama'],
      'kode': _selectedMk!['kode'],
      'sks': _selectedMk!['sks'],
      'nilai': nilai,
      'bobot': bobot,
      'semester': mhs['semester'] ?? _activeKelas?['semester'] ?? '4',
      'tahun_akademik_id': _tahunAkademikId,
      'tahun': ta?['tahun'] ?? '',
      'semester_angka': ta?['semester'] ?? 'Ganjil',
      'dosen_id': dosen.userData?['id'],
      'dosen_nama': dosen.nama,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> _showInputDialog(Map<String, dynamic> mhs) async {
    if (_selectedMk == null) return;
    Map<String, dynamic> selectedGrade = _gradeOptions[2];
    final existing = (await DatabaseService().getNilaiByMahasiswa(mhs['id'] as String))
        .where((n) => n['kode'] == _selectedMk!['kode'] && n['tahun_akademik_id'] == _tahunAkademikId)
        .toList();
    if (existing.isNotEmpty) {
      final match = _gradeOptions.where((g) => g['nilai'] == existing.first['nilai']).toList();
      if (match.isNotEmpty) selectedGrade = match.first;
    }

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text('Input Nilai — ${mhs['nama']}', style: const TextStyle(fontSize: 15)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${_selectedMk!['kode']} — ${_selectedMk!['nama']}', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
            Text(_taLabel, style: const TextStyle(fontSize: 11, color: Color(0xFF1565C0))),
            const SizedBox(height: 12),
            DropdownButtonFormField<Map<String, dynamic>>(
              value: selectedGrade,
              decoration: const InputDecoration(labelText: 'Nilai Huruf', border: OutlineInputBorder()),
              items: _gradeOptions.map((g) => DropdownMenuItem(value: g, child: Text('${g['nilai']} (${g['bobot']})'))).toList(),
              onChanged: (v) => setDialog(() => selectedGrade = v!),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                await _simpanNilai(mhs, selectedGrade['nilai'] as String, selectedGrade['bobot'] as double);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Nilai ${mhs['nama']}: ${selectedGrade['nilai']} ($_taLabel)'),
                    backgroundColor: const Color(0xFF2E7D32),
                  ));
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white)),
              const SizedBox(width: 14),
              Expanded(child: Builder(builder: (ctx) {
                final auth = ctx.watch<AuthProvider>();
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Dosen Pengampu', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  Text(auth.nama, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ]);
              })),
            ]),
          ),
          const Text('Input Nilai Mahasiswa', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Text('Nilai akan tampil di KHS mahasiswa setelah KRS disetujui Prodi', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
          const SizedBox(height: 20),
          if (_kelas.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Belum ada kelas yang di-assign ke Anda. Hubungi admin.')))
          else ...[
            DropdownButtonFormField<String>(
              value: _tahunAkademikId,
              decoration: const InputDecoration(labelText: 'Tahun Akademik (Ganjil / Genap)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_month)),
              items: _tahunAkademik.map((t) => DropdownMenuItem(
                value: t['id'] as String,
                child: Text('${t['tahun']} — Semester ${t['semester']}', style: const TextStyle(fontSize: 13)),
              )).toList(),
              onChanged: (v) => setState(() => _tahunAkademikId = v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _kelasId,
                  decoration: const InputDecoration(labelText: 'Kelas', border: OutlineInputBorder()),
                  items: _kelas.map((k) => DropdownMenuItem(value: k['id'] as String, child: Text(k['nama'] as String? ?? ''))).toList(),
                  onChanged: (v) => setState(() {
                    _kelasId = v;
                    _selectedMk = _mataKuliahList.isNotEmpty ? _mataKuliahList.first : null;
                  }),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<Map<String, dynamic>>(
                  value: _mataKuliahList.contains(_selectedMk) ? _selectedMk : null,
                  decoration: const InputDecoration(labelText: 'Mata Kuliah', border: OutlineInputBorder()),
                  items: _mataKuliahList.map((mk) => DropdownMenuItem(value: mk, child: Text('${mk['kode']} — ${mk['nama']}', style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setState(() => _selectedMk = v),
                ),
              ),
            ]),
            const SizedBox(height: 20),
            if (_mhsInKelas.isEmpty)
              const Text('Belum ada mahasiswa di kelas ini.')
            else
              ..._mhsInKelas.map((m) => FutureBuilder<List<Map<String, dynamic>>>(
                future: DatabaseService().getNilaiByMahasiswa(m['id'] as String),
                builder: (_, snap) {
                  final nilai = snap.data?.where((n) =>
                      n['kode'] == (_selectedMk?['kode']) &&
                      n['tahun_akademik_id'] == _tahunAkademikId).toList() ?? [];
                  final huruf = nilai.isNotEmpty ? nilai.first['nilai'] as String? : null;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: huruf != null ? const Color(0xFFE8F5E9) : const Color(0xFFF5F5F5),
                        child: Text(huruf ?? '-', style: TextStyle(fontSize: huruf != null ? 14 : 12, fontWeight: FontWeight.bold, color: huruf != null ? const Color(0xFF2E7D32) : const Color(0xFF888888))),
                      ),
                      title: Text(m['nama'] as String? ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      subtitle: Text('NPM ${m['username']} • Semester ${m['semester'] ?? '4'}', style: const TextStyle(fontSize: 11)),
                      trailing: FilledButton(
                        onPressed: _selectedMk == null ? null : () => _showInputDialog(m),
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2E7D32), padding: const EdgeInsets.symmetric(horizontal: 14)),
                        child: Text(huruf != null ? 'Ubah' : 'Input', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  );
                },
              )),
          ],
        ]),
      ),
    );
  }
}
