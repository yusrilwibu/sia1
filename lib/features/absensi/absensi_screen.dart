import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';

class AbsensiScreen extends StatefulWidget {
  const AbsensiScreen({super.key});
  @override
  State<AbsensiScreen> createState() => _AbsensiScreenState();
}

class _AbsensiScreenState extends State<AbsensiScreen> {
  List<Map<String, dynamic>> _mahasiswa = [];
  List<Map<String, dynamic>> _allKelas = [];
  String? _jurusan;
  String? _kelasNama;
  String _semester = '4';
  DateTime _tanggal = DateTime.now();
  Map<String, String> _status = {};
  List<Map<String, dynamic>> _history = [];
  bool _loading = true;

  static const _statusOptions = [
    ('hadir', 'Hadir', Color(0xFF2E7D32), Icons.check_circle),
    ('izin', 'Izin', Color(0xFF1565C0), Icons.info_outline),
    ('sakit', 'Sakit', Color(0xFFFF8F00), Icons.local_hospital_outlined),
    ('alfa', 'Alfa', Color(0xFFE53935), Icons.cancel_outlined),
  ];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = DatabaseService();
    final dosenJurusan = context.read<AuthProvider>().userData?['jurusan'] as String? ?? 'MI';
    final mhs = await db.getUsersByRole('mahasiswa');
    final kelas = await db.getKelas();
    final jurusanList = mhs.map((m) => m['jurusan'] as String? ?? '').where((j) => j.isNotEmpty).toSet().toList()..sort();
    if (mounted) {
      setState(() {
        _mahasiswa = mhs;
        _allKelas = kelas;
        _jurusan ??= jurusanList.contains(dosenJurusan) ? dosenJurusan : (jurusanList.isNotEmpty ? jurusanList.first : null);
        _kelasNama ??= _kelasOptions.isNotEmpty ? _kelasOptions.first : null;
        _loading = false;
      });
      _initStatus();
      _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    final h = await DatabaseService().getAbsensiFiltered(
      jurusan: _jurusan, semester: _semester, kelasNama: _kelasNama);
    if (mounted) setState(() => _history = h.take(10).toList());
  }

  List<String> get _jurusanOptions {
    return _mahasiswa.map((m) => m['jurusan'] as String? ?? '').where((j) => j.isNotEmpty).toSet().toList()..sort();
  }

  List<String> get _kelasOptions {
    if (_jurusan == null) return [];
    final fromMhs = _mahasiswa.where((m) => m['jurusan'] == _jurusan).map((m) => m['kelas'] as String? ?? '').where((k) => k.isNotEmpty).toSet();
    final fromKelas = _allKelas.where((k) => k['jurusan'] == _jurusan).map((k) => k['nama'] as String? ?? '');
    return {...fromMhs, ...fromKelas}.where((k) => k.isNotEmpty).toList()..sort();
  }

  List<Map<String, dynamic>> get _mhsFiltered {
    if (_jurusan == null || _kelasNama == null) return [];
    return _mahasiswa.where((m) =>
        m['jurusan'] == _jurusan &&
        m['kelas'] == _kelasNama &&
        (m['semester']?.toString() ?? '4') == _semester).toList()
      ..sort((a, b) => (a['nama'] as String? ?? '').compareTo(b['nama'] as String? ?? ''));
  }

  void _initStatus() {
    _status = {for (final m in _mhsFiltered) m['id'] as String: 'hadir'};
  }

  Map<String, int> get _summary {
    final s = {'hadir': 0, 'izin': 0, 'sakit': 0, 'alfa': 0};
    for (final v in _status.values) { s[v] = (s[v] ?? 0) + 1; }
    return s;
  }

  String? get _kelasIdForSave {
    try {
      return _allKelas.firstWhere((k) => k['jurusan'] == _jurusan && k['nama'] == _kelasNama)['id'] as String?;
    } catch (_) {
      return 'absensi_${_jurusan}_${_kelasNama}';
    }
  }

