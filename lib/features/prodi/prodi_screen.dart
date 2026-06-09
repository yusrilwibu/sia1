import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../../core/widgets/app_sidebar.dart';
import '../auth/providers/auth_provider.dart';
import '../profile/profile_screen.dart';

class ProdiScreen extends StatefulWidget {
  const ProdiScreen({super.key});
  @override
  State<ProdiScreen> createState() => _ProdiScreenState();
}

class _ProdiScreenState extends State<ProdiScreen> {
  int _idx = 0;

  static const _sidebarItems = [
    SidebarItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
    SidebarItem(icon: Icons.inbox_outlined, activeIcon: Icons.inbox, label: 'Pengajuan KRS'),
    SidebarItem(icon: Icons.fact_check_outlined, activeIcon: Icons.fact_check, label: 'Absensi'),
    SidebarItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pages = [
      _ProdiDashboard(onNavigate: (i) => setState(() => _idx = i)),
      const _PengajuanKrsPage(),
      const _ProdiAbsensiPage(),
      const ProfileScreen(),
    ];
    return AppShell(
      title: 'Portal Prodi',
      accentColor: const Color(0xFF6A1B9A),
      items: _sidebarItems,
      currentIndex: _idx,
      onIndexChanged: (i) => setState(() => _idx = i),
      userName: auth.nama,
      roleLabel: 'Program Studi',
      onLogout: _logout,
      child: pages[_idx],
    );
  }

  void _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }
}

class _ProdiDashboard extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _ProdiDashboard({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Selamat datang, ${auth.nama}!', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('Kelola semua jurusan: MI, BD, SI, KA, TI', style: TextStyle(color: Color(0xFF888888))),
        const SizedBox(height: 20),
        Wrap(spacing: 12, runSpacing: 12, children: [
          _card(Icons.inbox, 'Pengajuan KRS', 'Setujui KRS mahasiswa', const Color(0xFF6A1B9A), () => onNavigate(1)),
          _card(Icons.fact_check, 'Absensi', 'Lihat kehadiran mahasiswa', const Color(0xFF2E7D32), () => onNavigate(2)),
        ]),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF6A1B9A), Color(0xFF4A148C)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text('1. Mahasiswa isi KRS lalu ajukan ke Prodi\n2. Prodi setujui KRS di menu Pengajuan KRS\n3. Setelah disetujui, MK masuk My Courses & Jadwal\n4. Lihat absensi mahasiswa per jurusan & semester',
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.6)),
        ),
      ]),
    );
  }

  Widget _card(IconData icon, String title, String sub, Color color, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 200, padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFDDDDDD))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        Text(sub, style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
      ]),
    ),
  );
}

class _PengajuanKrsPage extends StatefulWidget {
  const _PengajuanKrsPage();
  @override
  State<_PengajuanKrsPage> createState() => _PengajuanKrsPageState();
}

class _PengajuanKrsPageState extends State<_PengajuanKrsPage> {
  List<Map<String, dynamic>> _pending = [];
  List<Map<String, dynamic>> _mhs = [];
  String _filterJurusan = 'ALL';
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final pending = await DatabaseService().getPendingKrsByJurusan(_filterJurusan);
    final mhs = await DatabaseService().getUsersByRole('mahasiswa');
    if (mounted) setState(() { _pending = pending; _mhs = mhs; _loading = false; });
  }

  String _mhsNama(String id) {
    try { return _mhs.firstWhere((m) => m['id'] == id)['nama'] as String; } catch (_) { return id; }
  }

  String _mhsJurusan(String id) {
    try { return _mhs.firstWhere((m) => m['id'] == id)['jurusan'] as String; } catch (_) { return '-'; }
  }

  Map<String, List<Map<String, dynamic>>> get _groupedByMhs {
    final map = <String, List<Map<String, dynamic>>>{};
    for (final k in _pending) {
      map.putIfAbsent(k['mahasiswa_id'] as String, () => []).add(k);
    }
    return map;
  }

  Future<void> _approveMhs(String mhsId) async {
    await DatabaseService().approveAllKrsMahasiswa(mhsId);
    _load();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('KRS mahasiswa disetujui'), backgroundColor: Color(0xFF2E7D32)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final grouped = _groupedByMhs;
    const jurusanList = ['ALL', 'MI', 'BD', 'SI', 'KA', 'TI'];

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Pengajuan KRS Mahasiswa', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Text('Mahasiswa yang sudah mengajukan KRS menunggu persetujuan Anda', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
          const SizedBox(height: 16),
          Wrap(spacing: 8, children: jurusanList.map((j) => ChoiceChip(
            label: Text(j == 'ALL' ? 'Semua' : j, style: const TextStyle(fontSize: 11)),
            selected: _filterJurusan == j,
            onSelected: (_) { setState(() { _filterJurusan = j; _loading = true; }); _load(); },
          )).toList()),
          const SizedBox(height: 16),
          Row(children: [
            Text('${grouped.length} mahasiswa • ${_pending.length} mata kuliah', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
            const Spacer(),
            IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
          ]),
          const SizedBox(height: 12),
          if (grouped.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Belum ada pengajuan KRS dari mahasiswa.')))
          else
            ...grouped.entries.map((e) {
              final mhsId = e.key;
              final items = e.value;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ExpansionTile(
                  leading: CircleAvatar(backgroundColor: const Color(0xFFE1BEE7), child: Text(_mhsNama(mhsId)[0], style: const TextStyle(color: Color(0xFF6A1B9A), fontWeight: FontWeight.bold))),
                  title: Text(_mhsNama(mhsId), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('Jurusan ${_mhsJurusan(mhsId)} • ${items.length} MK • ${items.fold<int>(0, (s, k) => s + ((k['sks'] as int?) ?? 0))} SKS'),
                  children: [
                    ...items.map((k) => ListTile(dense: true, title: Text('${k['kode_mk']} — ${k['nama_mk']}', style: const TextStyle(fontSize: 12)), trailing: Text('${k['sks']} SKS'))),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(width: double.infinity, child: FilledButton.icon(
                        onPressed: () => _approveMhs(mhsId),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Setujui KRS Mahasiswa'),
                        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF2E7D32)),
                      )),
                    ),
                  ],
                ),
              );
            }),
        ]),
      ),
    );
  }
}

