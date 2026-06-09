import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _npmController = TextEditingController();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _noHpController = TextEditingController();
  String? _selectedJurusan;
  String? _selectedSemester;
  String _angkatan = DateTime.now().year.toString();
  int _currentStep = 0;

  @override
  void dispose() {
    _npmController.dispose();
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedJurusan == null) {
      _showError('Pilih jurusan terlebih dahulu');
      return;
    }
    if (_selectedSemester == null) {
      _showError('Pilih semester terlebih dahulu');
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.register(
      npm: _npmController.text.trim(),
      nama: _namaController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      jurusan: _selectedJurusan!,
      semester: _selectedSemester!.replaceAll('Semester ', ''),
      angkatan: _angkatan,
      noHp: _noHpController.text.trim(),
    );

    if (success && mounted) {
      _showSuccess('Registrasi berhasil! Silakan login.');
      Navigator.pop(context);
    } else if (mounted && auth.errorMessage != null) {
      _showError(auth.errorMessage!);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Daftar Akun'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        leading: Navigator.canPop(context) ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ) : null,
      ),
      body: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: () {
            if (_currentStep < 2) {
              setState(() => _currentStep++);
            } else {
              _handleRegister();
            }
          },
          onStepCancel: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Consumer<AuthProvider>(
                      builder: (_, auth, __) => CustomButton(
                        text: _currentStep == 2 ? 'Daftar Sekarang' : 'Lanjut',
                        onPressed: details.onStepContinue,
                        isLoading: auth.isLoading,
                        icon: _currentStep == 2
                            ? Icons.check_circle_outline
                            : Icons.arrow_forward,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: _currentStep == 0 ? 'Batal' : 'Kembali',
                      onPressed: details.onStepCancel,
                      isOutlined: true,
                      icon: Icons.arrow_back,
                    ),
                  ),
                ],
              ),
            );
          },
          steps: [
            // Step 1: Data Akun
            Step(
              title: const Text('Data Akun',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('NPM & Password'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Column(
                children: [
                  CustomTextField(
                    label: 'NPM (Nomor Pokok Mahasiswa)',
                    hint: 'Contoh: 2024001001',
                    controller: _npmController,
                    prefixIcon: Icons.badge_outlined,
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'NPM wajib diisi';
                      if (val.length < 8) return 'NPM minimal 8 digit';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Password',
                    hint: 'Minimal 6 karakter',
                    controller: _passwordController,
                    isPassword: true,
                    prefixIcon: Icons.lock_outline,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Password wajib diisi';
                      if (val.length < 6) return 'Password minimal 6 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Konfirmasi Password',
                    hint: 'Ulangi password',
                    controller: _confirmPasswordController,
                    isPassword: true,
                    prefixIcon: Icons.lock_outline,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Konfirmasi password wajib diisi';
                      if (val != _passwordController.text) return 'Password tidak cocok';
                      return null;
                    },
                  ),
                ],
              ),
            ),

            // Step 2: Data Pribadi
            Step(
              title: const Text('Data Pribadi',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Nama & Kontak'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: Column(
                children: [
                  CustomTextField(
                    label: 'Nama Lengkap',
                    hint: 'Sesuai KTP/Ijazah',
                    controller: _namaController,
                    prefixIcon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Nama wajib diisi';
                      if (val.length < 3) return 'Nama minimal 3 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'Email',
                    hint: 'contoh@email.com',
                    controller: _emailController,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Email wajib diisi';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val)) {
                        return 'Format email tidak valid';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    label: 'No. HP / WhatsApp',
                    hint: '08xxxxxxxxxx',
                    controller: _noHpController,
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),

            // Step 3: Data Akademik
            Step(
              title: const Text('Data Akademik',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Jurusan & Semester'),
              isActive: _currentStep >= 2,
              state: StepState.indexed,
              content: Column(
                children: [
                  // Jurusan Dropdown
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jurusan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedJurusan,
                        hint: const Text('Pilih Jurusan'),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.school_outlined, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.grey300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.grey300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.primary, width: 2),
                          ),
                          filled: true,
                          fillColor: AppColors.grey100,
                        ),
                        items: AppConstants.jurusanList.map((j) {
                          return DropdownMenuItem<String>(
                            value: j['kode'] as String,
                            child: Text('${j['kode']} - ${j['nama']}'),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedJurusan = val),
                        validator: (val) => val == null ? 'Pilih jurusan' : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Semester Dropdown
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Semester',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedSemester,
                        hint: const Text('Pilih Semester'),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.grey300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.grey300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.primary, width: 2),
                          ),
                          filled: true,
                          fillColor: AppColors.grey100,
                        ),
                        items: AppConstants.semesterList.map((s) {
                          return DropdownMenuItem<String>(
                            value: s,
                            child: Text(s),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedSemester = val),
                        validator: (val) => val == null ? 'Pilih semester' : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Angkatan
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Angkatan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _angkatan,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.date_range_outlined, size: 20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.grey300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.grey300),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.primary, width: 2),
                          ),
                          filled: true,
                          fillColor: AppColors.grey100,
                        ),
                        items: List.generate(8, (i) {
                          final year = (DateTime.now().year - i).toString();
                          return DropdownMenuItem(value: year, child: Text(year));
                        }),
                        onChanged: (val) => setState(() => _angkatan = val!),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
