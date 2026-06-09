import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';

class AngketScreen extends StatefulWidget {
  const AngketScreen({super.key});
  @override
  State<AngketScreen> createState() => _AngketScreenState();
}

class _AngketScreenState extends State<AngketScreen> {
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _angket = [];
  Map<String, dynamic>? _taAktif;
  bool _loading = true;

  final _aspek = [
    {'key': 'materi', 'label': 'Penguasaan Materi', 'icon': Icons.menu_book_outlined},
    {'key': 'metode', 'label': 'Metode Pembelajaran', 'icon': Icons.school_outlined},
    {'key': 'waktu', 'label': 'Ketepatan Waktu', 'icon': Icons.schedule_outlined},
    {'key': 'tanya', 'label': 'Respons Pertanyaan', 'icon': Icons.question_answer_outlined},
    {'key': 'bimbingan', 'label': 'Bimbingan Mahasiswa', 'icon': Icons.support_agent_outlined},
  ];

  @override
  void initState() { super.initState(); _load(); }

  bool _hasKrs = false;

  Future<void> _load() async {
    final db = DatabaseService();
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final hasKrs = await db.hasKrsEntries(mhsId);
    final items = hasKrs ? await db.getAngketItemsForMahasiswa(mhsId) : <Map<String, dynamic>>[];
    final angket = await db.getAngketByMahasiswa(mhsId);
    final ta = await db.getTahunAkademikAktif();
    if (mounted) setState(() { _hasKrs = hasKrs; _items = items; _angket = angket; _taAktif = ta; _loading = false; });
  }

  bool _isFilled(Map<String, dynamic> item) {
    final taId = _taAktif?['id'] ?? '';
    return _angket.any((a) =>
        a['kode_mk'] == item['kode_mk'] &&
        a['dosen_id'] == item['dosen_id'] &&
        a['tahun_akademik_id'] == taId);
  }

  int get _filledCount => _items.where(_isFilled).length;
  bool get _allFilled => _items.isNotEmpty && _filledCount == _items.length;

