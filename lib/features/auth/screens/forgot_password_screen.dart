import 'package:flutter/material.dart';
import '../../../core/services/database_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  int _step = 1; // 1: Identitas (NPM/Email), 2: Kode Verifikasi, 3: Buat Password Baru, 4: Sukses
  String _identifier = '';
  final _idCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _pwCtrl = TextEditingController();
  final _confirmPwCtrl = TextEditingController();
  bool _loading = false;
  bool _obscurePw = true;
  bool _obscureConfirmPw = true;

  @override
  void dispose() {
    _idCtrl.dispose();
    _codeCtrl.dispose();
    _pwCtrl.dispose();
    _confirmPwCtrl.dispose();
    super.dispose();
  }

  void _showSnackBar(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Future<void> _submitStep1() async {
    final ident = _idCtrl.text.trim();
    if (ident.isEmpty) {
      _showSnackBar('Masukkan NPM atau Email Anda');
      return;
    }
    setState(() => _loading = true);
    
    // Create password reset request inside DatabaseService
    final code = await DatabaseService().createResetRequest(ident);
    setState(() => _loading = false);

    if (code != null) {
      setState(() {
        _identifier = ident;
        _step = 2;
      });
      _showSnackBar('Permintaan reset dikirim! Silakan minta kode ke Admin.', isError: false);
    } else {
      _showSnackBar('NPM atau Email tidak terdaftar!');
    }
  }

  Future<void> _submitStep2() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) {
      _showSnackBar('Masukkan kode reset 6-digit');
      return;
    }
    setState(() => _loading = true);
    final ok = await DatabaseService().verifyResetCode(_identifier, code);
    setState(() => _loading = false);

    if (ok) {
      setState(() {
        _step = 3;
      });
    } else {
      _showSnackBar('Kode reset salah atau tidak berlaku!');
    }
  }

  Future<void> _submitStep3() async {
    final pw = _pwCtrl.text;
    final cpw = _confirmPwCtrl.text;
    if (pw.length < 6) {
      _showSnackBar('Password minimal 6 karakter');
      return;
    }
    if (pw != cpw) {
      _showSnackBar('Konfirmasi password tidak cocok');
      return;
    }
    setState(() => _loading = true);
    final ok = await DatabaseService().completeResetPassword(_identifier, pw);
    setState(() => _loading = false);

    if (ok) {
      setState(() {
        _step = 4;
      });
    } else {
      _showSnackBar('Gagal mengatur ulang password. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF2F2F2);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: cardBg,
        foregroundColor: textPrimary,
        elevation: 0,
        leading: Navigator.canPop(context) ? IconButton(
          icon: Icon(Icons.arrow_back, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ) : null,
        title: const Text('Lost password'),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Divider(height: 1, color: border)),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 8)),
            ],
          ),
          child: _buildCurrentStep(context),
        ),
      ),
    );
  }

  Widget _buildCurrentStep(BuildContext context) {
    switch (_step) {
      case 1: return _buildStep1(context);
      case 2: return _buildStep2(context);
      case 3: return _buildStep3(context);
      case 4: return _buildStep4(context);
      default: return _buildStep1(context);
    }
  }

  Widget _buildStep1(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final fill = isDark ? const Color(0xFF1E2D3D) : const Color(0xFFF9F9F9);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.lock_reset_rounded, size: 48, color: Color(0xFF1565C0)),
        const SizedBox(height: 16),
        Text('Reset Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Masukkan NPM atau email terdaftar Anda di bawah ini.',
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text('NPM / Email', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: _idCtrl,
          style: TextStyle(fontSize: 14, color: textPrimary),
          decoration: InputDecoration(
            hintText: 'Masukkan NPM atau Email...',
            hintStyle: TextStyle(color: textSecondary, fontSize: 13),
            prefixIcon: Icon(Icons.person_outline, size: 18, color: textSecondary),
            filled: true, fillColor: fill,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: _loading ? null : _submitStep1,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Minta Kode Reset', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Kembali ke Login', style: TextStyle(color: Color(0xFF1565C0), fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildStep2(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final fill = isDark ? const Color(0xFF1E2D3D) : const Color(0xFFF9F9F9);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.vpn_key_rounded, size: 48, color: Color(0xFFFF8F00)),
        const SizedBox(height: 16),
        Text('Masukkan Kode Reset', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Kode reset telah dibuat di Admin Panel. Silakan login sebagai Admin (atau minta ke Admin) untuk melihat kodenya.',
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Text('Kode Reset 6-Digit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: _codeCtrl,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary, letterSpacing: 8),
          decoration: InputDecoration(
            hintText: '000000',
            hintStyle: TextStyle(color: textSecondary.withOpacity(0.5), fontSize: 18, letterSpacing: 8),
            counterText: '',
            filled: true, fillColor: fill,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: _loading ? null : _submitStep2,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Verifikasi Kode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => setState(() => _step = 1),
          child: const Text('Ganti NPM / Email', style: TextStyle(color: Color(0xFF666666), fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildStep3(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final fill = isDark ? const Color(0xFF1E2D3D) : const Color(0xFFF9F9F9);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.lock_open_rounded, size: 48, color: Color(0xFF2E7D32)),
        const SizedBox(height: 16),
        Text('Buat Password Baru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Masukkan password baru Anda di bawah ini.',
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        Text('Password Baru', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: _pwCtrl,
          obscureText: _obscurePw,
          style: TextStyle(fontSize: 14, color: textPrimary),
          decoration: InputDecoration(
            hintText: 'Minimal 6 karakter',
            hintStyle: TextStyle(color: textSecondary, fontSize: 13),
            prefixIcon: Icon(Icons.lock_outline, size: 18, color: textSecondary),
            suffixIcon: IconButton(
              icon: Icon(_obscurePw ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: textSecondary),
              onPressed: () => setState(() => _obscurePw = !_obscurePw),
            ),
            filled: true, fillColor: fill,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
          ),
        ),
        const SizedBox(height: 12),
        Text('Konfirmasi Password Baru', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary)),
        const SizedBox(height: 6),
        TextFormField(
          controller: _confirmPwCtrl,
          obscureText: _obscureConfirmPw,
          style: TextStyle(fontSize: 14, color: textPrimary),
          decoration: InputDecoration(
            hintText: 'Ulangi password baru',
            hintStyle: TextStyle(color: textSecondary, fontSize: 13),
            prefixIcon: Icon(Icons.lock_outline, size: 18, color: textSecondary),
            suffixIcon: IconButton(
              icon: Icon(_obscureConfirmPw ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: textSecondary),
              onPressed: () => setState(() => _obscureConfirmPw = !_obscureConfirmPw),
            ),
            filled: true, fillColor: fill,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xFF1565C0), width: 2)),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: _loading ? null : _submitStep3,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: _loading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Simpan Password Baru', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }

  Widget _buildStep4(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle_rounded, size: 56, color: Color(0xFF2E7D32)),
        const SizedBox(height: 16),
        Text('Password Berhasil Diubah!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textPrimary), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text('Password baru Anda telah berhasil disimpan. Silakan login kembali dengan password baru Anda.',
            style: TextStyle(fontSize: 13, color: textSecondary, height: 1.5), textAlign: TextAlign.center),
        const SizedBox(height: 28),
        SizedBox(
          height: 44,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text('Kembali ke Login', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ),
      ],
    );
  }
}
