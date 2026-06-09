import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_sidebar.dart';
import '../courses/screens/course_list_screen.dart';
import '../profile/profile_screen.dart';
import '../schedule/schedule_screen.dart';
import '../assignment/assignment_screen.dart';
import '../krs/krs_screen.dart';
import '../khs/khs_screen.dart';
import '../angket/angket_screen.dart';
import '../materi/materi_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;

  static const _sidebarItems = [
    SidebarItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Dashboard'),
    SidebarItem(icon: Icons.edit_note_outlined, activeIcon: Icons.edit_note, label: 'KRS'),
    SidebarItem(icon: Icons.grade_outlined, activeIcon: Icons.grade, label: 'KHS'),
    SidebarItem(icon: Icons.rate_review_outlined, activeIcon: Icons.rate_review, label: 'Angket'),
    SidebarItem(icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book, label: 'Mata Kuliah'),
    SidebarItem(icon: Icons.folder_outlined, activeIcon: Icons.folder, label: 'Materi'),
    SidebarItem(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today, label: 'Jadwal'),
    SidebarItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profil'),
  ];

  List<Widget> get _pages => [
    _DashboardPage(onNavigate: (i) => setState(() => _idx = i)),
    const KrsScreen(),
    KhsScreen(onGoToKrs: () => setState(() => _idx = 1)),
    const AngketScreen(),
    const CourseListScreen(),
    const StudentMateriScreen(),
    const ScheduleScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return AppShell(
      title: 'E-Learning',
      items: _sidebarItems,
      currentIndex: _idx,
      onIndexChanged: (i) => setState(() => _idx = i),
      userName: auth.nama,
      roleLabel: auth.roleLabel,
      onLogout: _logout,
      topBanner: !auth.passwordChanged ? _ChangePasswordBanner(isDark: Theme.of(context).brightness == Brightness.dark) : null,
      child: _pages[_idx],
    );
  }

  void _logout() async {
    await context.read<AuthProvider>().logout();
    if (mounted) Navigator.pushReplacementNamed(context, '/login');
  }
}

// ── Clock Widget (jam WIB real-time) ──
class _ClockWidget extends StatefulWidget {
  final bool isDark;
  const _ClockWidget({required this.isDark});
  @override
  State<_ClockWidget> createState() => _ClockWidgetState();
}

class _ClockWidgetState extends State<_ClockWidget> {
  late Timer _timer;
  late DateTime _now;

  DateTime get _wibNow => DateTime.now().toUtc().add(const Duration(hours: 7));

  @override
  void initState() {
    super.initState();
    _now = _wibNow;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = _wibNow);
    });
  }

  @override
  void dispose() { _timer.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    final s = _now.second.toString().padLeft(2, '0');
    final textColor = widget.isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1565C0).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.2)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF1565C0)),
        const SizedBox(width: 4),
        Text('$h:$m:$s WIB', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor)),
      ]),
    );
  }
}

// ── Nav Tab ──
class _NavTab extends StatelessWidget {
  final String label; final bool active, isDark; final VoidCallback onTap;
  const _NavTab({required this.label, required this.active, required this.onTap, required this.isDark});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: active ? const Color(0xFF1565C0) : Colors.transparent, width: 3))),
      child: Text(label, style: TextStyle(fontSize: 13, fontWeight: active ? FontWeight.w600 : FontWeight.normal, color: active ? const Color(0xFF1565C0) : (isDark ? const Color(0xFF90A4AE) : const Color(0xFF444444)))),
    ),
  );
}

// ── Bottom Nav Item ──
class _BottomNavItem extends StatelessWidget {
  final IconData icon, activeIcon; final String label; final int index, current; final bool isDark;
  final void Function(int) onTap;
  const _BottomNavItem({required this.icon, required this.activeIcon, required this.label, required this.index, required this.current, required this.onTap, required this.isDark});
  @override
  Widget build(BuildContext context) {
    final isActive = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(isActive ? activeIcon : icon, color: isActive ? const Color(0xFF1565C0) : (isDark ? const Color(0xFF546E7A) : Colors.grey), size: 22),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: isActive ? FontWeight.w700 : FontWeight.normal, color: isActive ? const Color(0xFF1565C0) : (isDark ? const Color(0xFF546E7A) : Colors.grey))),
        ]),
      ),
    );
  }
}

