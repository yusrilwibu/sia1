import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printing/printing.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';

class MateriScreen extends StatefulWidget {
  const MateriScreen({super.key});
  @override
  State<MateriScreen> createState() => _MateriScreenState();
}

class _MateriScreenState extends State<MateriScreen> {
  List<Map<String, dynamic>> _kelas = [];
  List<Map<String, dynamic>> _materi = [];
  String? _selectedKelasId;
  bool _loading = true;
  bool _uploading = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final db = DatabaseService();
    final dosenId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final kelas = await db.getKelasByDosen(dosenId);
    final materi = await db.getMateri();
    if (mounted) {
      setState(() {
        _kelas = kelas;
        _materi = materi;
        _selectedKelasId ??= kelas.isNotEmpty ? kelas.first['id'] as String? : null;
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _filteredMateri =>
      _materi.where((m) => m['kelas_id'] == _selectedKelasId).toList();

  Future<void> _uploadMateri() async {
    if (_selectedKelasId == null) return;
    final judulCtrl = TextEditingController();
    final deskCtrl = TextEditingController();
    final mingguCtrl = TextEditingController(text: '1');
    PlatformFile? picked;

    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Upload Materi'),
          content: SizedBox(
            width: 400,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: judulCtrl, decoration: const InputDecoration(labelText: 'Judul Materi', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: deskCtrl, decoration: const InputDecoration(labelText: 'Deskripsi', border: OutlineInputBorder())),
              const SizedBox(height: 10),
              TextField(controller: mingguCtrl, decoration: const InputDecoration(labelText: 'Pertemuan ke-', border: OutlineInputBorder())),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () async {
                  final result = await FilePicker.platform.pickFiles(withData: true, allowMultiple: false);
                  if (result != null && result.files.isNotEmpty) {
                    setDialog(() => picked = result.files.first);
                  }
                },
                icon: const Icon(Icons.attach_file),
                label: Text(picked?.name ?? 'Pilih File (HP / Laptop)'),
              ),
              if (picked != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('${picked!.name} (${(picked!.size / 1024).toStringAsFixed(1)} KB)', style: const TextStyle(fontSize: 11, color: Color(0xFF2E7D32))),
                ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Upload')),
          ],
        ),
      ),
    );

    if (go != true || picked == null) {
      judulCtrl.dispose(); deskCtrl.dispose(); mingguCtrl.dispose();
      return;
    }

    setState(() => _uploading = true);
    final file = picked!;
    String? fileBase64;
    if (file.bytes != null) {
      fileBase64 = base64Encode(file.bytes!);
    }

    await DatabaseService().saveMateri({
      'id': DatabaseService().generateId('materi'),
      'kelas_id': _selectedKelasId,
      'judul': judulCtrl.text.isNotEmpty ? judulCtrl.text : file.name,
      'deskripsi': deskCtrl.text,
      'minggu': int.tryParse(mingguCtrl.text) ?? 1,
      'file_name': file.name,
      'file_size': file.size,
      'file_base64': fileBase64,
      'mime_type': _mimeFromName(file.name),
      'uploaded_by': context.read<AuthProvider>().userData?['id'],
      'created_at': DateTime.now().toIso8601String(),
    });

    judulCtrl.dispose(); deskCtrl.dispose(); mingguCtrl.dispose();
    setState(() => _uploading = false);
    _load();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Materi berhasil diupload'), backgroundColor: Color(0xFF2E7D32)));
  }

  String _mimeFromName(String name) {
    final ext = name.split('.').last.toLowerCase();
    if (ext == 'pdf') return 'application/pdf';
    if (ext == 'doc' || ext == 'docx') return 'application/msword';
    if (ext == 'ppt' || ext == 'pptx') return 'application/vnd.ms-powerpoint';
    if (ext == 'jpg' || ext == 'jpeg') return 'image/jpeg';
    if (ext == 'png') return 'image/png';
    return 'application/octet-stream';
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
              Text('Materi Pembelajaran', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text('Upload file dari HP atau laptop', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
            ])),
            FilledButton.icon(
              onPressed: _kelas.isEmpty || _uploading ? null : _uploadMateri,
              icon: _uploading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.cloud_upload, size: 18),
              label: const Text('Upload'),
            ),
          ]),
          const SizedBox(height: 16),
          if (_kelas.isNotEmpty)
            DropdownButtonFormField<String>(
              value: _selectedKelasId,
              decoration: const InputDecoration(labelText: 'Pilih Kelas', border: OutlineInputBorder()),
              items: _kelas.map((k) => DropdownMenuItem(value: k['id'] as String, child: Text(k['nama'] as String? ?? ''))).toList(),
              onChanged: (v) => setState(() => _selectedKelasId = v),
            ),
          const SizedBox(height: 16),
          if (_filteredMateri.isEmpty)
            Container(
              width: double.infinity, padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(12)),
              child: const Column(children: [
                Icon(Icons.folder_open, size: 48, color: Color(0xFFCCCCCC)),
                SizedBox(height: 8),
                Text('Belum ada materi', style: TextStyle(color: Color(0xFF888888))),
              ]),
            )
          else
            ..._filteredMateri.map((m) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.description, color: Color(0xFF1565C0)),
                ),
                title: Text(m['judul'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                subtitle: Text('Pertemuan ${m['minggu']} • ${m['file_name']} • ${((m['file_size'] as int? ?? 0) / 1024).toStringAsFixed(1)} KB'),
                trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Color(0xFFE53935)), onPressed: () async {
                  await DatabaseService().deleteMateri(m['id'] as String);
                  _load();
                }),
              ),
            )),
        ]),
      ),
    );
  }
}

/// Layar materi untuk mahasiswa — lihat & download file dari dosen
class StudentMateriScreen extends StatefulWidget {
  const StudentMateriScreen({super.key});
  @override
  State<StudentMateriScreen> createState() => _StudentMateriScreenState();
}

class _StudentMateriScreenState extends State<StudentMateriScreen> {
  List<Map<String, dynamic>> _materi = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final kelas = await DatabaseService().getKelasByMahasiswa(mhsId);
    final allMateri = await DatabaseService().getMateri();
    final kelasIds = kelas.map((k) => k['id']).toSet();
    if (mounted) {
      setState(() {
        _materi = allMateri.where((m) => kelasIds.contains(m['kelas_id'])).toList()
          ..sort((a, b) => (b['created_at'] as String? ?? '').compareTo(a['created_at'] as String? ?? ''));
        _loading = false;
      });
    }
  }

  Future<void> _download(Map<String, dynamic> m) async {
    final b64 = m['file_base64'] as String?;
    if (b64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File tidak tersedia'), backgroundColor: Colors.red));
      return;
    }
    final bytes = base64Decode(b64);
    final name = m['file_name'] as String? ?? 'materi';
    await Printing.sharePdf(bytes: bytes, filename: name);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Materi Kuliah', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Text('File yang diupload dosen pengampu kelas Anda', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
          const SizedBox(height: 16),
          if (_materi.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Belum ada materi diupload dosen.')))
          else
            ..._materi.map((m) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.file_download, color: Color(0xFF2E7D32)),
                ),
                title: Text(m['judul'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (m['deskripsi'] != null && (m['deskripsi'] as String).isNotEmpty) Text(m['deskripsi'] as String, style: const TextStyle(fontSize: 11)),
                  Text('${m['file_name']} • Pertemuan ${m['minggu']}', style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                ]),
                trailing: FilledButton.icon(
                  onPressed: () => _download(m),
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Download', style: TextStyle(fontSize: 11)),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                ),
              ),
            )),
        ]),
      ),
    );
  }
}
