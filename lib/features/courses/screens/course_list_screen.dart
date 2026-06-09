import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/services/database_service.dart';
import '../models/course_model.dart';
import 'course_detail_screen.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});
  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> with AutomaticKeepAliveClientMixin {
  final _searchCtrl = TextEditingController();
  String _search = '';
  String _sortBy = 'Course name';
  String _view = 'Card';
  List<CourseModel> _courses = [];
  bool _loading = true;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final mhsId = context.read<AuthProvider>().userData?['id'] as String? ?? '';
    final approved = await DatabaseService().getApprovedKrsByMahasiswa(mhsId);
    final courses = approved.map((k) => CourseModel(
      id: k['id'] as String? ?? k['kode_mk'] as String? ?? '',
      kode: k['kode_mk'] as String? ?? '',
      nama: k['nama_mk'] as String? ?? '',
      deskripsi: '',
      dosen: '-',
      jurusan: context.read<AuthProvider>().jurusan,
      semester: int.tryParse(context.read<AuthProvider>().semester) ?? 4,
      sks: (k['sks'] as int?) ?? 0,
      progress: 0,
    )).toList();
    if (mounted) setState(() { _courses = courses; _loading = false; });
  }

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<CourseModel> get _filtered => _courses.where((c) =>
    _search.isEmpty ||
    c.nama.toLowerCase().contains(_search.toLowerCase()) ||
    c.kode.toLowerCase().contains(_search.toLowerCase())
  ).toList();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isWide = MediaQuery.of(context).size.width > 700;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF2F2F2);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    if (_loading) {
      return Scaffold(backgroundColor: bg, body: const Center(child: CircularProgressIndicator()));
    }

    if (_courses.isEmpty) {
      return Scaffold(
        backgroundColor: bg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.lock_outline, size: 64, color: textSecondary),
              const SizedBox(height: 16),
              Text('Belum Ada Mata Kuliah', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 8),
              Text('Mata kuliah akan muncul setelah KRS disetujui prodi.', textAlign: TextAlign.center, style: TextStyle(color: textSecondary)),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isWide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My courses', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textPrimary)),
            const SizedBox(height: 4),
            Text('Course overview', style: TextStyle(fontSize: 14, color: textSecondary)),
            const SizedBox(height: 16),

            // Filter bar
            Wrap(
              spacing: 8, runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _DropdownFilter(value: 'All', items: const ['All', 'In progress', 'Future', 'Past'], onChanged: (_) {}, isDark: isDark, cardBg: cardBg, border: border, textPrimary: textPrimary),
                SizedBox(
                  width: 220,
                  height: 36,
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _search = v),
                    style: TextStyle(fontSize: 13, color: textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search',
                      hintStyle: TextStyle(fontSize: 13, color: textSecondary.withOpacity(0.8)),
                      prefixIcon: Icon(Icons.search, size: 16, color: textSecondary),
                      filled: true, fillColor: cardBg,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: border)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: border)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFF1565C0))),
                    ),
                  ),
                ),
                _DropdownFilter(value: _sortBy, items: const ['Course name', 'Last accessed', 'Progress'], onChanged: (v) => setState(() => _sortBy = v!), isDark: isDark, cardBg: cardBg, border: border, textPrimary: textPrimary),
                _DropdownFilter(value: _view, items: const ['Card', 'List', 'Summary'], onChanged: (v) => setState(() => _view = v!), isDark: isDark, cardBg: cardBg, border: border, textPrimary: textPrimary),
              ],
            ),
            const SizedBox(height: 20),

            // Course grid
            _view == 'Card'
                ? GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 3 : 1,
                      childAspectRatio: isWide ? 0.85 : 2.2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => _CourseCard(course: _filtered[i], onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailScreen(course: _filtered[i]))), isDark: isDark, cardBg: cardBg, textPrimary: textPrimary, textSecondary: textSecondary, border: border),
                  )
                : Column(
                    children: _filtered.map((c) => _CourseListTile(course: c, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CourseDetailScreen(course: c))), isDark: isDark, cardBg: cardBg, textPrimary: textPrimary, textSecondary: textSecondary, border: border)).toList(),
                  ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _DropdownFilter extends StatelessWidget {
  final String value;
  final List<String> items;
  final void Function(String?)? onChanged;
  
  // Accept parameters to match the caller signatures
  final bool? isDark;
  final Color? cardBg;
  final Color? border;
  final Color? textPrimary;

  const _DropdownFilter({
    required this.value,
    required this.items,
    this.onChanged,
    this.isDark,
    this.cardBg,
    this.border,
    this.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final dark = isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final bg = cardBg ?? (dark ? const Color(0xFF1A2535) : Colors.white);
    final bd = border ?? (dark ? const Color(0xFF2D3E52) : const Color(0xFFCCCCCC));
    final text = textPrimary ?? (dark ? const Color(0xFFECEFF1) : const Color(0xFF444444));

    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4), border: Border.all(color: bd)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: bg,
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: TextStyle(fontSize: 13, color: text)))).toList(),
          onChanged: onChanged,
          icon: Icon(Icons.arrow_drop_down, size: 18, color: text),
          style: TextStyle(fontSize: 13, color: text),
        ),
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;

  final bool? isDark;
  final Color? cardBg;
  final Color? textPrimary;
  final Color? textSecondary;
  final Color? border;

  const _CourseCard({
    required this.course,
    required this.onTap,
    this.isDark,
    this.cardBg,
    this.textPrimary,
    this.textSecondary,
    this.border,
  });

  Color get _color {
    switch (course.jurusan) {
      case 'KA': return const Color(0xFF7E57C2);
      case 'MI': return const Color(0xFF42A5F5);
      case 'TI': return const Color(0xFF26A69A);
      case 'BD': return const Color(0xFF9575CD);
      case 'SI': return const Color(0xFF78909C);
      default: return const Color(0xFF1565C0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final bg = cardBg ?? (dark ? const Color(0xFF1A2535) : Colors.white);
    final textP = textPrimary ?? (dark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E));
    final textS = textSecondary ?? (dark ? const Color(0xFF90A4AE) : const Color(0xFF666666));
    final bd = border ?? (dark ? const Color(0xFF2D3E52) : const Color(0xFFEEEEEE));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bd),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 6)),
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
              ),
              child: Center(child: Icon(Icons.menu_book, color: Colors.white.withOpacity(0.5), size: 40)),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(course.nama, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1565C0)), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(course.kelas.isNotEmpty ? course.kelas : '${course.jurusan} Kelas A',
                      style: TextStyle(fontSize: 12, color: textS)),
                  if (course.progress > 0) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: course.progress, backgroundColor: bd, color: const Color(0xFF26A69A), minHeight: 4),
                    const SizedBox(height: 2),
                    Text('${(course.progress * 100).toInt()}% complete', style: TextStyle(fontSize: 11, color: textS)),
                  ],
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(icon: Icon(Icons.more_vert, size: 18, color: textS), onPressed: () {}, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseListTile extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onTap;

  final bool? isDark;
  final Color? cardBg;
  final Color? textPrimary;
  final Color? textSecondary;
  final Color? border;

  const _CourseListTile({
    required this.course,
    required this.onTap,
    this.isDark,
    this.cardBg,
    this.textPrimary,
    this.textSecondary,
    this.border,
  });

  Color get _color {
    switch (course.jurusan) {
      case 'KA': return const Color(0xFF7E57C2);
      case 'MI': return const Color(0xFF42A5F5);
      case 'TI': return const Color(0xFF26A69A);
      default: return const Color(0xFF1565C0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final bg = cardBg ?? (dark ? const Color(0xFF1A2535) : Colors.white);
    final textP = textPrimary ?? (dark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E));
    final textS = textSecondary ?? (dark ? const Color(0xFF90A4AE) : const Color(0xFF666666));
    final bd = border ?? (dark ? const Color(0xFF2D3E52) : const Color(0xFFEEEEEE));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: bd),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(width: 54, height: 54, decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.menu_book, color: Colors.white, size: 28)),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course.nama, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1565C0))),
                Text(course.kelas.isNotEmpty ? course.kelas : '${course.jurusan} Kelas A', style: TextStyle(fontSize: 12, color: textS)),
                if (course.progress > 0) ...[
                  const SizedBox(height: 4),
                  LinearProgressIndicator(value: course.progress, backgroundColor: bd, color: const Color(0xFF26A69A), minHeight: 3),
                  Text('${(course.progress * 100).toInt()}% complete', style: TextStyle(fontSize: 10, color: textS)),
                ],
              ],
            )),
            Icon(Icons.more_vert, size: 18, color: textS),
          ],
        ),
      ),
    );
  }
}
