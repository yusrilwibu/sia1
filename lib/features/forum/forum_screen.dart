import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/providers/auth_provider.dart';

class ForumScreen extends StatefulWidget {
  const ForumScreen({super.key});
  @override
  State<ForumScreen> createState() => _ForumScreenState();
}

class _ForumScreenState extends State<ForumScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _search = '';

  final _posts = [
    {'title': 'Cara membuat REST API dengan Flutter', 'author': 'Muhammad Yusril Rizky', 'course': 'Pemrograman Aplikasi Bergerak', 'replies': 12, 'time': '2 jam lalu', 'unread': true, 'avatar': 'MY'},
    {'title': 'Perbedaan Abstract Class dan Interface di Java', 'author': 'Ahmad Fauzi', 'course': 'Pemrograman Berorientasi Objek', 'replies': 8, 'time': '5 jam lalu', 'unread': true, 'avatar': 'AF'},
    {'title': 'Tips menulis proposal penelitian yang baik', 'author': 'Siti Rahayu', 'course': 'Metodologi Penelitian', 'replies': 15, 'time': '1 hari lalu', 'unread': false, 'avatar': 'SR'},
    {'title': 'Penggunaan SQLite di Flutter', 'author': 'Deni Kurniawan', 'course': 'Pemrograman Aplikasi Bergerak', 'replies': 6, 'time': '2 hari lalu', 'unread': false, 'avatar': 'DK'},
    {'title': 'Contoh soal UTS Metodologi Penelitian', 'author': 'Rina Marlina', 'course': 'Metodologi Penelitian', 'replies': 20, 'time': '3 hari lalu', 'unread': false, 'avatar': 'RM'},
  ];

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final filtered = _posts.where((p) => _search.isEmpty || (p['title'] as String).toLowerCase().contains(_search.toLowerCase())).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF2F2F2);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: cardBg,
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
        title: Text('Forum Discussions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: ElevatedButton.icon(
                onPressed: () => _showNewPostDialog(context),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('New discussion', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: cardBg,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _search = v),
              style: TextStyle(fontSize: 13, color: textPrimary),
              decoration: InputDecoration(
                hintText: 'Search discussions...',
                hintStyle: TextStyle(fontSize: 13, color: textSecondary),
                prefixIcon: Icon(Icons.search, size: 16, color: textSecondary),
                filled: true, 
                fillColor: isDark ? const Color(0xFF243044) : const Color(0xFFF8F8F8),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: border)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: border)),
              ),
            ),
          ),
          Divider(height: 1, color: border),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final p = filtered[i];
                final unread = p['unread'] as bool;
                final cardBgColor = unread 
                    ? (isDark ? const Color(0xFF1A385C) : const Color(0xFFF0F4FF)) 
                    : cardBg;
                final borderColor = unread 
                    ? (isDark ? const Color(0xFF2E6DAF) : const Color(0xFFBBCCEE)) 
                    : border;

                return GestureDetector(
                  onTap: () => _showPostDetail(context, p),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), shape: BoxShape.circle),
                          child: Center(child: Text(p['avatar'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)))),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['title'] as String, style: TextStyle(fontSize: 14, fontWeight: unread ? FontWeight.bold : FontWeight.w500, color: const Color(0xFF1565C0))),
                            const SizedBox(height: 3),
                            Text('${p['author']} · ${p['course']}', style: TextStyle(fontSize: 11, color: textSecondary)),
                            const SizedBox(height: 4),
                            Row(children: [
                              Icon(Icons.chat_bubble_outline, size: 12, color: textSecondary),
                              const SizedBox(width: 3),
                              Text('${p['replies']} replies', style: TextStyle(fontSize: 11, color: textSecondary)),
                              const SizedBox(width: 12),
                              Icon(Icons.access_time, size: 12, color: textSecondary),
                              const SizedBox(width: 3),
                              Text(p['time'] as String, style: TextStyle(fontSize: 11, color: textSecondary)),
                            ]),
                          ],
                        )),
                        if (unread) Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF1565C0), shape: BoxShape.circle)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showPostDetail(BuildContext context, Map<String, dynamic> post) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7, maxChildSize: 0.95, minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text(post['title'] as String, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 4),
              Text('${post['author']} · ${post['course']}', style: TextStyle(fontSize: 12, color: textSecondary)),
              Divider(height: 20, color: border),
              Text('Diskusi ini membahas topik yang relevan dengan mata kuliah. Silakan berikan pendapat dan pertanyaan Anda.', style: TextStyle(fontSize: 14, color: textSecondary, height: 1.6)),
              const SizedBox(height: 16),
              Text('Replies (0)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
              const SizedBox(height: 8),
              TextField(
                maxLines: 3,
                style: TextStyle(fontSize: 13, color: textPrimary),
                decoration: InputDecoration(
                  hintText: 'Write a reply...',
                  hintStyle: TextStyle(fontSize: 13, color: textSecondary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: border)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: border)),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reply posted!'))); },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
                child: const Text('Post reply', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNewPostDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('New Discussion', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: titleCtrl, decoration: InputDecoration(hintText: 'Subject', border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)), contentPadding: const EdgeInsets.all(10))),
          const SizedBox(height: 10),
          TextField(controller: bodyCtrl, maxLines: 4, decoration: InputDecoration(hintText: 'Message', border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)), contentPadding: const EdgeInsets.all(10))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Discussion posted!'))); },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4))),
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }
}
