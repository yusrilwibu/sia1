import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/database_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  static const _siaBlue = Color(0xFF1B3A6B);
  static const _accentBlue = Color(0xFF2196F3);

  late TabController _tab;
  final _mhsUserCtrl = TextEditingController();
  final _mhsPwCtrl = TextEditingController();
  final _dosenUserCtrl = TextEditingController();
  final _dosenPwCtrl = TextEditingController();
  final _prodiUserCtrl = TextEditingController();
  final _prodiPwCtrl = TextEditingController();
  final _adminUserCtrl = TextEditingController();
  final _adminPwCtrl = TextEditingController();
  bool _mhsObscure = true, _dosenObscure = true, _prodiObscure = true, _adminObscure = true;
  List<Map<String, dynamic>> _pengumuman = [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 4, vsync: this);
    _tab.addListener(() => setState(() {}));
    _loadPengumuman();
  }

  Future<void> _loadPengumuman() async {
    final data = await DatabaseService().getPengumuman();
    if (mounted) setState(() => _pengumuman = data);
  }

  @override
  void dispose() {
    _tab.dispose();
    _mhsUserCtrl.dispose();
    _mhsPwCtrl.dispose();
    _dosenUserCtrl.dispose();
    _dosenPwCtrl.dispose();
    _prodiUserCtrl.dispose();
    _prodiPwCtrl.dispose();
    _adminUserCtrl.dispose();
    _adminPwCtrl.dispose();
    super.dispose();
  }

  Future<void> _doLogin(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      _snack('Username dan password wajib diisi', isError: true);
      return;
    }
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(username.trim(), password);
    if (!mounted) return;
    if (ok) {
      final role = auth.role;
      if (role == 'admin') Navigator.pushReplacementNamed(context, '/admin');
      else if (role == 'dosen') Navigator.pushReplacementNamed(context, '/dosen');
      else if (role == 'prodi') Navigator.pushReplacementNamed(context, '/prodi');
      else Navigator.pushReplacementNamed(context, '/home');
    } else {
      _snack(auth.errorMessage ?? 'Username atau password salah', isError: true);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red : const Color(0xFF2E7D32),
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _showAllPengumuman() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(children: [
          Icon(Icons.campaign, color: _accentBlue),
          SizedBox(width: 8),
          Text('Semua Pengumuman', style: TextStyle(fontSize: 16)),
        ]),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              children: _pengumuman.map((p) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F9FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE3F2FD)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['tanggal'] as String? ?? '', style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                  const SizedBox(height: 4),
                  Text(p['judul'] as String? ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(p['isi'] as String? ?? '', style: const TextStyle(fontSize: 12, color: Color(0xFF555555), height: 1.5)),
                ]),
              )).toList(),
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;
    return Scaffold(
      backgroundColor: _siaBlue,
      body: SafeArea(
        child: Column(children: [
          _header(),
          Expanded(
            child: Scrollbar(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: isWide ? 48 : 16, vertical: 16),
                child: isWide ? _wideLayout() : _narrowLayout(),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('© STMIK KAPUTAMA 2026. All Right Reserved.',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ),
        ]),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Row(children: [
        Image.asset(AppConstants.logoPath, width: 56, height: 56,
            errorBuilder: (_, __, ___) => const Icon(Icons.school, color: Colors.white, size: 48)),
        const SizedBox(width: 16),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('STMIK KAPUTAMA', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
          Text('Sistem Informasi Akademik (SIA)', style: TextStyle(color: Colors.white70, fontSize: 13)),
        ]),
      ]),
    );
  }

  Widget _wideLayout() => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: _infoSingkatCard()),
      const SizedBox(width: 24),
      SizedBox(width: 400, child: _loginCard()),
    ],
  );

  Widget _narrowLayout() => Column(children: [
    _infoSingkatCard(),
    const SizedBox(height: 16),
    _loginCard(),
  ]);

  Widget _infoSingkatCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [
          Icon(Icons.campaign, color: _accentBlue, size: 22),
          SizedBox(width: 8),
          Text('Info Singkat', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        ]),
        const Divider(height: 24),
        if (_pengumuman.isEmpty)
          const Text('Belum ada pengumuman.', style: TextStyle(color: Color(0xFF888888), fontSize: 13))
        else
          ..._pengumuman.take(3).map((p) => InkWell(
                onTap: () => _showPengumumanDetail(p),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE8EDF3)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.event, size: 14, color: Color(0xFF888888)),
                      const SizedBox(width: 4),
                      Text(p['tanggal'] as String? ?? '', style: const TextStyle(fontSize: 11, color: Color(0xFF888888))),
                    ]),
                    const SizedBox(height: 6),
                    Text(p['judul'] as String? ?? '', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF333333))),
                    const SizedBox(height: 4),
                    Text(
                      p['isi'] as String? ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
                    ),
                  ]),
                ),
              )),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _pengumuman.isEmpty ? null : _showAllPengumuman,
            child: const Text('Selengkapnya...', style: TextStyle(color: _accentBlue, fontWeight: FontWeight.w600)),
          ),
        ),
      ]),
    );
  }

  void _showPengumumanDetail(Map<String, dynamic> p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(p['judul'] as String? ?? '', style: const TextStyle(fontSize: 15)),
        content: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(p['tanggal'] as String? ?? '', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
            const SizedBox(height: 12),
            Text(p['isi'] as String? ?? '', style: const TextStyle(fontSize: 13, height: 1.6)),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
      ),
    );
  }

  Widget _loginCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: 4,
      shadowColor: Colors.black26,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(0, 24, 0, 8),
          child: Text('Login', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
        ),
        TabBar(
          controller: _tab,
          isScrollable: true,
          labelColor: _accentBlue,
          unselectedLabelColor: const Color(0xFF888888),
          indicatorColor: _accentBlue,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Mahasiswa'),
            Tab(text: 'Dosen'),
            Tab(text: 'Prodi'),
            Tab(text: 'Admin'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 20),
          child: _buildActiveForm(),
        ),
      ]),
    );
  }

  Widget _buildActiveForm() {
    switch (_tab.index) {
      case 0:
        return _LoginForm(
          userCtrl: _mhsUserCtrl, pwCtrl: _mhsPwCtrl, obscure: _mhsObscure,
          onToggle: () => setState(() => _mhsObscure = !_mhsObscure),
          onLogin: () => _doLogin(_mhsUserCtrl.text, _mhsPwCtrl.text),
        );
      case 1:
        return _LoginForm(
          userCtrl: _dosenUserCtrl, pwCtrl: _dosenPwCtrl, obscure: _dosenObscure,
          onToggle: () => setState(() => _dosenObscure = !_dosenObscure),
          onLogin: () => _doLogin(_dosenUserCtrl.text, _dosenPwCtrl.text),
        );
      case 2:
        return _LoginForm(
          userCtrl: _prodiUserCtrl, pwCtrl: _prodiPwCtrl, obscure: _prodiObscure,
          onToggle: () => setState(() => _prodiObscure = !_prodiObscure),
          onLogin: () => _doLogin(_prodiUserCtrl.text, _prodiPwCtrl.text),
          hintUser: 'Username Prodi',
        );
      default:
        return _LoginForm(
          userCtrl: _adminUserCtrl, pwCtrl: _adminPwCtrl, obscure: _adminObscure,
          onToggle: () => setState(() => _adminObscure = !_adminObscure),
          onLogin: () => _doLogin(_adminUserCtrl.text, _adminPwCtrl.text),
        );
    }
  }
}

class _LoginForm extends StatelessWidget {
  final TextEditingController userCtrl, pwCtrl;
  final bool obscure;
  final VoidCallback onToggle, onLogin;
  final String hintUser;

  const _LoginForm({required this.userCtrl, required this.pwCtrl, required this.obscure, required this.onToggle, required this.onLogin, this.hintUser = 'Username / NPM'});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: userCtrl,
          decoration: InputDecoration(
            hintText: hintUser,
            hintStyle: const TextStyle(color: Color(0xFFAAAAAA)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          onSubmitted: (_) => onLogin(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: pwCtrl,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: 'Password',
            hintStyle: const TextStyle(color: Color(0xFFAAAAAA)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
              onPressed: onToggle,
            ),
          ),
          onSubmitted: (_) => onLogin(),
        ),
        const SizedBox(height: 16),
        Consumer<AuthProvider>(
          builder: (_, auth, __) => SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: auth.isLoading ? null : onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 0,
              ),
              child: auth.isLoading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.login, size: 18),
                      SizedBox(width: 8),
                      Text('Login', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    ]),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/forgotPassword'),
            child: const Text('Lupa password?', style: TextStyle(fontSize: 13, color: Color(0xFF666666))),
          ),
        ),
      ],
    );
  }
}
