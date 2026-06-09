import 'package:flutter/material.dart';
import '../../../core/services/database_service.dart';

class ProgramStudiPage extends StatefulWidget {
  const ProgramStudiPage({super.key});
  @override
  State<ProgramStudiPage> createState() => _ProgramStudiPageState();
}

class _ProgramStudiPageState extends State<ProgramStudiPage> {
  List<Map<String, dynamic>> _list = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final data = await DatabaseService().getProgramStudi();
    if (mounted) setState(() { _list = data; _loading = false; });
  }

  Future<void> _showForm([Map<String, dynamic>? item]) async {
    final isEdit = item != null;
    final kodeCtrl = TextEditingController(text: item?['kode'] ?? '');
    final namaCtrl = TextEditingController(text: item?['nama'] ?? '');
    final akreditasiCtrl = TextEditingController(text: item?['akreditasi'] ?? 'B');
    final ketuaCtrl = TextEditingController(text: item?['ketua'] ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit Program Studi' : 'Tambah Program Studi'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: kodeCtrl, decoration: const InputDecoration(labelText: 'Kode')),
          TextField(controller: namaCtrl, decoration: const InputDecoration(labelText: 'Nama')),
          TextField(controller: akreditasiCtrl, decoration: const InputDecoration(labelText: 'Akreditasi')),
          TextField(controller: ketuaCtrl, decoration: const InputDecoration(labelText: 'Ketua Prodi')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await DatabaseService().saveProgramStudi({
                'id': item?['id'] ?? DatabaseService().generateId('ps'),
                'kode': kodeCtrl.text, 'nama': namaCtrl.text,
                'akreditasi': akreditasiCtrl.text, 'ketua': ketuaCtrl.text,
              });
              if (ctx.mounted) Navigator.pop(ctx);
              _load();
            },
            child: const Text('Simpan'),
          ),
        ],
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
          const Expanded(child: Text('Kelola Program Studi', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
          ElevatedButton.icon(onPressed: () => _showForm(), icon: const Icon(Icons.add, size: 18), label: const Text('Tambah')),
        ]),
        const SizedBox(height: 16),
        ..._list.map((p) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(child: Text(p['kode'] as String? ?? '', style: const TextStyle(fontSize: 11))),
            title: Text(p['nama'] as String? ?? ''),
            subtitle: Text('Akreditasi: ${p['akreditasi']} • Ketua: ${p['ketua']}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showForm(p)),
              IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFE53935)), onPressed: () async {
                await DatabaseService().deleteProgramStudi(p['id'] as String);
                _load();
              }),
            ]),
          ),
        )),
      ]),
    );
  }
}
