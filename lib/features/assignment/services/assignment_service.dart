import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AssignmentService {
  static const _assignmentsKey = 'db_assignments';
  static const _submissionsKey = 'db_submissions';

  static final AssignmentService _instance = AssignmentService._();
  factory AssignmentService() => _instance;
  AssignmentService._();

  // ════ INITIAL MOCK DATA ════
  static final List<Map<String, dynamic>> _defaultAssignments = [
    {
      'id': 'a1',
      'course_id': 'c1', // Pemrograman Aplikasi Bergerak
      'course_name': 'Pemrograman Aplikasi Bergerak',
      'judul': 'Penyimpanan Data Lokal',
      'deskripsi': 'Buat aplikasi yang menyimpan data ke SQLite.',
      'deadline': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
    {
      'id': 'a2',
      'course_id': 'c2', // Metodologi Penelitian
      'course_name': 'Metodologi Penelitian',
      'judul': 'UTS Metodologi Penelitian',
      'deskripsi': 'Kerjakan soal UTS di link berikut.',
      'deadline': DateTime.now().add(const Duration(days: 3)).toIso8601String(),
    },
    {
      'id': 'a3',
      'course_id': 'c3', // Pemrograman Berorientasi Objek
      'course_name': 'Pemrograman Berorientasi Objek',
      'judul': 'Tugas OOP — Inheritance',
      'deskripsi': 'Buat 5 class yang menerapkan konsep inheritance.',
      'deadline': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
    },
  ];

  static final List<Map<String, dynamic>> _defaultSubmissions = [];

  // ════ ASSIGNMENTS ════
  Future<List<Map<String, dynamic>>> getAssignments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_assignmentsKey);
    if (raw == null) {
      await prefs.setString(_assignmentsKey, jsonEncode(_defaultAssignments));
      return List<Map<String, dynamic>>.from(_defaultAssignments);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  Future<bool> createAssignment(Map<String, dynamic> data) async {
    final assignments = await getAssignments();
    data['id'] = 'assign_${DateTime.now().millisecondsSinceEpoch}';
    assignments.add(data);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_assignmentsKey, jsonEncode(assignments));
    return true;
  }

  // ════ SUBMISSIONS ════
  Future<List<Map<String, dynamic>>> getSubmissions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_submissionsKey);
    if (raw == null) {
      await prefs.setString(_submissionsKey, jsonEncode(_defaultSubmissions));
      return List<Map<String, dynamic>>.from(_defaultSubmissions);
    }
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  Future<bool> createSubmission(Map<String, dynamic> data) async {
    final submissions = await getSubmissions();
    data['id'] = 'sub_${DateTime.now().millisecondsSinceEpoch}';
    data['submitted_at'] = DateTime.now().toIso8601String();
    
    // Replace if exists for same user and assignment
    final idx = submissions.indexWhere((s) => s['assignment_id'] == data['assignment_id'] && s['mahasiswa_id'] == data['mahasiswa_id']);
    if (idx != -1) {
      submissions[idx] = {...submissions[idx], ...data};
    } else {
      submissions.add(data);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_submissionsKey, jsonEncode(submissions));
    return true;
  }

  Future<bool> gradeSubmission(String submissionId, String nilai) async {
    final submissions = await getSubmissions();
    final idx = submissions.indexWhere((s) => s['id'] == submissionId);
    if (idx == -1) return false;
    submissions[idx] = {...submissions[idx], 'nilai': nilai, 'graded_at': DateTime.now().toIso8601String()};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_submissionsKey, jsonEncode(submissions));
    return true;
  }
}
