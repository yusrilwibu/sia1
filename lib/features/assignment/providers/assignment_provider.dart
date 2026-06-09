import 'package:flutter/material.dart';
import '../services/assignment_service.dart';

class AssignmentProvider extends ChangeNotifier {
  final AssignmentService _service = AssignmentService();

  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _submissions = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get assignments => _assignments;
  List<Map<String, dynamic>> get submissions => _submissions;
  bool get isLoading => _isLoading;

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    _assignments = await _service.getAssignments();
    _submissions = await _service.getSubmissions();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addAssignment(Map<String, dynamic> data) async {
    final success = await _service.createAssignment(data);
    if (success) {
      await loadData();
    }
    return success;
  }

  Future<bool> submitAssignment(Map<String, dynamic> data) async {
    final success = await _service.createSubmission(data);
    if (success) {
      await loadData();
    }
    return success;
  }

  Map<String, dynamic>? getSubmissionForUser(String assignmentId, String userId) {
    try {
      return _submissions.firstWhere(
        (s) => s['assignment_id'] == assignmentId && s['mahasiswa_id'] == userId,
      );
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> getSubmissionsForAssignment(String assignmentId) {
    return _submissions.where((s) => s['assignment_id'] == assignmentId).toList();
  }

  Future<bool> gradeSubmission(String submissionId, String nilai) async {
    final success = await _service.gradeSubmission(submissionId, nilai);
    if (success) await loadData();
    return success;
  }
}
