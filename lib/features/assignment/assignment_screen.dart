import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../auth/providers/auth_provider.dart';
import 'providers/assignment_provider.dart';
import 'screens/create_assignment_screen.dart';

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key});
  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssignmentProvider>().loadData();
    });
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final isDosen = context.watch<AuthProvider>().isDosen;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF2F2F2);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;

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
        title: Text('Assignments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary)),
        bottom: TabBar(
          controller: _tab,
          labelColor: const Color(0xFF1565C0),
          unselectedLabelColor: isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666),
          indicatorColor: const Color(0xFF1565C0),
          tabs: const [Tab(text: 'Active'), Tab(text: 'Submitted/Past'), Tab(text: 'All')],
        ),
      ),
      body: Consumer<AssignmentProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tab,
            children: [
              _AssignmentList(filter: 'active', provider: provider, isDosen: isDosen),
              _AssignmentList(filter: 'past', provider: provider, isDosen: isDosen),
              _AssignmentList(filter: 'all', provider: provider, isDosen: isDosen),
            ],
          );
        },
      ),
      floatingActionButton: isDosen ? FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateAssignmentScreen()));
        },
        backgroundColor: const Color(0xFF1565C0),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Assignment', style: TextStyle(color: Colors.white)),
      ) : null,
    );
  }
}

class _AssignmentList extends StatelessWidget {
  final String filter;
  final AssignmentProvider provider;
  final bool isDosen;