// ── User Menu ──
class _UserMenuWidget extends StatelessWidget {
  final AuthProvider auth; final bool isDark; final VoidCallback onLogout;
  const _UserMenuWidget({required this.auth, required this.isDark, required this.onLogout});
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      color: isDark ? const Color(0xFF1A2535) : Colors.white,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: const Color(0xFF1565C0), borderRadius: BorderRadius.circular(4)),
        child: Row(children: [
          Text(auth.initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(width: 4),
          const Icon(Icons.arrow_drop_down, color: Colors.white, size: 18),
        ]),
      ),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'profile', child: Row(children: [Icon(Icons.person_outline, size: 16, color: isDark ? const Color(0xFFECEFF1) : const Color(0xFF444444)), const SizedBox(width: 8), Text(auth.nama, style: TextStyle(fontSize: 13, color: isDark ? const Color(0xFFECEFF1) : const Color(0xFF444444)))])),
        const PopupMenuDivider(),
        const PopupMenuItem(value: 'logout', child: Row(children: [Icon(Icons.logout, size: 16, color: Color(0xFFE53935)), SizedBox(width: 8), Text('Log out', style: TextStyle(fontSize: 13, color: Color(0xFFE53935)))])),
      ],
      onSelected: (v) {
        if (v == 'logout') onLogout();
        else if (v == 'profile') Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
      },
    );
  }
}

