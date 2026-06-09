import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/database_service.dart';
import '../../../core/constants/app_constants.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _userData;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isLoggedIn = false;

  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _isLoggedIn;

  String get role     => _userData?['role']?.toString() ?? '';
  String get nama     => _userData?['nama']?.toString() ?? '';
  String get npm      => _userData?['username']?.toString() ?? '';
  String get email    => _userData?['email']?.toString() ?? '';
  String get jurusan  => _userData?['jurusan']?.toString() ?? '';
  String get kelas    => _userData?['kelas']?.toString() ?? '';
  String get semester => _userData?['semester']?.toString() ?? '';
  String get angkatan => _userData?['angkatan']?.toString() ?? '';
  String get noHp     => _userData?['no_hp']?.toString() ?? '';
  String get kota     => _userData?['kota']?.toString() ?? '';
  String get id       => _userData?['id']?.toString() ?? '';

  /// Apakah user sudah pernah ganti password (bukan default lagi)
  bool get passwordChanged => _userData?['password_changed'] == true;

  bool get isAdmin     => role == 'admin';
  bool get isDosen     => role == 'dosen';
  bool get isMahasiswa => role == 'mahasiswa';
  bool get isProdi     => role == 'prodi';

  String get roleLabel {
    switch (role) {
      case 'admin': return 'Administrator';
      case 'dosen': return 'Dosen';
      case 'prodi': return jurusan == 'ALL' ? 'Program Studi' : 'Prodi $jurusan';
      case 'mahasiswa': return 'Mahasiswa';
      default: return role;
    }
  }

  String get initials {
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nama.isNotEmpty ? nama[0].toUpperCase() : 'U';
  }

  AuthProvider() { _loadFromStorage(); }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(AppConstants.userKey);
      if (raw != null) {
        _userData = Map<String, dynamic>.from(jsonDecode(raw));
        _isLoggedIn = true;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final user = await DatabaseService().login(username, password);
    if (user != null) {
      _userData = user;
      _isLoggedIn = true;
      _isLoading = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, jsonEncode(user));
      await prefs.setBool(AppConstants.isLoggedInKey, true);
      notifyListeners();
      return true;
    }

    _errorMessage = 'Username atau password salah';
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    _userData = null;
    _isLoggedIn = false;
    _errorMessage = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userKey);
      await prefs.setBool(AppConstants.isLoggedInKey, false);
    } catch (_) {}
    notifyListeners();
  }

  Future<bool> register({
    required String npm,
    required String nama,
    required String email,
    required String password,
    required String jurusan,
    required String semester,
    required String angkatan,
    required String noHp,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final ok = await DatabaseService().addUser({
      'id': DatabaseService().generateId('mhs'),
      'username': npm,
      'password': password,
      'password_changed': password != npm,
      'nama': nama,
      'email': email,
      'role': 'mahasiswa',
      'jurusan': jurusan,
      'kelas': '-',
      'semester': semester,
      'angkatan': angkatan,
      'no_hp': noHp,
      'kota': 'Binjai',
      'is_active': true,
    });
    _isLoading = false;
    if (!ok) _errorMessage = 'NPM sudah terdaftar';
    notifyListeners();
    return ok;
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    if (_userData == null) return false;
    _isLoading = true;
    notifyListeners();
    final ok = await DatabaseService().updateUser(id, data);
    if (ok) {
      _userData = {..._userData!, ...data};
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, jsonEncode(_userData));
    }
    _isLoading = false;
    notifyListeners();
    return ok;
  }

  /// Ganti password oleh user sendiri
  Future<String?> changePassword(String newPw) async {
    if (newPw.length < 6) return 'Password minimal 6 karakter';
    if (newPw == npm) return 'Password tidak boleh sama dengan NPM';
    _isLoading = true;
    notifyListeners();

    final ok = await DatabaseService().userChangePassword(id, '', newPw);
    // We pass empty old password because we don't verify old password in this simplified flow.
    if (ok) {
      _userData = {..._userData!, 'password': newPw, 'password_changed': true};
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, jsonEncode(_userData));
      _isLoading = false;
      notifyListeners();
      return null; // sukses
    }

    _isLoading = false;
    notifyListeners();
    return 'Gagal mengganti password';
  }

  Future<void> refreshUserData() async {
    if (id.isEmpty) return;
    final fresh = await DatabaseService().getUserById(id);
    if (fresh != null) {
      _userData = fresh;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userKey, jsonEncode(fresh));
      notifyListeners();
    }
  }

  void clearError() { _errorMessage = null; notifyListeners(); }
}
