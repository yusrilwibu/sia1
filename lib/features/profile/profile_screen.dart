import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';

String _roleBadgeLabel(String role, String? jurusan) {
  switch (role) {
    case 'dosen': return 'Dosen';
    case 'admin': return 'Administrator';
    case 'prodi': return 'Prodi ${jurusan ?? ''}'.trim();
    case 'mahasiswa': return jurusan ?? 'Mahasiswa';
    default: return role;
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final auth = context.watch<AuthProvider>();
    final user = auth.userData;
    final isWide = MediaQuery.of(context).size.width > 700;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF2F2F2);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    String initials(String nama) {
      final p = nama.trim().split(' ');
      if (p.length >= 2) return '${p[0][0]}${p[1][0]}'.toUpperCase();
      return nama.isNotEmpty ? nama[0].toUpperCase() : 'U';
    }

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textPrimary)),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                icon: const Icon(Icons.edit_outlined, size: 14),
                label: const Text('Edit profile', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1565C0),
                  side: const BorderSide(color: Color(0xFFCCCCCC)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            isWide
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 2, child: _buildUserCard(user, initials, isDark)),
                    const SizedBox(width: 16),
                    Expanded(flex: 3, child: Column(children: [
                      _buildUserDetails(user, isDark),
                      const SizedBox(height: 12),
                      _buildMiscellaneous(context, isDark),
                      const SizedBox(height: 12),
                      _buildReports(context, isDark),
                      const SizedBox(height: 12),
                      _buildSettings(context, isDark),
                    ])),
                  ])
                : Column(children: [
                    _buildUserCard(user, initials, isDark),
                    const SizedBox(height: 12),
                    _buildUserDetails(user, isDark),
                    const SizedBox(height: 12),
                    _buildMiscellaneous(context, isDark),
                    const SizedBox(height: 12),
                    _buildReports(context, isDark),
                    const SizedBox(height: 12),
                    _buildSettings(context, isDark),
                    const SizedBox(height: 12),
                    _buildLogout(context, isDark),
                  ]),
            if (isWide) ...[const SizedBox(height: 12), _buildLogout(context, isDark)],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic>? user, String Function(String) initials, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final nama = user?['nama']?.toString() ?? 'Pengguna';
    final email = user?['email']?.toString() ?? '-';
    final role = user?['role'] as String? ?? 'mahasiswa';
    final badge = _roleBadgeLabel(role, user?['jurusan']?.toString());

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
      child: Column(children: [
        Stack(children: [
          Container(width: 80, height: 80,
              decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), shape: BoxShape.circle),
              child: Center(child: Text(initials(nama), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))))),
          Positioned(
            bottom: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: Color(0xFFEEEEEE), shape: BoxShape.circle),
              child: const Icon(Icons.lock_outline, size: 12, color: Color(0xFF888888)),
            ),
          ),
        ]),
        const SizedBox(height: 6),
        const Text('Foto profil tidak dapat diubah', style: TextStyle(fontSize: 10, color: Color(0xFF999999))),
        const SizedBox(height: 8),
        Text(nama, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
        const SizedBox(height: 4),
        Text(email, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFF1565C0))),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Text(badge, style: const TextStyle(fontSize: 12, color: Color(0xFF1565C0), fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }

  Widget _buildUserDetails(Map<String, dynamic>? user, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('User details', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
        Divider(height: 16, color: border),
        _detailRow('Email', user?['email']?.toString() ?? '-', textPrimary, textSecondary, isLink: true),
        _detailRow(user?['role'] == 'dosen' ? 'Username' : 'NPM', user?['username']?.toString() ?? '-', textPrimary, textSecondary),
        if (user?['role'] == 'dosen') ...[
          _detailRow('Peran', 'Dosen Pengampu', textPrimary, textSecondary),
          _detailRow('Mata Kuliah', user?['mata_kuliah']?.toString() ?? '-', textPrimary, textSecondary),
        ],
        if (user?['role'] == 'prodi') ...[
          _detailRow('Peran', 'Kepala Program Studi', textPrimary, textSecondary),
          _detailRow('Jurusan', user?['jurusan']?.toString() ?? '-', textPrimary, textSecondary),
        ],
        if (user?['role'] == 'mahasiswa') ...[
          _detailRow('Jurusan', user?['jurusan']?.toString() ?? '-', textPrimary, textSecondary),
          _detailRow('Kelas', user?['kelas']?.toString() ?? '-', textPrimary, textSecondary),
          _detailRow('Semester', 'Semester ${user?['semester']?.toString() ?? '-'}', textPrimary, textSecondary),
          _detailRow('Angkatan', user?['angkatan']?.toString() ?? '-', textPrimary, textSecondary),
        ],
        _detailRow('Kota', user?['kota']?.toString() ?? 'Binjai', textPrimary, textSecondary),
        if (user?['role'] == 'mahasiswa')
          _detailRow('Negara', 'Indonesia', textPrimary, textSecondary),
      ]),
    );
  }

  Widget _buildMiscellaneous(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    final items = [
      {'label': 'Blog entries', 'icon': Icons.article_outlined, 'count': '0'},
      {'label': 'Forum posts', 'icon': Icons.forum_outlined, 'count': '3'},
      {'label': 'Forum discussions', 'icon': Icons.chat_outlined, 'count': '5'},
      {'label': 'Learning plans', 'icon': Icons.school_outlined, 'count': '2'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Miscellaneous', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
        Divider(height: 16, color: border),
        ...items.map((item) => InkWell(
          onTap: () => _showMiscellaneousDetail(context, item['label'] as String, isDark),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Icon(item['icon'] as IconData, size: 16, color: const Color(0xFF1565C0)),
              const SizedBox(width: 10),
              Expanded(child: Text(item['label'] as String, style: const TextStyle(fontSize: 13, color: Color(0xFF1565C0)))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: Text(item['count'] as String, style: const TextStyle(fontSize: 11, color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
              ),
            ]),
          ),
        )),
      ]),
    );
  }

  Widget _buildReports(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Reports', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
        Divider(height: 16, color: border),
        InkWell(
          onTap: () => _showBrowserSessions(context, isDark),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Icon(Icons.devices_outlined, size: 16, color: Color(0xFF1565C0)),
              SizedBox(width: 10),
              Expanded(child: Text('Browser sessions', style: TextStyle(fontSize: 13, color: Color(0xFF1565C0)))),
              Icon(Icons.chevron_right, size: 16, color: Color(0xFF999999)),
            ]),
          ),
        ),
        InkWell(
          onTap: () => _showGradesOverview(context, isDark),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Icon(Icons.grade_outlined, size: 16, color: Color(0xFF1565C0)),
              SizedBox(width: 10),
              Expanded(child: Text('Grades overview', style: TextStyle(fontSize: 13, color: Color(0xFF1565C0)))),
              Icon(Icons.chevron_right, size: 16, color: Color(0xFF999999)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _buildSettings(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final auth = context.read<AuthProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Preferences', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
        Divider(height: 16, color: border),
        // Ubah Password
        if (auth.isMahasiswa || auth.isDosen) ...[
          InkWell(
            onTap: () => _showChangePasswordDialog(context, auth, isDark),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                const Icon(Icons.lock_outline, size: 16, color: Color(0xFF1565C0)),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Ubah Password', style: TextStyle(fontSize: 13, color: textPrimary, fontWeight: FontWeight.w500)),
                  if (!auth.passwordChanged)
                    const Text('⚠️ Password masih default (= NPM), segera ubah!',
                        style: TextStyle(fontSize: 11, color: Color(0xFFE53935))),
                ])),
                const Icon(Icons.chevron_right, size: 16, color: Color(0xFF999999)),
              ]),
            ),
          ),
          Divider(height: 1, color: border),
        ],
        // Dark mode toggle
        Row(children: [
          Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, size: 16, color: const Color(0xFF1565C0)),
          const SizedBox(width: 10),
          Expanded(child: Text(isDark ? 'Mode Gelap' : 'Mode Terang', style: TextStyle(fontSize: 13, color: textPrimary))),
          Consumer<ThemeProvider>(
            builder: (_, theme, __) => Switch(
              value: theme.isDark,
              activeColor: const Color(0xFF1565C0),
              onChanged: (_) => theme.toggle(),
            ),
          ),
        ]),
      ]),
    );
  }

  void _showChangePasswordDialog(BuildContext context, AuthProvider auth, bool isDark) {
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          bool newObs = true, confObs = true;
          bool loading = false;

          final sheetBg = isDark ? const Color(0xFF1A2535) : Colors.white;
          final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
          final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF888888);
          final borderColor = isDark ? const Color(0xFF2D3E52) : const Color(0xFFCCCCCC);

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              decoration: BoxDecoration(
                color: sheetBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20)],
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle bar
                  Center(child: Container(
                    width: 36, height: 4,
                    decoration: BoxDecoration(color: borderColor, borderRadius: BorderRadius.circular(2)),
                  )),
                  const SizedBox(height: 16),
                  // Header
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.lock_reset_rounded, color: Color(0xFF1565C0), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Ubah Password', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
                      Text(
                        auth.passwordChanged
                            ? 'Ganti password Anda kapan saja.'
                            : (auth.isDosen ? 'Password default masih "dosen123".' : 'Password default masih NPM Anda.'),
                        style: TextStyle(fontSize: 11, color: textSecondary),
                      ),
                    ])),
                    IconButton(
                      icon: Icon(Icons.close, size: 18, color: textSecondary),
                      onPressed: () => Navigator.pop(ctx),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ]),
                  if (!auth.passwordChanged) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C1810) : const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFFCC80)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.info_outline, color: Color(0xFFFF8F00), size: 14),
                        const SizedBox(width: 8),
                        Expanded(child: Text(
                          '🔒 Admin tidak dapat melihat password Anda setelah diubah.',
                          style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFFFFCC80) : const Color(0xFF795548)),
                        )),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 20),
                  // Password baru
                  _pwSheetField('Password Baru', 'Minimal 6 karakter', newCtrl, newObs,
                      () => setSheetState(() => newObs = !newObs), isDark, borderColor),
                  const SizedBox(height: 12),
                  // Konfirmasi
                  _pwSheetField('Konfirmasi Password', 'Ulangi password baru', confirmCtrl, confObs,
                      () => setSheetState(() => confObs = !confObs), isDark, borderColor),
                  const SizedBox(height: 20),
                  // Tombol simpan
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: loading ? null : () async {
                        if (newCtrl.text != confirmCtrl.text) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Password baru tidak cocok'),
                            backgroundColor: Colors.red,
                            behavior: SnackBarBehavior.floating,
                          ));
                          return;
                        }
                        setSheetState(() => loading = true);
                        final err = await auth.changePassword(newCtrl.text);
                        if (ctx.mounted) {
                          setSheetState(() => loading = false);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Row(children: [
                              Icon(err == null ? Icons.check_circle_rounded : Icons.error_outline,
                                  color: Colors.white, size: 16),
                              const SizedBox(width: 8),
                              Text(err ?? 'Password berhasil diubah!'),
                            ]),
                            backgroundColor: err == null ? const Color(0xFF2E7D32) : Colors.red,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ));
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      child: loading
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Simpan Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _pwSheetField(String label, String hint, TextEditingController ctrl,
      bool obscure, VoidCallback onToggle, bool isDark, Color borderColor) {
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary)),
      const SizedBox(height: 5),
      TextField(
        controller: ctrl,
        obscureText: obscure,
        style: TextStyle(fontSize: 13, color: textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF999999)),
          prefixIcon: const Icon(Icons.lock_outline, size: 16, color: Color(0xFF999999)),
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                size: 16, color: const Color(0xFF999999)),
            onPressed: onToggle,
          ),
          filled: true,
          fillColor: isDark ? const Color(0xFF243044) : const Color(0xFFF8F8F8),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: borderColor)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
        ),
      ),
    ]);
  }

  Widget _buildLogout(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Login activity', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
        Divider(height: 16, color: border),
        Text('Last access: Just now', style: TextStyle(fontSize: 13, color: textPrimary.withOpacity(0.7))),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/login');
            },
            icon: const Icon(Icons.logout, size: 16, color: Color(0xFFE53935)),
            label: const Text('Log out', style: TextStyle(color: Color(0xFFE53935))),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFE53935)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
          ),
        ),
      ]),
    );
  }

  IconData _getIconForLabel(String label) {
    switch (label) {
      case 'Email': return Icons.email_outlined;
      case 'NPM': return Icons.badge_outlined;
      case 'Jurusan': return Icons.school_outlined;
      case 'Kelas': return Icons.class_outlined;
      case 'Semester': return Icons.calendar_today_outlined;
      case 'Angkatan': return Icons.date_range_outlined;
      case 'Kota': return Icons.location_city_outlined;
      case 'Negara': return Icons.public_outlined;
      default: return Icons.info_outline;
    }
  }

  Widget _detailRow(String label, String value, Color textPrimary, Color textSecondary, {bool isLink = false}) {
    final icon = _getIconForLabel(label);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0).withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFF1565C0)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textSecondary)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 13, color: isLink ? const Color(0xFF1565C0) : textPrimary, fontWeight: FontWeight.w500)),
                if (isLink) ...[
                  const SizedBox(height: 2),
                  Text('(Visible to other course participants)', style: TextStyle(fontSize: 10, color: textSecondary)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMiscellaneousDetail(BuildContext context, String label, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    Widget contentWidget;
    if (label == 'Blog entries') {
      final blogs = [
        {'title': 'Tips Sukses UTS Mobile Programming', 'date': '18 Mei 2026'},
        {'title': 'Pengenalan Clean Architecture di Flutter', 'date': '12 Mei 2026'},
      ];
      contentWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...blogs.map((b) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: isDark ? const Color(0xFF243044) : const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(b['title']!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary)),
                  Text(b['date']!, style: TextStyle(fontSize: 10, color: textSecondary)),
                ])),
                const Icon(Icons.chevron_right, size: 16, color: Color(0xFF1565C0)),
              ],
            ),
          )).toList(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, size: 14, color: Colors.white),
              label: const Text('Tulis Blog Baru', style: TextStyle(fontSize: 12, color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0)),
            ),
          )
        ],
      );
    } else if (label == 'Forum posts') {
      final posts = [
        {'title': 'Apakah SQLite cocok untuk skala besar?', 'forum': 'Pemrograman Aplikasi Bergerak', 'date': '1 jam lalu'},
        {'title': 'Kelebihan Metodologi Kuantitatif', 'forum': 'Metodologi Penelitian', 'date': '3 jam lalu'},
      ];
      contentWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: posts.map((p) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: isDark ? const Color(0xFF243044) : const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('"${p['title']}"', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, color: textPrimary)),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(p['forum']!, style: const TextStyle(fontSize: 10, color: Color(0xFF1565C0))),
              Text(p['date']!, style: TextStyle(fontSize: 10, color: textSecondary)),
            ]),
          ]),
        )).toList(),
      );
    } else if (label == 'Forum discussions') {
      final discussions = [
        {'title': 'Diskusi Persiapan Projek UAS MI', 'replies': '14', 'date': 'Kemarin'},
        {'title': 'Kelompok Belajar Flutter Kaputama', 'replies': '28', 'date': '3 hari lalu'},
      ];
      contentWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: discussions.map((d) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: isDark ? const Color(0xFF243044) : const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d['title']!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary)),
                Text('Dibuat: ${d['date']}', style: TextStyle(fontSize: 10, color: textSecondary)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                child: Text('${d['replies']} balasan', style: const TextStyle(fontSize: 10, color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        )).toList(),
      );
    } else {
      // Learning plans
      final plans = [
        {'name': 'Manajemen Informatika Degree Core Plan', 'progress': 0.85},
        {'name': 'Mobile Developer Certification Pathway', 'progress': 0.50},
      ];
      contentWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: plans.map((p) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: isDark ? const Color(0xFF243044) : const Color(0xFFF9F9F9), borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p['name'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textPrimary)),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: p['progress'] as double, color: const Color(0xFF2E7D32), backgroundColor: border, minHeight: 4),
            const SizedBox(height: 2),
            Text('${((p['progress'] as double) * 100).toInt()}% selesai', style: TextStyle(fontSize: 10, color: textSecondary)),
          ]),
        )).toList(),
      );
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              contentWidget,
              const SizedBox(height: 16),
              Divider(color: border, height: 1),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  void _showBrowserSessions(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.devices_rounded, color: Color(0xFF1565C0), size: 22),
            const SizedBox(width: 8),
            Text('Browser Sessions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _sessionTile(Icons.computer_rounded, 'Chrome — Windows 11 Pro', 'Aktif Sekarang', const Color(0xFF2E7D32), 'IP: 180.252.12.87 • Medan', textPrimary, textSecondary),
            const SizedBox(height: 10),
            _sessionTile(Icons.phone_android_rounded, 'Safari — iPhone 15 Pro', 'Terakhir diakses 2 jam lalu', const Color(0xFF1565C0), 'IP: 180.252.14.92 • Binjai', textPrimary, textSecondary),
            const SizedBox(height: 10),
            _sessionTile(Icons.tablet_mac_rounded, 'Chrome — iPad Air', 'Terakhir diakses 3 hari lalu', textSecondary, 'IP: 180.252.15.11 • Binjai', textPrimary, textSecondary),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _sessionTile(IconData icon, String device, String time, Color color, String ip, Color textPrimary, Color textSecondary) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(device, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
                const SizedBox(height: 2),
                Text(ip, style: TextStyle(fontSize: 11, color: textSecondary)),
                const SizedBox(height: 4),
                Text(time, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showGradesOverview(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    final grades = [
      {'matkul': 'Pemrograman Aplikasi Bergerak', 'nilai': '85', 'grade': 'B+'},
      {'matkul': 'Bahasa Inggris Informatika', 'nilai': '90', 'grade': 'A'},
      {'matkul': 'Metodologi Penelitian', 'nilai': '78', 'grade': 'B'},
      {'matkul': 'Pemrograman Berorientasi Objek', 'nilai': '92', 'grade': 'A'},
    ];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.grade_rounded, color: Color(0xFF1565C0), size: 22),
            const SizedBox(width: 8),
            Text('Grades Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
          ],
        ),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: grades.map((g) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF243044) : const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.book_outlined, size: 16, color: Color(0xFF1565C0)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      g['matkul']!,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${g['nilai']} (${g['grade']})',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)),
                    ),
                  ),
                ],
              ),
            )).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}

