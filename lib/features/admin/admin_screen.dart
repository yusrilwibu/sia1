import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../../core/widgets/app_sidebar.dart';
import '../auth/providers/auth_provider.dart';
import 'user_form_screen.dart';
import 'pages/program_studi_page.dart';
import 'pages/tahun_akademik_page.dart';
import 'pages/ujian_susulan_page.dart';
import 'pages/jadwal_page.dart';
import '../kelas/kelas_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _idx = 0;

  static const _sidebarItems = [
    SidebarItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
    SidebarItem(icon: Icons.school_outlined, activeIcon: Icons.school, label: 'Mahasiswa'),
    SidebarItem(icon: Icons.person_outlined, activeIcon: Icons.person, label: 'Dosen'),
    SidebarItem(icon: Icons.class_outlined, activeIcon: Icons.class_, label: 'Kelola Kelas'),
    SidebarItem(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today, label: 'Kelola Jadwal'),
    SidebarItem(icon: Icons.account_balance_outlined, activeIcon: Icons.account_balance, label: 'Program Studi'),
    SidebarItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month, label: 'Tahun Akademik'),
    SidebarItem(icon: Icons.quiz_outlined, activeIcon: Icons.quiz, label: 'Ujian Susulan'),
    SidebarItem(icon: Icons.settings_outlined, activeIcon: Icons.settings, label: 'Pengaturan'),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AppShell(
      title: 'Admin Panel',
      items: _sidebarItems,
      currentIndex: _idx,
      onIndexChanged: (i) => setState(() => _idx = i),
      userName: auth.nama,
      onLogout: _logout,
      child: _pages[_idx],
    );
  }

  List<Widget> get _pages => [
    const _AdminDashboard(),
    const _UserListPage(role: 'mahasiswa'),
    const _UserListPage(role: 'dosen'),
    const KelasScreen(adminMode: true),
    const JadwalAdminPage(),
    const ProgramStudiPage(),
    const TahunAkademikPage(),
    const UjianSusulanPage(),
    const _SettingsPage(),
  ];

  void _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }
}

// ── Top Bar ──
class _TopBar extends StatelessWidget {
  final AuthProvider auth;
  final VoidCallback onLogout;
  const _TopBar({required this.auth, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(children: [
        const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF1565C0), size: 28),
        const SizedBox(width: 10),
        const Text('Admin Panel', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        const Text(' — STMIK KAPUTAMA', style: TextStyle(fontSize: 14, color: Color(0xFF888888))),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(4)),
          child: Row(children: [
            const Icon(Icons.person, size: 14, color: Color(0xFF1565C0)),
            const SizedBox(width: 5),
            Text(auth.nama, style: const TextStyle(fontSize: 13, color: Color(0xFF1565C0), fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(width: 10),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout, size: 14, color: Color(0xFFE53935)),
          label: const Text('Logout', style: TextStyle(fontSize: 12, color: Color(0xFFE53935))),
          style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFE53935)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
        ),
      ]),
    );
  }
}

