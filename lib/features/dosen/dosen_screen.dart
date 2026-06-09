import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/providers/auth_provider.dart';
import '../../core/widgets/app_sidebar.dart';
import '../assignment/assignment_screen.dart';
import '../profile/profile_screen.dart';
import '../materi/materi_screen.dart';
import '../absensi/absensi_screen.dart';
import '../nilai/input_nilai_screen.dart';

class DosenScreen extends StatefulWidget {
  const DosenScreen({super.key});
  @override
  State<DosenScreen> createState() => _DosenScreenState();
}

class _DosenScreenState extends State<DosenScreen> {
  int _idx = 0;

  static const _sidebarItems = [
    SidebarItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'Dashboard'),
    SidebarItem(icon: Icons.upload_file_outlined, activeIcon: Icons.upload_file, label: 'Materi'),
    SidebarItem(icon: Icons.assignment_outlined, activeIcon: Icons.assignment, label: 'Tugas'),
    SidebarItem(icon: Icons.grade_outlined, activeIcon: Icons.grade, label: 'Input Nilai'),
    SidebarItem(icon: Icons.fact_check_outlined, activeIcon: Icons.fact_check, label: 'Absensi'),
    SidebarItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pages = [
      _DosenDashboard(onNavigate: (i) => setState(() => _idx = i)),
      const MateriScreen(),
      const AssignmentScreen(),
      const InputNilaiScreen(),
      const AbsensiScreen(),
      const ProfileScreen(),
    ];
    return AppShell(
      title: 'Portal Dosen',
      accentColor: const Color(0xFF2E7D32),
      items: _sidebarItems,
      currentIndex: _idx,
      onIndexChanged: (i) => setState(() => _idx = i),
      userName: auth.nama,
      roleLabel: 'Dosen',
      onLogout: _logout,
      topBanner: !auth.passwordChanged ? _DosenPwBanner() : null,
      child: pages[_idx],
    );
  }

  void _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }
}

class _DosenPwBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFFFFF3E0),
      child: Row(children: [
        const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF8F00), size: 18),
        const SizedBox(width: 8),
        const Expanded(child: Text('Anda masih menggunakan password default. Segera ganti password.', style: TextStyle(fontSize: 12, color: Color(0xFF795548)))),
        TextButton(onPressed: () => Navigator.pushNamed(context, '/changePassword'), child: const Text('Ganti Password', style: TextStyle(fontSize: 12))),
      ]),
    );
  }
}

class _DosenDashboard extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _DosenDashboard({required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.userData;
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Selamat datang, ${user?['nama']?.toString().split(',').first ?? 'Dosen'}!',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text('Dosen • ${user?['mata_kuliah'] ?? '-'}', style: const TextStyle(color: Color(0xFF888888))),
        const SizedBox(height: 20),
        Wrap(spacing: 12, runSpacing: 12, children: [
          _dashCard(Icons.upload_file, 'Upload Materi', 'Bagikan file ke mahasiswa', const Color(0xFF1565C0), () => onNavigate(1)),
          _dashCard(Icons.assignment, 'Tugas', 'Beri tugas ke mahasiswa', const Color(0xFF7E57C2), () => onNavigate(2)),
          _dashCard(Icons.grade, 'Input Nilai', 'Masukkan nilai akhir', const Color(0xFF2E7D32), () => onNavigate(3)),
          _dashCard(Icons.fact_check, 'Absensi', 'Catat kehadiran per jurusan', const Color(0xFFE65100), () => onNavigate(4)),
        ]),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFDDDDDD))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Panduan Dosen', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('1. Upload materi & beri tugas\n2. Input nilai akhir mahasiswa\n3. Catat absensi per jurusan, kelas & semester\n\nPersetujuan KRS dilakukan oleh Prodi.', style: TextStyle(fontSize: 13, color: Color(0xFF666666), height: 1.6)),
          ]),
        ),
      ]),
    );
  }

  Widget _dashCard(IconData icon, String title, String sub, Color color, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 200,
      padding: const EdgeInsets.all(16),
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