// Edit Profile Screen
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaCtrl, _emailCtrl, _hpCtrl, _kotaCtrl, _mkCtrl;
  bool _isDosen = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().userData;
    _isDosen = u?['role'] == 'dosen';
    _namaCtrl  = TextEditingController(text: u?['nama']?.toString() ?? '');
    _emailCtrl = TextEditingController(text: u?['email']?.toString() ?? '');
    _hpCtrl    = TextEditingController(text: u?['no_hp']?.toString() ?? '');
    _kotaCtrl  = TextEditingController(text: u?['kota']?.toString() ?? '');
    _mkCtrl    = TextEditingController(text: u?['mata_kuliah']?.toString() ?? '');
  }

  @override
  void dispose() { _namaCtrl.dispose(); _emailCtrl.dispose(); _hpCtrl.dispose(); _kotaCtrl.dispose(); _mkCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: Icon(Icons.arrow_back, color: textPrimary), onPressed: () => Navigator.pop(context)),
        title: Text('Edit Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(children: [
            _buildField('Nama Lengkap', _namaCtrl, Icons.person_outline, isDark),
            const SizedBox(height: 14),
            _buildField('Email', _emailCtrl, Icons.email_outlined, isDark, type: TextInputType.emailAddress),
            const SizedBox(height: 14),
            _buildField('No. HP', _hpCtrl, Icons.phone_outlined, isDark, type: TextInputType.phone),
            const SizedBox(height: 14),
            _buildField('Kota', _kotaCtrl, Icons.location_city_outlined, isDark),
            if (_isDosen) ...[
              const SizedBox(height: 14),
              _buildField('Mata Kuliah', _mkCtrl, Icons.menu_book_outlined, isDark),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 44,
              child: ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final data = {'nama': _namaCtrl.text, 'email': _emailCtrl.text, 'no_hp': _hpCtrl.text, 'kota': _kotaCtrl.text};
                  if (_isDosen) data['mata_kuliah'] = _mkCtrl.text;
                  await context.read<AuthProvider>().updateProfile(data);
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil diperbarui'), backgroundColor: Color(0xFF2E7D32)));
                  }
                },
                child: const Text('Save changes', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, IconData icon, bool isDark, {TextInputType type = TextInputType.text}) {
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
      const SizedBox(height: 5),
      TextFormField(
        controller: ctrl,
        keyboardType: type,
        style: TextStyle(fontSize: 14, color: textPrimary),
        validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, size: 16, color: const Color(0xFF999999)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
        ),
      ),
    ]);
  }
}