// ── Side Nav ──
class _SideNav extends StatelessWidget {
  final int current;
  final void Function(int) onTap;
  const _SideNav({required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      [Icons.dashboard_rounded, 'Dashboard'],
      [Icons.school_rounded, 'Mahasiswa'],
      [Icons.person_rounded, 'Dosen'],
      [Icons.vpn_key_rounded, 'Reset PW'],
      [Icons.settings_rounded, 'Pengaturan'],
    ];
    return Container(
      width: 200,
      color: Colors.white,
      child: Column(
        children: items.asMap().entries.map((e) {
          final isActive = e.key == current;
          return InkWell(
            onTap: () => onTap(e.key),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFFE3F2FD) : Colors.transparent,
                border: Border(left: BorderSide(color: isActive ? const Color(0xFF1565C0) : Colors.transparent, width: 3)),
              ),
              child: Row(children: [
                Icon(e.value[0] as IconData, size: 18, color: isActive ? const Color(0xFF1565C0) : const Color(0xFF666666)),
                const SizedBox(width: 10),
                Text(e.value[1] as String, style: TextStyle(fontSize: 13, fontWeight: isActive ? FontWeight.w600 : FontWeight.normal, color: isActive ? const Color(0xFF1565C0) : const Color(0xFF444444))),
              ]),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Dashboard ──
class _AdminDashboard extends StatefulWidget {
  const _AdminDashboard();
  @override
  State<_AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<_AdminDashboard> {
  int _totalMhs = 0, _totalDosen = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mhs = await DatabaseService().getUsersByRole('mahasiswa');
    final dosen = await DatabaseService().getUsersByRole('dosen');
    if (mounted) setState(() { _totalMhs = mhs.length; _totalDosen = dosen.length; });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final admin = auth.userData;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
          const Text('Selamat datang di Admin Panel STMIK KAPUTAMA', style: TextStyle(fontSize: 13, color: Color(0xFF888888))),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF0D47A1)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const CircleAvatar(radius: 28, backgroundColor: Colors.white24, child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 32)),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Info Admin Pengelola', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text(admin?['nama'] ?? 'Administrator', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${admin?['jabatan'] ?? 'Administrator'} • ${admin?['email'] ?? ''}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                if (admin?['bio'] != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(admin!['bio'] as String, style: const TextStyle(color: Colors.white60, fontSize: 11))),
              ])),
            ]),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12, runSpacing: 12,
            children: [
              _StatCard(icon: Icons.school_rounded, label: 'Total Mahasiswa', value: '$_totalMhs', color: const Color(0xFF1565C0)),
              _StatCard(icon: Icons.person_rounded, label: 'Total Dosen', value: '$_totalDosen', color: const Color(0xFF2E7D32)),
              _StatCard(icon: Icons.menu_book_rounded, label: 'Mata Kuliah', value: '8', color: const Color(0xFF7E57C2)),
              _StatCard(icon: Icons.check_circle_rounded, label: 'Akun Aktif', value: '${_totalMhs + _totalDosen}', color: const Color(0xFF26A69A)),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFDDDDDD))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Panduan Admin', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                const Divider(height: 16),
                ...[
                  'Kelola data mahasiswa dan dosen',
                  'Kelola kelas, jadwal, program studi, dan tahun akademik',
                  'Setujui pengajuan ujian susulan mahasiswa',
                ].map((t) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('• $t', style: const TextStyle(fontSize: 13, color: Color(0xFF444444))),
                )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon; final String label, value; final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFDDDDDD))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 18)),
        const SizedBox(height: 10),
        Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
      ]),
    );
  }
}

// ── User List Page ──
class _UserListPage extends StatefulWidget {
  final String role;
  const _UserListPage({required this.role});
  @override
  State<_UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<_UserListPage> {
  List<Map<String, dynamic>> _users = [];
  String _search = '';
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final users = await DatabaseService().getUsersByRole(widget.role);
    if (mounted) setState(() { _users = users; _loading = false; });
  }

  List<Map<String, dynamic>> get _filtered => _users.where((u) =>
    _search.isEmpty ||
    (u['nama'] as String).toLowerCase().contains(_search.toLowerCase()) ||
    (u['username'] as String).toLowerCase().contains(_search.toLowerCase())
  ).toList();

