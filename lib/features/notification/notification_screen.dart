import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/providers/auth_provider.dart';
import '../courses/screens/course_viewers.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});
  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final List<Map<String, dynamic>> _notifs = [
    {'title': 'Assignment due: Penyimpanan Data Lokal', 'body': 'Pemrograman Aplikasi Bergerak — Due 15 Mei 2026, 23:59', 'time': '5 menit lalu', 'icon': Icons.assignment_late_rounded, 'color': const Color(0xFFE53935), 'read': false},
    {'title': 'New forum post in Metodologi Penelitian', 'body': 'Siti Rahayu posted: "Tips menulis proposal penelitian"', 'time': '1 jam lalu', 'icon': Icons.forum_rounded, 'color': const Color(0xFF1565C0), 'read': false},
    {'title': 'Grade released: Tugas 1', 'body': 'Pemrograman Aplikasi Bergerak — Grade: 85/100', 'time': '3 jam lalu', 'icon': Icons.grade_rounded, 'color': const Color(0xFF2E7D32), 'read': true},
    {'title': 'New material uploaded', 'body': 'Week 3 — Implementasi telah diunggah di PBO', 'time': '1 hari lalu', 'icon': Icons.upload_file_rounded, 'color': const Color(0xFF7E57C2), 'read': true},
    {'title': 'Reminder: UTS Metodologi Penelitian', 'body': 'UTS Senin, 19 Mei 2026 pukul 08:00', 'time': '2 hari lalu', 'icon': Icons.event_rounded, 'color': const Color(0xFFFF8F00), 'read': true},
    {'title': 'Pengumuman Kampus', 'body': 'Libur Nasional — Kampus tutup 1 Juni 2026', 'time': '3 hari lalu', 'icon': Icons.campaign_rounded, 'color': const Color(0xFF1565C0), 'read': true},
  ];

  void _markAllRead() {
    setState(() {
      for (final n in _notifs) n['read'] = true;
    });
  }

  void _showNotificationDetail(BuildContext context, int index) {
    setState(() => _notifs[index]['read'] = true);
    final n = _notifs[index];
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(color: (n['color'] as Color).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
              child: Icon(n['icon'] as IconData, color: n['color'] as Color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('Detail Notifikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n['title'] as String, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
            const SizedBox(height: 8),
            Text(n['body'] as String, style: TextStyle(fontSize: 13, color: textSecondary)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.access_time_filled_rounded, size: 14, color: textSecondary),
                const SizedBox(width: 4),
                Text(n['time'] as String, style: TextStyle(fontSize: 12, color: textSecondary)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup', style: TextStyle(color: textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (index == 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubmittedTaskDetailScreen(
                      title: 'Penyimpanan Data Lokal',
                      courseName: 'Pemrograman Aplikasi Bergerak',
                      score: '-',
                    ),
                  ),
                );
              } else if (index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubmittedTaskDetailScreen(
                      title: 'Tugas 1 — Analisis Kasus',
                      courseName: 'Pemrograman Aplikasi Bergerak',
                      score: '85',
                    ),
                  ),
                );
              } else if (index == 3) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PdfViewerScreen(
                      title: 'Slide Implementasi - Week 3',
                      courseName: 'Pemrograman Berorientasi Objek',
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Membuka detail aktivitas terkait: ${n['title']}'),
                  behavior: SnackBarBehavior.floating,
                ));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Buka Aktivitas', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF2F2F2);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final unreadBg = isDark ? const Color(0xFF1A2744) : const Color(0xFFF0F4FF);
    final unreadBorder = isDark ? const Color(0xFF3D5A8A) : const Color(0xFFBBCCEE);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A2535) : Colors.white,
        foregroundColor: textPrimary,
        elevation: 0,
        leading: Navigator.canPop(context) ? IconButton(
          icon: Icon(Icons.arrow_back, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ) : IconButton(
          icon: Icon(Icons.home_outlined, color: textPrimary),
          onPressed: () {
            final role = context.read<AuthProvider>().role;
            if (role == 'admin') Navigator.pushReplacementNamed(context, '/admin');
            else if (role == 'dosen') Navigator.pushReplacementNamed(context, '/dosen');
            else Navigator.pushReplacementNamed(context, '/home');
          },
        ),
        title: Text('Notifications', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: textPrimary)),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text('Mark all read', style: TextStyle(fontSize: 12, color: Color(0xFF1565C0))),
          ),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Divider(height: 1, color: border)),
      ),
      body: _notifs.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.notifications_none_rounded, size: 60, color: textSecondary),
              const SizedBox(height: 12),
              Text('Tidak ada notifikasi', style: TextStyle(color: textSecondary)),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _notifs.length,
              itemBuilder: (_, i) {
                final n = _notifs[i];
                final read = n['read'] as bool;
                return GestureDetector(
                  onTap: () => _showNotificationDetail(context, i),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: read ? cardBg : unreadBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: read ? border : unreadBorder),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      leading: Container(
                        width: 42, height: 42,
                        decoration: BoxDecoration(color: (n['color'] as Color).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                        child: Icon(n['icon'] as IconData, color: n['color'] as Color, size: 20),
                      ),
                      title: Text(n['title'] as String,
                          style: TextStyle(fontSize: 13, fontWeight: read ? FontWeight.normal : FontWeight.bold, color: textPrimary)),
                      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const SizedBox(height: 2),
                        Text(n['body'] as String, style: TextStyle(fontSize: 12, color: textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text(n['time'] as String, style: TextStyle(fontSize: 11, color: textSecondary.withOpacity(0.7))),
                      ]),
                      trailing: read ? null : Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF1565C0), shape: BoxShape.circle)),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