class _ProdiAbsensiPage extends StatefulWidget {
  const _ProdiAbsensiPage();
  @override
  State<_ProdiAbsensiPage> createState() => _ProdiAbsensiPageState();
}

class _ProdiAbsensiPageState extends State<_ProdiAbsensiPage> {
  List<Map<String, dynamic>> _records = [];
  List<Map<String, dynamic>> _mhs = [];
  String _jurusan = 'ALL';
  String _semester = '4';
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final records = await DatabaseService().getAbsensiFiltered(jurusan: _jurusan, semester: _semester);
    final mhs = await DatabaseService().getUsersByRole('mahasiswa');
    if (mounted) setState(() { _records = records; _mhs = mhs; _loading = false; });
  }

  String _mhsNama(String id) {
    try { return _mhs.firstWhere((m) => m['id'] == id)['nama'] as String; } catch (_) { return id; }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Scrollbar(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Rekap Absensi Mahasiswa', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const Text('Lihat kehadiran per jurusan & semester (hanya Prodi)', style: TextStyle(fontSize: 12, color: Color(0xFF888888))),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: DropdownButtonFormField<String>(
              value: _jurusan,
              decoration: const InputDecoration(labelText: 'Jurusan', border: OutlineInputBorder()),
              items: ['ALL', 'MI', 'BD', 'SI', 'KA', 'TI'].map((j) => DropdownMenuItem(value: j, child: Text(j == 'ALL' ? 'Semua Jurusan' : j))).toList(),
              onChanged: (v) { if (v != null) { setState(() { _jurusan = v; _loading = true; }); _load(); } },
            )),
            const SizedBox(width: 12),
            Expanded(child: DropdownButtonFormField<String>(
              value: _semester,
              decoration: const InputDecoration(labelText: 'Semester', border: OutlineInputBorder()),
              items: ['4', '3', '2', '1'].map((s) => DropdownMenuItem(value: s, child: Text('Semester $s'))).toList(),
              onChanged: (v) { if (v != null) { setState(() { _semester = v; _loading = true; }); _load(); } },
            )),
          ]),
          const SizedBox(height: 20),
          if (_records.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Belum ada data absensi.')))
          else
            ..._records.map((rec) {
              final records = List<Map<String, dynamic>>.from((rec['records'] as List?) ?? []);
              final hadir = records.where((r) => r['status'] == 'hadir').toList();
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  title: Text('${rec['kelas_nama'] ?? '-'} • ${rec['jurusan'] ?? ''}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: Text('${rec['tanggal']} • Semester ${rec['semester'] ?? '4'} • Hadir: ${hadir.length}/${records.length}'),
                  children: records.map((r) {
                    final status = r['status'] as String? ?? '-';
                    final color = status == 'hadir' ? const Color(0xFF2E7D32) : const Color(0xFFE53935);
                    return ListTile(
                      dense: true,
                      leading: Icon(status == 'hadir' ? Icons.check_circle : Icons.cancel, color: color, size: 18),
                      title: Text(_mhsNama(r['mahasiswa_id'] as String), style: const TextStyle(fontSize: 12)),
                      trailing: Text(status.toUpperCase(), style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
                    );
                  }).toList(),
                ),
              );
            }),
        ]),
      ),
    );
  }
}