  Future<void> _simpan() async {
    if (_jurusan == null || _kelasNama == null || _mhsFiltered.isEmpty) return;
    final records = _status.entries.map((e) => {'mahasiswa_id': e.key, 'status': e.value}).toList();
    await DatabaseService().saveAbsensi({
      'id': DatabaseService().generateId('absensi'),
      'kelas_id': _kelasIdForSave,
      'jurusan': _jurusan,
      'kelas_nama': _kelasNama,
      'semester': _semester,
      'tanggal': DateFormat('yyyy-MM-dd').format(_tanggal),
      'records': records,
      'dosen_id': context.read<AuthProvider>().userData?['id'],
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Absensi $_kelasNama ($_jurusan) Semester $_semester disimpan'),
        backgroundColor: const Color(0xFF2E7D32),
      ));
      await _loadHistory();
    }
  }

  void _setAll(String status) => setState(() { for (final k in _status.keys) { _status[k] = status; } });

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final auth = context.watch<AuthProvider>();
    final summary = _summary;
    final mhsList = _mhsFiltered;

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Dosen Pengampu', style: TextStyle(color: Colors.white70, fontSize: 11)),
                Text(auth.nama, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(auth.userData?['mata_kuliah']?.toString() ?? '', style: const TextStyle(color: Colors.white60, fontSize: 12)),
              ])),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Absensi Mahasiswa', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Text('Pilih jurusan dan kelas — mahasiswa difilter otomatis', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: [
                  Expanded(child: DropdownButtonFormField<String>(
                    value: _jurusanOptions.contains(_jurusan) ? _jurusan : null,
                    decoration: const InputDecoration(labelText: 'Jurusan', border: OutlineInputBorder(), prefixIcon: Icon(Icons.school_outlined)),
                    items: _jurusanOptions.map((j) => DropdownMenuItem(value: j, child: Text('Jurusan $j'))).toList(),
                    onChanged: (v) => setState(() {
                      _jurusan = v;
                      _kelasNama = _kelasOptions.isNotEmpty ? _kelasOptions.first : null;
                      _initStatus();
                      _loadHistory();
                    }),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: DropdownButtonFormField<String>(
                    value: _kelasOptions.contains(_kelasNama) ? _kelasNama : null,
                    decoration: const InputDecoration(labelText: 'Kelas', border: OutlineInputBorder(), prefixIcon: Icon(Icons.class_outlined)),
                    items: _kelasOptions.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                    onChanged: (v) => setState(() { _kelasNama = v; _initStatus(); _loadHistory(); }),
                  )),
                ]),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _semester,
                  decoration: const InputDecoration(labelText: 'Semester', border: OutlineInputBorder(), prefixIcon: Icon(Icons.filter_4_outlined)),
                  items: ['4', '3', '2', '1'].map((s) => DropdownMenuItem(value: s, child: Text('Semester $s'))).toList(),
                  onChanged: (v) { if (v != null) setState(() { _semester = v; _initStatus(); _loadHistory(); }); },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(context: context, initialDate: _tanggal, firstDate: DateTime(2024), lastDate: DateTime(2030));
                    if (picked != null) setState(() => _tanggal = picked);
                  },
                  icon: const Icon(Icons.calendar_today, size: 16),
                  label: Text(DateFormat('dd MMMM yyyy').format(_tanggal), style: const TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: _statusOptions.map((s) {
                  return Chip(
                    avatar: Icon(s.$4, size: 14, color: s.$3),
                    label: Text('${s.$2}: ${summary[s.$1] ?? 0}', style: TextStyle(fontSize: 11, color: s.$3)),
                    backgroundColor: s.$3.withValues(alpha: 0.1),
                  );
                }).toList()),
                Wrap(spacing: 8, children: [
                  ActionChip(label: const Text('Semua Hadir'), onPressed: () => _setAll('hadir')),
                  ActionChip(label: const Text('Reset'), onPressed: _initStatus),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          if (_jurusan != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(8)),
              child: Text('Jurusan $_jurusan • $_kelasNama • Semester $_semester • ${mhsList.length} mahasiswa', style: const TextStyle(fontSize: 12, color: Color(0xFF1565C0), fontWeight: FontWeight.w600)),
            ),
          const SizedBox(height: 12),
          if (mhsList.isEmpty)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Tidak ada mahasiswa di jurusan/kelas ini.')))
          else
            ...mhsList.map((m) {
              final id = m['id'] as String;
              final current = _status[id] ?? 'hadir';
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                        child: Text((m['nama'] as String? ?? 'M')[0], style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m['nama'] as String? ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Text('NPM ${m['username']} • ${m['jurusan']} • ${m['kelas']}', style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                      ])),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: _statusOptions.map((s) {
                      final active = current == s.$1;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Material(
                            color: active ? s.$3 : s.$3.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            child: InkWell(
                              onTap: () => setState(() => _status[id] = s.$1),
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Column(children: [
                                  Icon(s.$4, size: 16, color: active ? Colors.white : s.$3),
                                  const SizedBox(height: 2),
                                  Text(s.$2, style: TextStyle(fontSize: 9, color: active ? Colors.white : s.$3, fontWeight: FontWeight.w600)),
                                ]),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList()),
                  ]),
                ),
              );
            }),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 48,
            child: FilledButton.icon(
              onPressed: mhsList.isEmpty ? null : _simpan,
              icon: const Icon(Icons.save),
              label: const Text('Simpan Absensi'),
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
            ),
          ),
          if (_history.isNotEmpty) ...[
            const SizedBox(height: 28),
            const Text('Riwayat Absensi Tersimpan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ..._history.map((rec) {
              final records = List<Map<String, dynamic>>.from((rec['records'] as List?) ?? []);
              final hadir = records.where((r) => r['status'] == 'hadir').toList();
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ExpansionTile(
                  title: Text('${rec['tanggal']} — ${rec['kelas_nama']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text('Hadir: ${hadir.length}/${records.length} mahasiswa'),
                  children: records.map((r) {
                    final m = _mahasiswa.cast<Map<String, dynamic>?>().firstWhere((x) => x?['id'] == r['mahasiswa_id'], orElse: () => null);
                    final status = r['status'] as String? ?? '-';
                    final ok = status == 'hadir';
                    return ListTile(
                      dense: true,
                      leading: Icon(ok ? Icons.check_circle : Icons.cancel, color: ok ? const Color(0xFF2E7D32) : const Color(0xFFE53935), size: 18),
                      title: Text(m?['nama'] as String? ?? r['mahasiswa_id'] as String, style: const TextStyle(fontSize: 12)),
                      trailing: Text(status.toUpperCase(), style: TextStyle(fontSize: 10, color: ok ? const Color(0xFF2E7D32) : const Color(0xFFE53935))),
                    );
                  }).toList(),
                ),
              );
            }),
          ],
        ]),
      ),
    );
  }
}
