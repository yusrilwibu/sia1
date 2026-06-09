import 'package:flutter/material.dart';
import '../../../core/services/database_service.dart';

class JadwalAdminPage extends StatefulWidget {
  const JadwalAdminPage({super.key});
  @override
  State<JadwalAdminPage> createState() => _JadwalAdminPageState();
}

class _JadwalAdminPageState extends State<JadwalAdminPage> {
  List<Map<String, dynamic>> _jadwal = [];
  List<Map<String, dynamic>> _dosen = [];
  bool _loading = true;

  static const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final jadwal = await DatabaseService().getJadwal();
    final dosen = await DatabaseService().getUsersByRole('dosen');
    if (mounted) setState(() { _jadwal = jadwal; _dosen = dosen; _loading = false; });
  }

  String _dosenNama(String? id, [String? fallback]) {
    if (id == null) return '-';
    try { return _dosen.firstWhere((d) => d['id'] == id)['nama'] as String; } catch (_) { return fallback ?? id; }
  }

  List<Map<String, dynamic>> _dosenOptionsForForm(Map<String, dynamic>? item) {
    final ids = _dosen.map((d) => d['id'] as String).toSet();
    final options = List<Map<String, dynamic>>.from(_dosen);
    final itemDosenId = item?['dosen_id'] as String?;
    if (itemDosenId != null && !ids.contains(itemDosenId)) {
      options.add({'id': itemDosenId, 'nama': item?['dosen_nama'] ?? itemDosenId});
    }
    return options;
  }

  Future<void> _showForm([Map<String, dynamic>? item]) async {
    final matkulCtrl = TextEditingController(text: item?['matkul'] ?? '');
    final kodeCtrl = TextEditingController(text: item?['kode'] ?? '');
    final jamCtrl = TextEditingController(text: item?['jam'] ?? '08:00 – 10:00');
    final ruangCtrl = TextEditingController(text: item?['ruangan'] ?? '');
    var hari = item?['hari'] as int? ?? 0;
    final dosenOpts = _dosenOptionsForForm(item);
    var dosenId = item?['dosen_id'] as String?;
    if (dosenId == null || !dosenOpts.any((d) => d['id'] == dosenId)) {
      dosenId = dosenOpts.isNotEmpty ? dosenOpts.first['id'] as String : null;
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(item == null ? 'Tambah Jadwal' : 'Edit Jadwal'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                DropdownButtonFormField<int>(
                  value: hari,
                  decoration: const InputDecoration(labelText: 'Hari', border: OutlineInputBorder()),
                  items: _hari.asMap().entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                  onChanged: (v) => setDialog(() => hari = v ?? 0),
                ),
                const SizedBox(height: 10),
                TextField(controller: kodeCtrl, decoration: const InputDecoration(labelText: 'Kode MK', border: OutlineInputBorder())),
                TextField(controller: matkulCtrl, decoration: const InputDecoration(labelText: 'Mata Kuliah', border: OutlineInputBorder())),
                TextField(controller: jamCtrl, decoration: const InputDecoration(labelText: 'Jam', border: OutlineInputBorder())),
                TextField(controller: ruangCtrl, decoration: const InputDecoration(labelText: 'Ruangan', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: dosenId,
                  decoration: const InputDecoration(labelText: 'Dosen Pengampu', border: OutlineInputBorder()),
                  items: dosenOpts.map((d) => DropdownMenuItem(value: d['id'] as String, child: Text(d['nama'] as String? ?? '', style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setDialog(() => dosenId = v),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                final dosen = dosenOpts.cast<Map<String, dynamic>?>().firstWhere((d) => d?['id'] == dosenId, orElse: () => null);
                await DatabaseService().saveJadwal({
                  'id': item?['id'] ?? DatabaseService().generateId('jadwal'),
                  'hari': hari,
                  'matkul': matkulCtrl.text,
                  'kode': kodeCtrl.text,
                  'jam': jamCtrl.text,
                  'ruangan': ruangCtrl.text,
                  'dosen_id': dosenId,
                  'dosen_nama': dosen?['nama'] ?? '',
                  'color_hex': item?['color_hex'] ?? '1565C0',
                });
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

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final grouped = <int, List<Map<String, dynamic>>>{};
    for (final j in _jadwal) {
      final h = j['hari'] as int? ?? 0;
      grouped.putIfAbsent(h, () => []).add(j);
    }

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Kelola Jadwal Kuliah', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text('Atur jadwal perkuliahan per hari dan dosen pengampu', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
            ])),
            FilledButton.icon(onPressed: _dosen.isEmpty ? null : () => _showForm(), icon: const Icon(Icons.add, size: 18), label: const Text('Tambah Jadwal')),
          ]),
          const SizedBox(height: 20),
          ...List.generate(5, (hari) {
            final items = grouped[hari] ?? [];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ExpansionTile(
                leading: CircleAvatar(backgroundColor: const Color(0xFFE3F2FD), child: Text('${items.length}', style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold, fontSize: 12))),
                title: Text(_hari[hari], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${items.length} mata kuliah'),
                children: items.isEmpty
                    ? [const Padding(padding: EdgeInsets.all(16), child: Text('Belum ada jadwal', style: TextStyle(color: Color(0xFF888888))))]
                    : items.map((j) => ListTile(
                        title: Text('${j['kode']} — ${j['matkul']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        subtitle: Text('${j['jam']} • ${j['ruangan']} • ${_dosenNama(j['dosen_id'] as String?, j['dosen_nama'] as String?)}', style: const TextStyle(fontSize: 11)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(icon: const Icon(Icons.edit_outlined, size: 18), onPressed: () => _showForm(j)),
                          IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFE53935), size: 18), onPressed: () async {
                            await DatabaseService().deleteJadwal(j['id'] as String);
                            _load();
                          }),
                        ]),
                      )).toList(),
              ),
            );
          }),
        ]),
      ),
    );
  }
}