// ══════════════════════════════════════════
// DASHBOARD PAGE
// ══════════════════════════════════════════
class _DashboardPage extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  const _DashboardPage({required this.onNavigate});
  @override
  State<_DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<_DashboardPage> with AutomaticKeepAliveClientMixin {
  DateTime _calendarMonth = DateTime.now();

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
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Welcome back, ${user?['nama']?.toString().split(' ').first ?? 'Mahasiswa'}!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimary)),
                const SizedBox(width: 8),
                const Icon(Icons.school_rounded, color: Color(0xFF1565C0), size: 22),
              ],
            ),
            const SizedBox(height: 2),
            Text('${user?['kelas']?.toString() ?? '4MI Kelas A'} — Semester ${user?['semester']?.toString() ?? '4'}',
                style: TextStyle(fontSize: 13, color: textSecondary)),
            const SizedBox(height: 16),
            _buildQuickLinks(context, isDark, textPrimary),
            const SizedBox(height: 16),
            isWide
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 3, child: Column(children: [
                      _buildTimeline(context, isDark),
                      const SizedBox(height: 16),
                      _buildCalendar(context, isDark),
                    ])),
                    const SizedBox(width: 16),
                    SizedBox(width: 280, child: _buildRecentCourses(context, isDark)),
                  ])
                : Column(children: [
                    _buildTimeline(context, isDark),
                    const SizedBox(height: 12),
                    _buildRecentCourses(context, isDark),
                    const SizedBox(height: 12),
                    _buildCalendar(context, isDark),
                  ]),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickLinks(BuildContext context, bool isDark, Color textPrimary) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final links = [
      (Icons.edit_note, 'KRS', 1, const Color(0xFF1565C0)),
      (Icons.grade, 'KHS', 2, const Color(0xFF2E7D32)),
      (Icons.rate_review, 'Angket', 3, const Color(0xFF7E57C2)),
      (Icons.menu_book, 'Mata Kuliah', 4, const Color(0xFFE65100)),
      (Icons.calendar_today, 'Jadwal', 6, const Color(0xFF00838F)),
    ];
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: links.map((l) => InkWell(
        onTap: () => widget.onNavigate(l.$3),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(l.$1, size: 18, color: l.$4),
            const SizedBox(width: 6),
            Text(l.$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
          ]),
        ),
      )).toList(),
    );
  }

  Widget _buildTimeline(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);

    final items = [
      {'title': 'Penyimpanan Data Lokal', 'course': 'Pemrograman Aplikasi Bergerak', 'date': 'Jumat, 15 Mei 2026', 'time': '23:59', 'overdue': true, 'icon': Icons.assignment_rounded, 'color': const Color(0xFFE53935)},
      {'title': 'UTS Metodologi Penelitian', 'course': 'Metodologi Penelitian', 'date': 'Senin, 19 Mei 2026', 'time': '08:00', 'overdue': false, 'icon': Icons.quiz_rounded, 'color': const Color(0xFF1565C0)},
      {'title': 'Tugas PBO — Inheritance', 'course': 'Pemrograman Berorientasi Objek', 'date': 'Rabu, 21 Mei 2026', 'time': '23:59', 'overdue': false, 'icon': Icons.code_rounded, 'color': const Color(0xFF2E7D32)},
    ];

    return _MoodleCard(
      title: 'Timeline',
      cardBg: cardBg, border: border, textPrimary: textPrimary,
      child: Column(children: items.map((item) {
        final overdue = item['overdue'] as bool;
        final color = item['color'] as Color;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item['date'] as String, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textSecondary)),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssignmentScreen())),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: isDark ? const Color(0xFF243044) : const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(6), border: Border.all(color: border)),
                child: Row(children: [
                  Text(item['time'] as String, style: TextStyle(fontSize: 11, color: textSecondary, fontWeight: FontWeight.w500)),
                  const SizedBox(width: 10),
                  Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                      child: Icon(item['icon'] as IconData, color: color, size: 16)),
                  const SizedBox(width: 8),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(item['title'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF1565C0)), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (overdue) Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFFE53935), borderRadius: BorderRadius.circular(3)),
                          child: const Text('Overdue', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.bold))),
                    ]),
                    Text(item['course'] as String, style: TextStyle(fontSize: 10, color: textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ])),
                  const SizedBox(width: 6),
                  OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssignmentScreen())),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap, side: BorderSide(color: border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                    child: Text('Submit', style: TextStyle(fontSize: 10, color: textSecondary)),
                  ),
                ]),
              ),
            ),
          ]),
        );
      }).toList()),
    );
  }

  Widget _buildCalendar(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);

    final now = DateTime.now();
        final daysInMonth = DateUtils.getDaysInMonth(_calendarMonth.year, _calendarMonth.month);
    final firstDay = DateTime(_calendarMonth.year, _calendarMonth.month, 1).weekday;
    final monthNames = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final eventDays = [15, 19, 21];

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        if (details.primaryVelocity! > 0) {
          // Swipe right -> previous month
          setState(() => _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1));
        } else if (details.primaryVelocity! < 0) {
          // Swipe left -> next month
          setState(() => _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1));
        }
      },
      child: _MoodleCard(
        title: 'Calendar',
        cardBg: cardBg, border: border, textPrimary: textPrimary,
      action: ElevatedButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScheduleScreen())),
        icon: const Icon(Icons.add, size: 12),
        label: const Text('New event', style: TextStyle(fontSize: 11)),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      child: Column(children: [
        // Month navigation
        Row(children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 20, color: Color(0xFF1565C0)),
            onPressed: () => setState(() => _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1)),
            padding: EdgeInsets.zero, constraints: const BoxConstraints(),
          ),
          Expanded(child: Center(
            child: InkWell(
              onTap: () => _showMonthPicker(context, isDark),
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${monthNames[_calendarMonth.month - 1]} ${_calendarMonth.year}',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, size: 16, color: textSecondary),
                  ],
                ),
              ),
            ),
          )),
          IconButton(
            icon: const Icon(Icons.chevron_right, size: 20, color: Color(0xFF1565C0)),
            onPressed: () => setState(() => _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1)),
            padding: EdgeInsets.zero, constraints: const BoxConstraints(),
          ),
        ]),
        const SizedBox(height: 8),
        Row(children: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'].map((d) =>
            Expanded(child: Center(child: Text(d, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: textSecondary))))).toList()),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1.2),
          itemCount: 42,
          itemBuilder: (_, i) {
            final dayNum = i - (firstDay - 1) + 1;
            if (dayNum < 1 || dayNum > daysInMonth) return const SizedBox();
            final isToday = dayNum == now.day && _calendarMonth.month == now.month && _calendarMonth.year == now.year;
            final hasEvent = eventDays.contains(dayNum) && _calendarMonth.month == now.month;
            return Container(
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: isToday ? const Color(0xFF1565C0) : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('$dayNum', style: TextStyle(fontSize: 11, fontWeight: isToday ? FontWeight.bold : FontWeight.normal, color: isToday ? Colors.white : textPrimary)),
                if (hasEvent) Container(width: 4, height: 4, decoration: BoxDecoration(color: isToday ? Colors.white : const Color(0xFFE53935), shape: BoxShape.circle)),
              ]),
            );
          },
        ),
      ]),
    ));
  }

  void _showMonthPicker(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final monthNames = ['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Pilih Bulan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
        content: SizedBox(
          width: 280,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.8,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 12,
            itemBuilder: (_, i) {
              final isCurrent = _calendarMonth.month == i + 1;
              return InkWell(
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _calendarMonth = DateTime(_calendarMonth.year, i + 1));
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isCurrent ? const Color(0xFF1565C0) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isCurrent ? const Color(0xFF1565C0) : border),
                  ),
                  child: Text(
                    monthNames[i],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                      color: isCurrent ? Colors.white : textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  Widget _buildRecentCourses(BuildContext context, bool isDark) {
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final kelas = context.read<AuthProvider>().userData?['kelas']?.toString() ?? '';

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseService().getApprovedKrsByMahasiswa(mhsId),
      builder: (_, snap) {
        final courses = snap.data ?? [];
        return _MoodleCard(
          title: 'My Courses',
          cardBg: cardBg, border: border, textPrimary: textPrimary,
          action: courses.isNotEmpty ? GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CourseListScreen())),
            child: const Text('View all', style: TextStyle(fontSize: 12, color: Color(0xFF1565C0))),
          ) : null,
          child: courses.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(children: [
                    Icon(Icons.lock_outline, size: 32, color: textSecondary),
                    const SizedBox(height: 8),
                    Text('Belum ada mata kuliah.\nIsi KRS dan tunggu persetujuan prodi.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: textSecondary)),
                  ]),
                )
              : Column(children: courses.take(4).map((c) => InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CourseListScreen())),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: isDark ? const Color(0xFF243044) : const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(6), border: Border.all(color: border)),
                    child: Row(children: [
                      Container(width: 36, height: 36, decoration: BoxDecoration(color: const Color(0xFF1565C0), borderRadius: BorderRadius.circular(6)),
                          child: const Icon(Icons.menu_book, color: Colors.white, size: 18)),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${c['kode_mk']} — ${c['nama_mk']}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text('$kelas • ${c['sks']} SKS', style: TextStyle(fontSize: 10, color: textSecondary)),
                      ])),
                      const Icon(Icons.check_circle, size: 16, color: Color(0xFF2E7D32)),
                    ]),
                  ),
                )).toList()),
        );
      },
    );
  }

}

