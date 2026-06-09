import 'package:flutter/material.dart';
import '../models/course_model.dart';
import 'course_viewers.dart';

class CourseDetailScreen extends StatefulWidget {
  final CourseModel course;
  const CourseDetailScreen({super.key, required this.course});
  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() { super.initState(); _tab = TabController(length: 3, vsync: this); }
  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  Color get _color {
    switch (widget.course.jurusan) {
      case 'KA': return const Color(0xFF7E57C2);
      case 'MI': return const Color(0xFF42A5F5);
      case 'TI': return const Color(0xFF26A69A);
      case 'BD': return const Color(0xFF9575CD);
      default: return const Color(0xFF1565C0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.course.nama, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary)),
        bottom: TabBar(
          controller: _tab,
          labelColor: _color,
          unselectedLabelColor: isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666),
          indicatorColor: _color,
          tabs: const [Tab(text: 'Materi'), Tab(text: 'Tugas'), Tab(text: 'Info')],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _MateriTab(color: _color, courseName: widget.course.nama),
          _TugasTab(course: widget.course),
          _InfoTab(course: widget.course, color: _color),
        ],
      ),
    );
  }
}

// ── MATERI TAB ──
class _MateriTab extends StatelessWidget {
  final Color color;
  final String courseName;
  const _MateriTab({required this.color, required this.courseName});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    final weeks = [
      {
        'week': 'Week 1 — Pengantar & Overview',
        'items': [
          {'name': 'Slide Pertemuan 1 - Pengantar', 'type': 'PDF', 'icon': Icons.picture_as_pdf_rounded, 'color': const Color(0xFFE53935), 'done': true, 'size': '2.4 MB'},
          {'name': 'Video Pengantar Mata Kuliah', 'type': 'Video', 'icon': Icons.play_circle_rounded, 'color': const Color(0xFF1565C0), 'done': true, 'size': '45 menit'},
        ],
      },
      {
        'week': 'Week 2 — Konsep Dasar',
        'items': [
          {'name': 'Materi Konsep Dasar', 'type': 'PDF', 'icon': Icons.picture_as_pdf_rounded, 'color': const Color(0xFFE53935), 'done': true, 'size': '3.1 MB'},
          {'name': 'Quiz Pertemuan 2', 'type': 'Quiz', 'icon': Icons.quiz_rounded, 'color': const Color(0xFFFF8F00), 'done': false, 'size': '10 soal'},
        ],
      },
      {
        'week': 'Week 3 — Implementasi',
        'items': [
          {'name': 'Slide Implementasi', 'type': 'PDF', 'icon': Icons.picture_as_pdf_rounded, 'color': const Color(0xFFE53935), 'done': false, 'size': '1.8 MB'},
          {'name': 'Video Tutorial Implementasi', 'type': 'Video', 'icon': Icons.play_circle_rounded, 'color': const Color(0xFF1565C0), 'done': false, 'size': '38 menit'},
          {'name': 'Praktikum 1', 'type': 'Assignment', 'icon': Icons.assignment_rounded, 'color': const Color(0xFF2E7D32), 'done': false, 'size': 'Tugas'},
        ],
      },
      {
        'week': 'Week 4 — Studi Kasus',
        'items': [
          {'name': 'Studi Kasus Lengkap', 'type': 'PDF', 'icon': Icons.picture_as_pdf_rounded, 'color': const Color(0xFFE53935), 'done': false, 'size': '4.2 MB'},
          {'name': 'Tugas Studi Kasus', 'type': 'Assignment', 'icon': Icons.assignment_rounded, 'color': const Color(0xFF2E7D32), 'done': false, 'size': 'Tugas'},
        ],
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: weeks.length,
      itemBuilder: (_, wi) {
        final week = weeks[wi];
        final items = week['items'] as List;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
                ),
                child: Row(children: [
                  Icon(Icons.folder_open_rounded, color: color, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(week['week'] as String, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color))),
                ]),
              ),
              ...items.map((item) {
                final done = item['done'] as bool;
                return ListTile(
                  dense: true,
                  leading: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: (item['color'] as Color).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                    child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 18),
                  ),
                  title: Text(item['name'] as String, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPrimary)),
                  subtitle: Text('${item['type']} • ${item['size']}', style: TextStyle(fontSize: 11, color: textSecondary)),
                  trailing: done
                      ? const Icon(Icons.check_circle, color: Color(0xFF2E7D32), size: 20)
                      : Icon(Icons.open_in_new_rounded, color: color, size: 18),
                  onTap: () => _openItem(context, item, courseName, isDark),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _openItem(BuildContext context, Map item, String courseName, bool isDark) {
    final type = item['type'] as String;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFCCCCCC), borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(children: [
              Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: (item['color'] as Color).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                  child: Icon(item['icon'] as IconData, color: item['color'] as Color, size: 22)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item['name'] as String, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
                Text('$courseName • ${item['type']}', style: TextStyle(fontSize: 12, color: textSecondary)),
              ])),
            ]),
            const SizedBox(height: 20),
            if (type == 'PDF') ...[
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF381C1C) : const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isDark ? const Color(0xFFE53935) : const Color(0xFFE53935).withOpacity(0.3)),
                ),
                child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.picture_as_pdf_rounded, size: 60, color: Color(0xFFE53935)),
                  const SizedBox(height: 8),
                  const Text('Dokumen PDF', style: TextStyle(fontSize: 14, color: Color(0xFFE53935), fontWeight: FontWeight.w600)),
                  Text('Tap tombol di bawah untuk membuka', style: TextStyle(fontSize: 12, color: textSecondary)),
                ])),
              ),
            ] else if (type == 'Video') ...[
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF102A45) : const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isDark ? const Color(0xFF1565C0) : const Color(0xFF1565C0).withOpacity(0.3)),
                ),
                child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.play_circle_rounded, size: 60, color: Color(0xFF1565C0)),
                  const SizedBox(height: 8),
                  const Text('Video Pembelajaran', style: TextStyle(fontSize: 14, color: Color(0xFF1565C0), fontWeight: FontWeight.w600)),
                  Text('Tap tombol di bawah untuk memutar', style: TextStyle(fontSize: 12, color: textSecondary)),
                ])),
              ),
            ] else if (type == 'Quiz') ...[
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF3E2C00) : const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isDark ? const Color(0xFFFF8F00) : const Color(0xFFFF8F00).withOpacity(0.3)),
                ),
                child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.quiz_rounded, size: 60, color: Color(0xFFFF8F00)),
                  const SizedBox(height: 8),
                  const Text('Quiz Online', style: TextStyle(fontSize: 14, color: Color(0xFFFF8F00), fontWeight: FontWeight.w600)),
                  Text('10 soal • Waktu 30 menit', style: TextStyle(fontSize: 12, color: textSecondary)),
                ])),
              ),
            ] else ...[
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B3D21) : const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isDark ? const Color(0xFF2E7D32) : const Color(0xFF2E7D32).withOpacity(0.3)),
                ),
                child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.assignment_rounded, size: 50, color: Color(0xFF2E7D32)),
                  const SizedBox(height: 8),
                  const Text('Tugas / Praktikum', style: TextStyle(fontSize: 14, color: Color(0xFF2E7D32), fontWeight: FontWeight.w600)),
                ])),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  if (type == 'PDF') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PdfViewerScreen(
                          title: item['name'] as String,
                          courseName: courseName,
                        ),
                      ),
                    );
                  } else if (type == 'Video') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VideoPlayerScreen(
                          title: item['name'] as String,
                          courseName: courseName,
                        ),
                      ),
                    );
                  } else if (type == 'Quiz') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizInteractiveScreen(
                          title: item['name'] as String,
                          courseName: courseName,
                        ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Membuka: ${item['name']}'),
                      backgroundColor: item['color'] as Color,
                      behavior: SnackBarBehavior.floating,
                    ));
                  }
                },
                icon: Icon(type == 'PDF' ? Icons.picture_as_pdf_rounded : type == 'Video' ? Icons.play_arrow_rounded : type == 'Quiz' ? Icons.start_rounded : Icons.open_in_new_rounded, size: 18),
                label: Text(type == 'PDF' ? 'Buka PDF' : type == 'Video' ? 'Putar Video' : type == 'Quiz' ? 'Mulai Quiz' : 'Kerjakan Tugas'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: item['color'] as Color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ── TUGAS TAB ──
class _TugasTab extends StatefulWidget {
  final CourseModel course;
  const _TugasTab({required this.course});
  @override
  State<_TugasTab> createState() => _TugasTabState();
}

class _TugasTabState extends State<_TugasTab> {
  final List<Map<String, dynamic>> _tugas = [
    {'title': 'Tugas 1 — Analisis Kasus', 'deadline': '20 Okt 2024, 23:59', 'status': 'submitted', 'nilai': '85', 'overdue': false},
    {'title': 'Penyimpanan Data Lokal', 'deadline': '15 Mei 2026, 23:59', 'status': 'pending', 'nilai': '-', 'overdue': true},
    {'title': 'Tugas 3 — Implementasi', 'deadline': '21 Mei 2026, 23:59', 'status': 'pending', 'nilai': '-', 'overdue': false},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _tugas.length,
      itemBuilder: (_, i) {
        final t = _tugas[i];
        final submitted = t['status'] == 'submitted';
        final overdue = t['overdue'] as bool;
        final statusColor = submitted ? const Color(0xFF2E7D32) : overdue ? const Color(0xFFE53935) : const Color(0xFF1565C0);

        return GestureDetector(
          onTap: submitted ? () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SubmittedTaskDetailScreen(
                  title: t['title'] as String,
                  courseName: widget.course.nama,
                  score: t['nilai'] as String,
                ),
              ),
            );
          } : null,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(width: 40, height: 40,
                      decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                      child: Icon(submitted ? Icons.assignment_turned_in_rounded : Icons.assignment_rounded, color: statusColor, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t['title'] as String, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary)),
                    Text('Due: ${t['deadline']}', style: TextStyle(fontSize: 11, color: textSecondary)),
                  ])),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      submitted ? 'Submitted' : overdue ? 'Overdue' : 'Pending',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
                    ),
                  ),
                ]),
                if (submitted) ...[
                  const SizedBox(height: 8),
                  Divider(height: 1, color: border),
                  const SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.grade_rounded, size: 14, color: const Color(0xFF2E7D32)),
                    const SizedBox(width: 4),
                    Text('Nilai: ${t['nilai']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                    const SizedBox(width: 16),
                    Icon(Icons.check_circle_outline, size: 14, color: const Color(0xFF2E7D32)),
                    const SizedBox(width: 4),
                    Text('Sudah dikumpulkan (Tap untuk detail)', style: TextStyle(fontSize: 12, color: textSecondary)),
                  ]),
                ] else ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: ElevatedButton.icon(
                      onPressed: () => _showSubmitDialog(context, t['title'] as String, i),
                      icon: const Icon(Icons.upload_file_rounded, size: 14),
                      label: const Text('Kumpulkan Tugas', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        );
      },
    );
  }

  void _showSubmitDialog(BuildContext context, String title, int idx) {
    final noteCtrl = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('Kumpulkan: $title', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.attach_file, size: 16),
            label: const Text('Pilih File'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF1565C0),
              side: BorderSide(color: border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: noteCtrl,
            maxLines: 3,
            style: TextStyle(color: textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Catatan (opsional)',
              hintStyle: TextStyle(fontSize: 12, color: textSecondary),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
              contentPadding: const EdgeInsets.all(10),
            ),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: TextStyle(color: textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _tugas[idx]['status'] = 'submitted');
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Tugas berhasil dikumpulkan!'),
                backgroundColor: Color(0xFF2E7D32),
                behavior: SnackBarBehavior.floating,
              ));
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
            child: const Text('Submit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ── INFO TAB ──
class _InfoTab extends StatelessWidget {
  final CourseModel course;
  final Color color;
  const _InfoTab({required this.course, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        _card(cardBg, border, 'Deskripsi', Text(course.deskripsi, style: TextStyle(fontSize: 14, color: textSecondary, height: 1.6))),
        const SizedBox(height: 12),
        _card(cardBg, border, 'Informasi Kelas', Column(children: [
          _row('Kode MK', course.kode, textPrimary, textSecondary),
          _row('Jurusan', course.jurusan, textPrimary, textSecondary),
          _row('Kelas', course.kelas.isNotEmpty ? course.kelas : '${course.jurusan} Kelas A', textPrimary, textSecondary),
          _row('SKS', '${course.sks} SKS', textPrimary, textSecondary),
          _row('Semester', 'Semester ${course.semester}', textPrimary, textSecondary),
          _row('Jadwal', course.jadwal, textPrimary, textSecondary),
          _row('Ruangan', course.ruangan, textPrimary, textSecondary),
        ])),
        const SizedBox(height: 12),
        _card(cardBg, border, 'Dosen Pengampu', Row(children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.person_rounded, color: color, size: 24)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.dosen, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
            Text('Dosen ${course.jurusan}', style: TextStyle(fontSize: 12, color: textSecondary)),
          ])),
        ])),
      ]),
    );
  }

  Widget _card(Color bg, Color border, String title, Widget child) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      const Divider(height: 14),
      child,
    ]),
  );

  IconData _getIconForLabel(String label) {
    switch (label) {
      case 'Kode MK': return Icons.code_rounded;
      case 'Jurusan': return Icons.school_rounded;
      case 'Kelas': return Icons.class_rounded;
      case 'SKS': return Icons.star_rounded;
      case 'Semester': return Icons.calendar_view_day_rounded;
      case 'Jadwal': return Icons.schedule_rounded;
      case 'Ruangan': return Icons.room_rounded;
      default: return Icons.info_outline_rounded;
    }
  }

  Widget _row(String label, String value, Color textPrimary, Color textSecondary) {
    final icon = _getIconForLabel(label);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        SizedBox(width: 90, child: Text(label, style: TextStyle(fontSize: 12, color: textSecondary))),
        const Text(': ', style: TextStyle(color: Colors.grey)),
        Expanded(child: Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textPrimary))),
      ]),
    );
  }
}