  Future<void> _openAngketForm(Map<String, dynamic> item) async {
    final dosenNama = item['dosen_nama'] as String? ?? '';
    final ratings = {for (final a in _aspek) a['key'] as String: 4};
    final komentarCtrl = TextEditingController();
    int step = 0;

    if (!mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final isLast = step == _aspek.length;
          return Container(
            margin: const EdgeInsets.only(top: 40),
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                if (!isLast) ...[
                  Text('Angket — Langkah ${step + 1}/${_aspek.length}', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
                  const SizedBox(height: 4),
                  Text(dosenNama, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('${item['kode_mk']} — ${item['nama_mk']}', style: const TextStyle(fontSize: 13, color: Color(0xFF666666))),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(value: (step + 1) / _aspek.length, backgroundColor: const Color(0xFFE3F2FD), color: const Color(0xFF1565C0)),
                  const SizedBox(height: 24),
                  Row(children: [
                    Icon(_aspek[step]['icon'] as IconData, color: const Color(0xFF1565C0), size: 28),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_aspek[step]['label'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                  ]),
                  const SizedBox(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(5, (i) {
                    final star = i + 1;
                    final key = _aspek[step]['key'] as String;
                    final selected = ratings[key]! >= star;
                    return IconButton(
                      iconSize: 36,
                      onPressed: () => setSheet(() => ratings[key] = star),
                      icon: Icon(selected ? Icons.star_rounded : Icons.star_outline_rounded, color: selected ? const Color(0xFFFFB300) : const Color(0xFFCCCCCC)),
                    );
                  })),
                ] else ...[
                  const Icon(Icons.rate_review, size: 40, color: Color(0xFF1565C0)),
                  const SizedBox(height: 12),
                  const Text('Komentar & Saran', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(controller: komentarCtrl, maxLines: 4, decoration: InputDecoration(hintText: 'Tulis komentar...', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
                ],
                const SizedBox(height: 24),
                Row(children: [
                  if (step > 0) Expanded(child: OutlinedButton(onPressed: () => setSheet(() => step--), child: const Text('Kembali'))) else const Expanded(child: SizedBox()),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () async {
                        if (!isLast) { setSheet(() => step++); return; }
                        final auth = context.read<AuthProvider>();
                        await DatabaseService().saveAngket({
                          'id': DatabaseService().generateId('angket'),
                          'mahasiswa_id': auth.userData?['id'],
                          'dosen_id': item['dosen_id'],
                          'kelas_id': item['kelas_id'],
                          'kode_mk': item['kode_mk'],
                          'nama_mk': item['nama_mk'],
                          'tahun_akademik_id': _taAktif?['id'] ?? '',
                          'ratings': ratings.values.toList(),
                          'aspek': _aspek.map((a) => a['label']).toList(),
                          'komentar': komentarCtrl.text,
                          'filled_at': DateTime.now().toIso8601String(),
                        });
                        komentarCtrl.dispose();
                        if (ctx.mounted) Navigator.pop(ctx);
                        await _load();
                        if (!mounted) return;
                        _showSuccessDialog();
                      },
                      child: Text(isLast ? 'Kirim Angket' : 'Selanjutnya'),
                    ),
                  ),
                ]),
              ]),
            ),
          );
        },
      ),
    );
  }

  void _showSuccessDialog() {
    final remaining = _items.length - _filledCount;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 48),
          const SizedBox(height: 12),
          const Text('Angket Terkirim!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(_allFilled ? 'Semua angket selesai. Lanjutkan pengajuan KRS ke Prodi.' : 'Masih ada $remaining angket lainnya.', textAlign: TextAlign.center),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
          if (_allFilled) FilledButton(onPressed: () { Navigator.pop(ctx); Navigator.pushNamed(context, '/khs'); }, child: const Text('Lihat KHS')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (!_hasKrs) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline, size: 64, color: Color(0xFFFF8F00)),
            const SizedBox(height: 16),
            const Text('Angket Belum Tersedia', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Isi KRS terlebih dahulu. Angket muncul per mata kuliah yang Anda ambil di KRS.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF666666), fontSize: 13)),
            const SizedBox(height: 8),
            const Text('Buka menu KRS di sidebar untuk mengambil mata kuliah.', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
          ]),
        ),
      );
    }

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF0D47A1)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Evaluasi Dosen per Mata Kuliah', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              const Text('Isi semua angket untuk membuka KHS', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: _items.isEmpty ? 0 : _filledCount / _items.length, minHeight: 8, backgroundColor: Colors.white24, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text('$_filledCount dari ${_items.length} angket selesai', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 20),
          if (_items.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Belum terdaftar di kelas manapun.')))
          else
            ..._items.map((item) {
              final filled = _isFilled(item);
              final dosenNama = item['dosen_nama'] as String? ?? 'Dosen';
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: filled ? const Color(0xFFE8F5E9) : const Color(0xFFE3F2FD),
                      child: Text(dosenNama.split(' ').first[0], style: TextStyle(fontWeight: FontWeight.bold, color: filled ? const Color(0xFF2E7D32) : const Color(0xFF1565C0))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${item['kode_mk']} — ${item['nama_mk']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('Dosen: $dosenNama', style: const TextStyle(fontSize: 12, color: Color(0xFF1565C0))),
                      Text(item['kelas_nama'] as String? ?? '', style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                      const SizedBox(height: 4),
                      Text(filled ? 'Selesai diisi' : 'Belum diisi', style: TextStyle(fontSize: 11, color: filled ? const Color(0xFF2E7D32) : const Color(0xFFFF8F00))),
                    ])),
                    if (!filled)
                      FilledButton(onPressed: () => _openAngketForm(item), child: const Text('Isi', style: TextStyle(fontSize: 12)))
                    else
                      const Icon(Icons.verified, color: Color(0xFF2E7D32)),
                  ]),
                ),
              );
            }),
        ]),
      ),
    );
  }
}
