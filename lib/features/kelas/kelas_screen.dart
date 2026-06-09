import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';

class KelasScreen extends StatefulWidget {
  final bool adminMode;
  const KelasScreen({super.key, this.adminMode = false});
  @override
  State<KelasScreen> createState() => _KelasScreenState();
}

class _KelasScreenState extends State<KelasScreen> {
  List<Map<String, dynamic>> _kelas = [];
  List<Map<String, dynamic>> _mahasiswa = [];
  List<Map<String, dynamic>> _dosen = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = DatabaseService();
    final kelas = widget.adminMode
        ? await db.getKelas()
        : await db.getKelasByDosen(context.read<AuthProvider>().userData?['id'] as String? ?? '');
    final mhs = await db.getUsersByRole('mahasiswa');
    final dosen = await db.getUsersByRole('dosen');
    if (mounted) setState(() { _kelas = kelas; _mahasiswa = mhs; _dosen = dosen; _loading = false; });
  }

  String _dosenNama(String? id) {
    if (id == null) return '-';
    try { return _dosen.firstWhere((d) => d['id'] == id)['nama'] as String; } catch (_) { return '-'; }
  }

  Future<void> _tambahKelas() async {
    final namaCtrl = TextEditingController();
    final jurusanCtrl = TextEditingController(text: 'MI');
    final semesterCtrl = TextEditingController(text: '4');
    var dosenId = _dosen.isNotEmpty ? _dosen.first['id'] as String : null;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(widget.adminMode ? 'Buat Kelas Baru' : 'Buat Kelas Baru'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama Kelas', hintText: '4MI Kelas A', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: jurusanCtrl, decoration: const InputDecoration(labelText: 'Kode Jurusan', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: semesterCtrl, decoration: const InputDecoration(labelText: 'Semester', border: OutlineInputBorder())),
            if (widget.adminMode) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: dosenId,
                decoration: const InputDecoration(labelText: 'Dosen Pengampu', border: OutlineInputBorder()),
                items: _dosen.map((d) => DropdownMenuItem(value: d['id'] as String, child: Text(d['nama'] as String? ?? '', style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (v) => setDialog(() => dosenId = v),
              ),
            ],
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                await DatabaseService().saveKelas({
                  'id': DatabaseService().generateId('kelas'),
                  'nama': namaCtrl.text,
                  'jurusan': jurusanCtrl.text,
                  'semester': semesterCtrl.text,
                  'dosen_id': widget.adminMode ? dosenId : context.read<AuthProvider>().userData?['id'],
                  'mahasiswa_ids': <String>[],
                  'mata_kuliah': <Map<String, dynamic>>[],
                });
                namaCtrl.dispose(); jurusanCtrl.dispose(); semesterCtrl.dispose();
                if (ctx.mounted) Navigator.pop(ctx);
                _load();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _tambahMk(Map<String, dynamic> kelas) async {
    final kodeCtrl = TextEditingController();
    final namaCtrl = TextEditingController();
    final sksCtrl = TextEditingController(text: '3');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tambah MK — ${kelas['nama']}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: kodeCtrl, decoration: const InputDecoration(labelText: 'Kode MK')),
          TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama MK')),
          TextField(controller: sksCtrl, decoration: const InputDecoration(labelText: 'SKS')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              final mks = List<Map<String, dynamic>>.from((kelas['mata_kuliah'] as List?) ?? []);
              mks.add({'kode': kodeCtrl.text, 'nama': namaCtrl.text, 'sks': int.tryParse(sksCtrl.text) ?? 3});
              kelas['mata_kuliah'] = mks;
              await DatabaseService().saveKelas(kelas);
              if (ctx.mounted) Navigator.pop(ctx);
              _load();
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  Future<void> _kelolaMahasiswa(Map<String, dynamic> kelas) async {
    final ids = List<String>.from((kelas['mahasiswa_ids'] as List?) ?? []);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.9,
          builder: (_, scroll) => Column(children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2))),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const Icon(Icons.people, color: Color(0xFF2E7D32)),
                const SizedBox(width: 8),
                Expanded(child: Text('Mahasiswa — ${kelas['nama']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                Chip(label: Text('${ids.length} terdaftar', style: const TextStyle(fontSize: 11))),
              ]),
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: _mahasiswa.length,
                itemBuilder: (_, i) {
                  final m = _mahasiswa[i];
                  final selected = ids.contains(m['id']);
                  return CheckboxListTile(
                    value: selected,
                    title: Text(m['nama'] as String? ?? '', style: const TextStyle(fontSize: 14)),
                    subtitle: Text('NPM ${m['username']} • ${m['jurusan']}', style: const TextStyle(fontSize: 11)),
                    secondary: CircleAvatar(
                      backgroundColor: selected ? const Color(0xFFE8F5E9) : const Color(0xFFF5F5F5),
                      child: Text((m['nama'] as String? ?? 'M')[0], style: TextStyle(color: selected ? const Color(0xFF2E7D32) : const Color(0xFF888888))),
                    ),
                    onChanged: (v) => setSheet(() {
                      if (v == true) ids.add(m['id'] as String); else ids.remove(m['id']);
                    }),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    kelas['mahasiswa_ids'] = ids;
                    await DatabaseService().saveKelas(kelas);
                    if (ctx.mounted) Navigator.pop(ctx);
                    _load();
                  },
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                  child: const Text('Simpan Mahasiswa'),
                ),
              ),
            ),
          ]),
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
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.adminMode ? 'Kelola Kelas' : 'Kelas Saya', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text(widget.adminMode ? 'Atur kelas, dosen pengampu, dan mahasiswa' : 'Lihat kelas yang di-assign admin', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
            ])),
            if (widget.adminMode)
              FilledButton.icon(
                onPressed: _tambahKelas,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Kelas Baru'),
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1565C0)),
              ),
          ]),
          const SizedBox(height: 20),
          if (_kelas.isEmpty)
            Center(child: Container(
              padding: const EdgeInsets.all(40),
              child: Column(children: [
                Icon(Icons.class_outlined, size: 64, color: Colors.grey.shade400),
                const SizedBox(height: 12),
                const Text('Belum ada kelas', style: TextStyle(color: Color(0xFF888888))),
                const SizedBox(height: 8),
                const Text('Buat kelas dan masukkan mahasiswa', style: TextStyle(fontSize: 12, color: Color(0xFFAAAAAA))),
              ]),
            ))
          else
            ..._kelas.map((k) {
              final mhsCount = ((k['mahasiswa_ids'] as List?) ?? []).length;
              final mkCount = ((k['mata_kuliah'] as List?) ?? []).length;
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.class_, color: Color(0xFF2E7D32), size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(k['nama'] as String? ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text('${k['jurusan']} • Semester ${k['semester']}${widget.adminMode ? ' • ${_dosenNama(k['dosen_id'] as String?)}' : ''}', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
                      ])),
                      IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFE53935)), onPressed: () async {
                        await DatabaseService().deleteKelas(k['id'] as String);
                        _load();
                      }),
                    ]),
                    const SizedBox(height: 16),
                    Row(children: [
                      _chipStat(Icons.people, '$mhsCount Mhs'),
                      const SizedBox(width: 8),
                      _chipStat(Icons.menu_book, '$mkCount MK'),
                    ]),
                    const SizedBox(height: 16),
                    if (widget.adminMode)
                      Row(children: [
                        Expanded(child: OutlinedButton.icon(onPressed: () => _kelolaMahasiswa(k), icon: const Icon(Icons.people_outline, size: 18), label: const Text('Mahasiswa'))),
                        const SizedBox(width: 8),
                        Expanded(child: OutlinedButton.icon(onPressed: () => _tambahMk(k), icon: const Icon(Icons.add, size: 18), label: const Text('Tambah MK'))),
                      ])
                    else
                      OutlinedButton.icon(onPressed: () => _kelolaMahasiswa(k), icon: const Icon(Icons.people_outline, size: 18), label: const Text('Lihat Mahasiswa')),
                  ]),
                ),
              );
            }),
        ]),
      ),
    );
  }

  Widget _chipStat(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: const Color(0xFF666666)),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF666666))),
    ]),
  );
}