  @override
  Widget build(BuildContext context) {
    final title = widget.role == 'mahasiswa' ? 'Manajemen Mahasiswa' : 'Manajemen Dosen';
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: Column(children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
            const Spacer(),
            SizedBox(
              width: 200,
              height: 36,
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Cari nama / username...',
                  hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
                  prefixIcon: const Icon(Icons.search, size: 16, color: Color(0xFF999999)),
                  filled: true, fillColor: const Color(0xFFF8F8F8),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => UserFormScreen(role: widget.role)));
                if (result == true) _load();
              },
              icon: const Icon(Icons.add, size: 14),
              label: Text('Tambah ${widget.role == 'mahasiswa' ? 'Mahasiswa' : 'Dosen'}', style: const TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ]),
        ),
        const Divider(height: 1, color: Color(0xFFDDDDDD)),
        if (_loading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else if (_filtered.isEmpty)
          const Expanded(child: Center(child: Text('Tidak ada data', style: TextStyle(color: Color(0xFF888888)))))
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => _UserCard(
                user: _filtered[i],
                role: widget.role,
                onRefresh: _load,
              ),
            ),
          ),
      ]),
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> user;
  final String role;
  final VoidCallback onRefresh;
  const _UserCard({required this.user, required this.role, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final isActive = user['is_active'] == true;
    final color = role == 'mahasiswa' ? const Color(0xFF1565C0) : const Color(0xFF2E7D32);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: isActive ? const Color(0xFFDDDDDD) : const Color(0xFFFFCCCC)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Center(child: Text(_initials(user['nama'] as String), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text(user['nama'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A2E))),
              const SizedBox(width: 8),
              if (!isActive) Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(3)),
                child: const Text('Nonaktif', style: TextStyle(fontSize: 10, color: Color(0xFFE53935), fontWeight: FontWeight.bold)),
              ),
            ]),
            Text('${role == 'mahasiswa' ? 'NPM' : 'Username'}: ${user['username']}  •  ${user['email']}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
            // Password ditampilkan sebagai bintang — admin tidak bisa lihat password asli
            Text('Password: ${DatabaseService.maskPassword(user['password']?.toString() ?? '')}  ${user['password_changed'] == true ? '✓ Sudah diubah' : '⚠ Masih default'}',
                style: TextStyle(fontSize: 10, color: user['password_changed'] == true ? const Color(0xFF2E7D32) : const Color(0xFFE53935))),
            if (role == 'mahasiswa')
              Text('${user['jurusan']} — ${user['kelas']} — Sem. ${user['semester']}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF888888)))
            else
              Text('Mata Kuliah: ${user['mata_kuliah'] ?? '-'}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
          ])),
          // Actions
          Row(mainAxisSize: MainAxisSize.min, children: [
            // Toggle active
            Switch(
              value: isActive,
              activeColor: const Color(0xFF2E7D32),
              onChanged: (v) async {
                await DatabaseService().toggleActive(user['id'] as String, v);
                onRefresh();
              },
            ),
            // Edit
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF1565C0)),
              tooltip: 'Edit',
              onPressed: () async {
                final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => UserFormScreen(role: role, user: user)));
                if (result == true) onRefresh();
              },
            ),
            // Delete
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFE53935)),
              tooltip: 'Hapus',
              onPressed: () => _confirmDelete(context, user),
            ),
          ]),
        ]),
      ),
    );
  }

  String _initials(String nama) {
    final p = nama.trim().split(' ');
    if (p.length >= 2) return '${p[0][0]}${p[1][0]}'.toUpperCase();
    return nama.isNotEmpty ? nama[0].toUpperCase() : 'U';
  }

  void _confirmDelete(BuildContext context, Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Hapus Akun', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: Text('Hapus akun "${user['nama']}"? Tindakan ini tidak bisa dibatalkan.', style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await DatabaseService().deleteUser(user['id'] as String);
              if (context.mounted) {
                Navigator.pop(context);
                onRefresh();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Akun berhasil dihapus'), backgroundColor: Color(0xFFE53935)));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

// ── Settings Page ──
class _SettingsPage extends StatelessWidget {
  const _SettingsPage();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pengaturan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFDDDDDD))),
            child: Column(children: [
              _SettingTile(icon: Icons.info_outline, title: 'Tentang Aplikasi', subtitle: 'E-Learning STMIK KAPUTAMA v1.0.0', onTap: () {}),
              const Divider(height: 1),
              _SettingTile(icon: Icons.restore_rounded, title: 'Reset Database ke Default', subtitle: 'Kembalikan semua data ke pengaturan awal', color: const Color(0xFFE53935),
                onTap: () => _confirmReset(context)),
              const Divider(height: 1),
              _SettingTile(icon: Icons.logout_rounded, title: 'Logout', subtitle: 'Keluar dari Admin Panel', color: const Color(0xFFE53935),
                onTap: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
                }),
            ]),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Reset Database', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Semua perubahan akan hilang dan data dikembalikan ke default. Lanjutkan?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              await DatabaseService().resetToDefault();
              if (context.mounted) { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Database direset ke default'))); }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon; final String title, subtitle; final VoidCallback onTap; final Color? color;
  const _SettingTile({required this.icon, required this.title, required this.subtitle, required this.onTap, this.color});
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: color ?? const Color(0xFF1565C0), size: 20),
    title: Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color ?? const Color(0xFF1A1A2E))),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
    trailing: const Icon(Icons.chevron_right, size: 18, color: Color(0xFF999999)),
    onTap: onTap,
  );
}
