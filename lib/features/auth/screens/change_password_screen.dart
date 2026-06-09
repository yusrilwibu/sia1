import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _newPwCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _newPwCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final newPw = _newPwCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();

    if (newPw.isEmpty || confirm.isEmpty) {
      _showError('Password tidak boleh kosong');
      return;
    }
    if (newPw.length < 6) {
      _showError('Password minimal 6 karakter');
      return;
    }
    if (newPw != confirm) {
      _showError('Konfirmasi password tidak cocok');
      return;
    }

    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    final error = await auth.changePassword(newPw);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error == null) {
      // Sukses — tampilkan snackbar lalu navigasi
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Password berhasil diubah!'),
          ]),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

      final role = auth.role;
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin');
      } else if (role == 'dosen') {
        Navigator.pushReplacementNamed(context, '/dosen');
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      _showError(error);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(msg)),
        ]),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final npm = auth.npm;
    final nama = auth.nama;
    final isDosen = auth.isDosen;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  const Icon(Icons.lock_reset_rounded, size: 56, color: Color(0xFF1565C0)),
                  const SizedBox(height: 16),
                  Text(
                    'Buat Password Baru',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Halo, ${nama.split(' ').first}!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF888888)),
                  ),
                  const SizedBox(height: 20),

                  // Info banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFFE082)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.info_rounded, color: Color(0xFFFF8F00), size: 16),
                          SizedBox(width: 6),
                          Text('Kenapa harus ganti password?',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFE65100))),
                        ]),
                        const SizedBox(height: 6),
                        Text(
                          isDosen
                              ? 'Password default Anda adalah "dosen123". Demi keamanan akun, silakan buat password baru yang hanya Anda ketahui.'
                              : 'Password default Anda adalah NPM ($npm). Demi keamanan, ganti dengan password baru yang tidak mudah ditebak.',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF795548), height: 1.4),
                        ),
                        const SizedBox(height: 6),
                        const Text('• Admin tidak dapat melihat password Anda',
                            style: TextStyle(fontSize: 11, color: Color(0xFF795548))),
                        const Text('• Password baru minimal 6 karakter',
                            style: TextStyle(fontSize: 11, color: Color(0xFF795548))),
                        if (!isDosen)
                          Text('• Password baru tidak boleh sama dengan NPM ($npm)',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF795548))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Form card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFDDDDDD)),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Password baru
                        const Text('Password Baru',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF444444))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _newPwCtrl,
                          obscureText: _obscureNew,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Minimal 6 karakter',
                            hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 12),
                            prefixIcon: const Icon(Icons.lock_outline, size: 18, color: Color(0xFF999999)),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureNew ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                size: 18, color: const Color(0xFF999999),
                              ),
                              onPressed: () => setState(() => _obscureNew = !_obscureNew),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8F8F8),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Konfirmasi
                        const Text('Konfirmasi Password',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF444444))),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _confirmCtrl,
                          obscureText: _obscureConfirm,
                          style: const TextStyle(fontSize: 14),
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            hintText: 'Ulangi password baru',
                            hintStyle: const TextStyle(color: Color(0xFF999999), fontSize: 12),
                            prefixIcon: const Icon(Icons.lock_outline, size: 18, color: Color(0xFF999999)),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                size: 18, color: const Color(0xFF999999),
                              ),
                              onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF8F8F8),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFFCCCCCC))),
                            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Tombol
                        SizedBox(
                          height: 46,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1565C0),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              elevation: 0,
                            ),
                            child: _isLoading
                                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                                : const Text('Simpan Password Baru',
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    'Password Anda dienkripsi dan tidak dapat dilihat oleh siapapun termasuk admin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 10, color: Color(0xFF999999)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