  const _AssignmentList({required this.filter, required this.provider, required this.isDosen});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthProvider>().id;
    final allAssignments = provider.assignments;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFEEEEEE);
    
    List<Map<String, dynamic>> displayed = [];

    for (var a in allAssignments) {
      bool isOverdue = false;
      if (a['deadline'] != null && DateTime.tryParse(a['deadline']) != null) {
        if (DateTime.parse(a['deadline']).isBefore(DateTime.now())) {
          isOverdue = true;
        }
      }

      final sub = provider.getSubmissionForUser(a['id'], userId);
      final isSubmitted = sub != null;

      String status = 'active';
      if (isSubmitted) status = 'past';
      else if (isOverdue) status = 'past';

      if (filter == 'all' || filter == status) {
        displayed.add({
          ...a,
          'isOverdue': isOverdue,
          'isSubmitted': isSubmitted,
          'submission': sub,
        });
      }
    }

    if (displayed.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.assignment_turned_in_outlined, size: 60, color: Color(0xFFCCCCCC)),
        const SizedBox(height: 12),
        Text('No assignments found', style: TextStyle(color: textSecondary)),
      ]));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: displayed.length,
      itemBuilder: (_, i) {
        final t = displayed[i];
        final isSubmitted = t['isSubmitted'] as bool;
        final isOverdue = t['isOverdue'] as bool;
        final deadlineStr = t['deadline'] != null ? DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(t['deadline'])) : '-';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: cardBg, 
            borderRadius: BorderRadius.circular(12), 
            border: Border.all(color: border),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: isSubmitted ? const Color(0xFF2E7D32).withOpacity(0.1) : isOverdue ? const Color(0xFFE53935).withOpacity(0.1) : const Color(0xFF1565C0).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.assignment_rounded,
                        color: isSubmitted ? const Color(0xFF2E7D32) : isOverdue ? const Color(0xFFE53935) : const Color(0xFF1565C0), size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t['judul'] as String, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary)),
                    const SizedBox(height: 4),
                    Text(t['course_name'] as String? ?? 'Course', style: TextStyle(fontSize: 13, color: textSecondary)),
                  ])),
                  if (isOverdue && !isSubmitted) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFE53935).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: const Text('Overdue', style: TextStyle(fontSize: 11, color: Color(0xFFE53935), fontWeight: FontWeight.bold)),
                  ),
                  if (isSubmitted) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF2E7D32).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: const Text('Submitted', style: TextStyle(fontSize: 11, color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
                  ),
                ]),
                if (t['deskripsi'] != null && t['deskripsi'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(t['deskripsi'] as String, style: TextStyle(fontSize: 13, color: textSecondary)),
                ],
                const SizedBox(height: 16),
                Divider(height: 1, color: border),
                const SizedBox(height: 12),
                Row(children: [
                  Icon(Icons.calendar_today_outlined, size: 14, color: textSecondary),
                  const SizedBox(width: 6),
                  Text('Due: $deadlineStr', style: TextStyle(fontSize: 13, color: textSecondary)),
                  const Spacer(),
                  if (!isDosen) ...[
                    if (isSubmitted)
                      Text('Grade: ${t['submission']?['nilai'] ?? '-'}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32)))
                    else
                      ElevatedButton(
                        onPressed: () => _showSubmitDialog(context, t),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                          minimumSize: const Size(0, 36),
                        ),
                        child: const Text('Submit URL'),
                      ),
                  ] else ...[
                    TextButton(
                      onPressed: () => _showSubmissionsBottomSheet(context, provider, t),
                      child: const Text('View Submissions'),
                    )
                  ]
                ]),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSubmissionsBottomSheet(BuildContext context, AssignmentProvider provider, Map<String, dynamic> assignment) {
    final subs = provider.getSubmissionsForAssignment(assignment['id']);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.only(top: 16),
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Expanded(child: Text('Submissions: ${assignment['judul']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text('${subs.length} Total', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
                ),
              ]),
            ),
            const Divider(height: 32),
            Expanded(
              child: subs.isEmpty 
                ? const Center(child: Text('No submissions yet', style: TextStyle(color: Color(0xFF888888))))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: subs.length,
                    separatorBuilder: (_, __) => const Divider(height: 24),
                    itemBuilder: (_, i) {
                      final s = subs[i];
                      final isFile = (s['file_url'] as String).startsWith('local://');
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(color: const Color(0xFFF0F4FF), shape: BoxShape.circle),
                            child: const Icon(Icons.person_outline, color: Color(0xFF1565C0), size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Mahasiswa ID: ${s['mahasiswa_id']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                const SizedBox(height: 4),
                                InkWell(
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Opening ${s['file_url']}')));
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(isFile ? Icons.insert_drive_file : Icons.link, size: 14, color: const Color(0xFF1565C0)),
                                      const SizedBox(width: 4),
                                      Expanded(child: Text(s['file_url'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF1565C0), decoration: TextDecoration.underline), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    ],
                                  ),
                                ),
                                if (s['catatan'] != null && (s['catatan'] as String).isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: const Color(0xFFF8F8F8), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFEEEEEE))),
                                    child: Text('"${s['catatan']}"', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF666666))),
                                  ),
                                ]
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () => _showGradeDialog(context, provider, s),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF1565C0),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              minimumSize: const Size(0, 32),
                              side: const BorderSide(color: Color(0xFF1565C0)),
                              elevation: 0,
                            ),
                            child: Text(s['nilai'] != null ? '${s['nilai']}' : 'Beri Nilai', style: const TextStyle(fontSize: 11)),
                          )
                        ],
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGradeDialog(BuildContext context, AssignmentProvider provider, Map<String, dynamic> submission) {
    final nilaiCtrl = TextEditingController(text: submission['nilai']?.toString() ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Beri Nilai'),
        content: TextField(
          controller: nilaiCtrl,
          decoration: const InputDecoration(labelText: 'Nilai (0-100 atau A/B/C)'),
          keyboardType: TextInputType.text,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              if (nilaiCtrl.text.trim().isEmpty) return;
              await provider.gradeSubmission(submission['id'] as String, nilaiCtrl.text.trim());
              nilaiCtrl.dispose();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nilai berhasil disimpan'), backgroundColor: Color(0xFF2E7D32)));
                Navigator.pop(context);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showSubmitDialog(BuildContext context, Map<String, dynamic> assignment) {
    final urlCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String? selectedFile;
    
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Submit: ${assignment['judul']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Upload File:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    // Simulate file picking delay
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening file picker...')));
                    await Future.delayed(const Duration(seconds: 1));
                    setState(() {
                      selectedFile = 'Tugas_${assignment['judul'].toString().replaceAll(' ', '_')}.pdf';
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFDDDDDD), style: BorderStyle.solid),
                    ),
                    child: Column(
                      children: [
                        Icon(selectedFile != null ? Icons.insert_drive_file : Icons.cloud_upload_outlined, 
                            color: selectedFile != null ? const Color(0xFF1565C0) : const Color(0xFF888888), size: 32),
                        const SizedBox(height: 8),
                        Text(selectedFile ?? 'Tap to browse files', 
                             style: TextStyle(fontSize: 13, color: selectedFile != null ? const Color(0xFF1A1A2E) : const Color(0xFF666666))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Or paste URL link:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: urlCtrl,
                  decoration: InputDecoration(
                    hintText: 'https://...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Notes (Optional):', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Add a comment...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ]),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (urlCtrl.text.trim().isEmpty && selectedFile == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please upload a file or provide a URL')));
                    return;
                  }
                  Navigator.pop(context);
                  
                  final fileUrl = selectedFile != null ? 'local://dummy_path/$selectedFile' : urlCtrl.text.trim();
                  
                  final ok = await context.read<AssignmentProvider>().submitAssignment({
                    'assignment_id': assignment['id'],
                    'mahasiswa_id': context.read<AuthProvider>().id,
                    'file_url': fileUrl,
                    'catatan': noteCtrl.text.trim(),
                    'nilai': null,
                  });
    
                  if (ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Assignment submitted successfully!'), backgroundColor: Color(0xFF2E7D32)));
                  }
                },
                style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: const Text('Submit'),
              ),
            ],
          );
        }
      ),
    );
  }
}
