import 'package:flutter/material.dart';
import '../../../core/services/database_service.dart';

class TahunAkademikPage extends StatefulWidget {
  const TahunAkademikPage({super.key});
  @override
  State<TahunAkademikPage> createState() => _TahunAkademikPageState();
}

class _TahunAkademikPageState extends State<TahunAkademikPage> {
  List<Map<String, dynamic>> _list = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final data = await DatabaseService().getTahunAkademik();
    if (mounted) setState(() { _list = data; _loading = false; });
  }

  Future<void> _showForm([Map<String, dynamic>? item]) async {
    final tahunCtrl = TextEditingController(text: item?['tahun'] ?? '2025/2026');
    final semesterCtrl = TextEditingController(text: item?['semester'] ?? 'Genap');
    var status = item?['status'] ?? 'aktif';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(item == null ? 'Tambah Tahun Akademik' : 'Edit Tahun Akademik'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: tahunCtrl, decoration: const InputDecoration(labelText: 'Tahun (cth: 2025/2026)')),
            TextField(controller: semesterCtrl, decoration: const InputDecoration(labelText: 'Semester (Ganjil/Genap)')),
            DropdownButtonFormField<String>(
              value: status as String,
              decoration: const InputDecoration(labelText: 'Status'),
              items: ['aktif', 'selesai'].map((s) => DropdownMenuItem(value: s, child: Text(s.toUpperCase()))).toList(),
              onChanged: (v) => setDialog(() => status = v ?? 'aktif'),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                await DatabaseService().saveTahunAkademik({
                  'id': item?['id'] ?? DatabaseService().generateId('ta'),
                  'tahun': tahunCtrl.text, 'semester': semesterCtrl.text,
                  'status': status, 'mulai': item?['mulai'] ?? '', 'selesai': item?['selesai'] ?? '',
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Kelola Tahun Akademik', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
          ElevatedButton.icon(onPressed: () => _showForm(), icon: const Icon(Icons.add, size: 18), label: const Text('Tambah')),
        ]),
        const SizedBox(height: 16),
        ..._list.map((t) {
          final aktif = t['status'] == 'aktif';
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: aktif ? const Color(0xFFE8F5E9) : null,
                  child: Icon(aktif ? Icons.check_circle : Icons.calendar_today, color: aktif ? const Color(0xFF2E7D32) : null, size: 20)),
              title: Text('${t['tahun']} — ${t['semester']}'),
              subtitle: Text('Status: ${t['status']}'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showForm(t)),
                IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFE53935)), onPressed: () async {
                  await DatabaseService().deleteTahunAkademik(t['id'] as String);
                  _load();
                }),
              ]),
            ),
          );
        }),
      ]),
    );
  }
}