// ── Reusable Card ──
class _MoodleCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? action;
  final Color cardBg, border, textPrimary;

  const _MoodleCard({required this.title, required this.child, required this.cardBg, required this.border, required this.textPrimary, this.action});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Row(children: [
            Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
            const Spacer(),
            if (action != null) action!,
          ]),
        ),
        Divider(height: 14, color: border),
        Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 14), child: child),
      ]),
    );
  }
}

// ── Banner Ubah Password (tampil di dashboard jika password masih default) ──
// Banner compact — dashboard tetap terlihat, ubah sandi via bottom sheet
class _ChangePasswordBanner extends StatelessWidget {
  final bool isDark;
  const _ChangePasswordBanner({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C1810) : const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? const Color(0xFFE65100).withOpacity(0.5) : const Color(0xFFFFCC80)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_open_rounded, color: Color(0xFFE65100), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Password Anda masih default. Segera ubah untuk keamanan akun.',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? const Color(0xFFFFCC80) : const Color(0xFF8D4E00),
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => _showChangePasswordSheet(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFE65100),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: const BorderSide(color: Color(0xFFE65100)),
              ),
            ),
            child: const Text('Ubah Sandi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ChangePasswordSheet(),
    );
  }
}

// ── Bottom Sheet Ubah Sandi (kecil, tidak menutup dashboard) ──
class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();
  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _loading = false;

  @override
  void dispose() {
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final newPw = _newCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();
    if (newPw.isEmpty || confirm.isEmpty) {
      _snack('Password tidak boleh kosong', Colors.red);
      return;
    }
    if (newPw.length < 6) {
      _snack('Password minimal 6 karakter', Colors.red);
      return;
    }
    if (newPw != confirm) {
      _snack('Konfirmasi password tidak cocok', Colors.red);
      return;
    }
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final error = await auth.changePassword(newPw);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error == null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Row(children: [
          Icon(Icons.check_circle_rounded, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text('Password berhasil diubah!'),
        ]),
        backgroundColor: const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ));
    } else {
      _snack(error, Colors.red);
    }
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFCCCCCC);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
            // Handle
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            // Header
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFE65100).withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.lock_reset_rounded, color: Color(0xFFE65100), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Buat Password Baru', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
                Text('Password default = NPM Anda. Ganti sekarang.',
                    style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFF90A4AE) : const Color(0xFF888888))),
              ])),
              IconButton(
                icon: Icon(Icons.close, size: 18, color: isDark ? const Color(0xFF90A4AE) : const Color(0xFF888888)),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ]),
            const SizedBox(height: 20),
            // Field password baru
            _buildField(context, 'Password Baru', _newCtrl, _obscureNew,
                () => setState(() => _obscureNew = !_obscureNew), isDark, border),
            const SizedBox(height: 12),
            // Field konfirmasi
            _buildField(context, 'Konfirmasi Password', _confirmCtrl, _obscureConfirm,
                () => setState(() => _obscureConfirm = !_obscureConfirm), isDark, border),
            const SizedBox(height: 20),
            // Tombol
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: _loading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Simpan Password', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '🔒 Admin tidak dapat melihat password Anda',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: isDark ? const Color(0xFF546E7A) : const Color(0xFF999999)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(BuildContext context, String label, TextEditingController ctrl,
      bool obscure, VoidCallback onToggle, bool isDark, Color border) {
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary)),
      const SizedBox(height: 5),
      TextField(
        controller: ctrl,
        obscureText: obscure,
        style: TextStyle(fontSize: 13, color: textPrimary),
        decoration: InputDecoration(
          hintText: label == 'Password Baru' ? 'Minimal 6 karakter' : 'Ulangi password baru',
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
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
        ),
      ),
    ]);
  }
}
