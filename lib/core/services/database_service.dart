import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

/// DatabaseService — semua data tersimpan lokal di SharedPreferences
/// Password default mahasiswa = NPM mereka
class DatabaseService {
  static const _usersKey = 'db_users';
  static const _resetRequestsKey = 'db_reset_requests';
  static const _pengumumanKey = 'db_pengumuman';
  static const _programStudiKey = 'db_program_studi';
  static const _tahunAkademikKey = 'db_tahun_akademik';
  static const _kelasKey = 'db_kelas';
  static const _materiKey = 'db_materi';
  static const _krsKey = 'db_krs';
  static const _nilaiKey = 'db_nilai';
  static const _angketKey = 'db_angket';
  static const _absensiKey = 'db_absensi';
  static const _ujianSusulanKey = 'db_ujian_susulan';
  static const _jadwalKey = 'db_jadwal';
  static const _dosenKrsApprovalKey = 'db_dosen_krs_approval';
  static const _prodiKrsOpenKey = 'db_prodi_krs_open';
  static const _dbVersionKey = 'db_version';
  static const _currentDbVersion = 8;

  static final DatabaseService _instance = DatabaseService._();
  factory DatabaseService() => _instance;
  DatabaseService._();

  static String maskPassword(String password) {
    final hash = password.codeUnits.fold(0, (a, b) => a + b) % 9000 + 1000;
    return '••••$hash';
  }

  static final List<Map<String, dynamic>> _defaultUsers = [
    {
      'id': 'admin_1', 'username': 'admin12', 'password': 'admin123', 'password_changed': true,
      'nama': 'Administrator', 'email': 'admin@kaputama.ac.id', 'role': 'admin',
      'jurusan': '-', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081111111111', 'kota': 'Binjai', 'is_active': true,
      'jabatan': 'Kepala Bagian Akademik', 'bio': 'Mengelola sistem informasi akademik STMIK KAPUTAMA.',
    },
    {
      'id': 'dosen_1', 'username': 'dosen12', 'password': 'dosen123', 'password_changed': true,
      'nama': 'M. Rizki, S.Kom, M.Cs', 'email': 'mrizki@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '082222222222', 'kota': 'Binjai', 'mata_kuliah': 'Pemrograman Aplikasi Bergerak', 'is_active': true,
    },
    {
      'id': 'dosen_2', 'username': 'dosen13', 'password': 'dosen123', 'password_changed': true,
      'nama': 'Dr. Budi Santoso, M.Kom', 'email': 'bsantoso@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '083333333333', 'kota': 'Binjai', 'mata_kuliah': 'Metodologi Penelitian', 'is_active': true,
    },
    {
      'id': 'dosen_ext_1', 'username': 'dosen_syahrul', 'password': 'dosen123', 'password_changed': true,
      'nama': 'Drs. H. Syahrul, M.Ag', 'email': 'syahrul@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081200000001', 'kota': 'Binjai', 'mata_kuliah': 'Agama', 'is_active': true,
    },
    {
      'id': 'dosen_ext_2', 'username': 'dosen_siti', 'password': 'dosen123', 'password_changed': true,
      'nama': 'Ir. Siti Aminah, M.T', 'email': 'siti@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081200000002', 'kota': 'Binjai', 'mata_kuliah': 'PBO', 'is_active': true,
    },
    {
      'id': 'dosen_ext_3', 'username': 'dosen_rina', 'password': 'dosen123', 'password_changed': true,
      'nama': 'Dra. Rina Sari, M.Pd', 'email': 'rina@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081200000003', 'kota': 'Binjai', 'mata_kuliah': 'Bahasa Inggris', 'is_active': true,
    },
    {
      'id': 'dosen_ext_4', 'username': 'dosen_ani', 'password': 'dosen123', 'password_changed': true,
      'nama': 'Dra. Ani Kusuma, M.Kom', 'email': 'ani@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081200000004', 'kota': 'Binjai', 'mata_kuliah': 'Sistem Basis Data', 'is_active': true,
    },
    {
      'id': 'dosen_ext_5', 'username': 'dosen_hendra', 'password': 'dosen123', 'password_changed': true,
      'nama': 'Dr. Hendra Wijaya, M.H', 'email': 'hendra@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081200000005', 'kota': 'Binjai', 'mata_kuliah': 'Kewarganegaraan', 'is_active': true,
    },
    {
      'id': 'dosen_ext_6', 'username': 'dosen_fajar', 'password': 'dosen123', 'password_changed': true,
      'nama': 'Dr. Fajar Nugroho, M.Cs', 'email': 'fajar@kaputama.ac.id', 'role': 'dosen',
      'jurusan': 'MI', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081200000006', 'kota': 'Binjai', 'mata_kuliah': 'Jaringan Komputer', 'is_active': true,
    },
    {
      'id': 'prodi_1', 'username': 'prodi12', 'password': 'prodi123', 'password_changed': true,
      'nama': 'Kepala Program Studi', 'email': 'prodi@kaputama.ac.id', 'role': 'prodi',
      'jurusan': 'ALL', 'kelas': '-', 'semester': '-', 'angkatan': '-',
      'no_hp': '081300000001', 'kota': 'Binjai', 'jabatan': 'Kaprodi (Semua Jurusan)', 'is_active': true,
    },
    {
      'id': 'mhs_1', 'username': '24311003', 'password': '24311003', 'password_changed': false,
      'nama': 'Muhammad Yusril Rizky', 'email': '2024MI-24311003@gmail.com', 'role': 'mahasiswa',
      'jurusan': 'MI', 'kelas': '4MI Kelas A', 'semester': '4', 'angkatan': '2024',
      'no_hp': '085678901234', 'kota': 'Binjai', 'is_active': true,
    },
    {
      'id': 'mhs_2', 'username': '24311001', 'password': '24311001', 'password_changed': false,
      'nama': 'Ahmad Fauzi', 'email': '2024MI-24311001@gmail.com', 'role': 'mahasiswa',
      'jurusan': 'MI', 'kelas': '4MI Kelas A', 'semester': '4', 'angkatan': '2024',
      'no_hp': '081234567890', 'kota': 'Binjai', 'is_active': true,
    },
    {
      'id': 'mhs_3', 'username': '24311002', 'password': '24311002', 'password_changed': false,
      'nama': 'Siti Rahayu', 'email': '2024MI-24311002@gmail.com', 'role': 'mahasiswa',
      'jurusan': 'MI', 'kelas': '4MI Kelas A', 'semester': '4', 'angkatan': '2024',
      'no_hp': '082345678901', 'kota': 'Binjai', 'is_active': true,
    },
    {
      'id': 'mhs_4', 'username': '24311004', 'password': '24311004', 'password_changed': false,
      'nama': 'Rina Marlina', 'email': '2024MI-24311004@gmail.com', 'role': 'mahasiswa',
      'jurusan': 'BD', 'kelas': '4BD Kelas A', 'semester': '4', 'angkatan': '2024',
      'no_hp': '083456789012', 'kota': 'Binjai', 'is_active': true,
    },
    {
      'id': 'mhs_5', 'username': '24311005', 'password': '24311005', 'password_changed': false,
      'nama': 'Deni Kurniawan', 'email': '2024SI-24311005@gmail.com', 'role': 'mahasiswa',
      'jurusan': 'SI', 'kelas': '4SI Kelas A', 'semester': '4', 'angkatan': '2024',
      'no_hp': '084567890123', 'kota': 'Binjai', 'is_active': true,
    },
    {
      'id': 'mhs_6', 'username': '24311006', 'password': '24311006', 'password_changed': false,
      'nama': 'Budi Pratama', 'email': '2024KA-24311006@gmail.com', 'role': 'mahasiswa',
      'jurusan': 'KA', 'kelas': '4KA Kelas A', 'semester': '4', 'angkatan': '2024',
      'no_hp': '085678901235', 'kota': 'Binjai', 'is_active': true,
    },
    {
      'id': 'mhs_7', 'username': '24311007', 'password': '24311007', 'password_changed': false,
      'nama': 'Andi Saputra', 'email': '2024KA-24311007@gmail.com', 'role': 'mahasiswa',
      'jurusan': 'KA', 'kelas': '4KA Kelas A', 'semester': '4', 'angkatan': '2024',
      'no_hp': '085678901236', 'kota': 'Binjai', 'is_active': true,
    },
  ];

  static final List<Map<String, dynamic>> _defaultPengumuman = [
    {
      'id': 'p1', 'tanggal': '09 Juni 2026',
      'judul': 'Pengisian KRS Semester Genap 2025/2026',
      'isi': 'Batas akhir pengisian KRS semester genap adalah 20 Juni 2026. Mahasiswa wajib mengambil minimal 6 mata kuliah (18-24 SKS). Hubungi dosen wali jika ada kendala.',
    },
    {
      'id': 'p2', 'tanggal': '07 Juni 2026',
      'judul': 'Jadwal Ujian Tengah Semester (UTS)',
      'isi': 'UTS dilaksanakan 16–27 Juni 2026. Mahasiswa wajib membawa KRS cetak (dengan barcode) dan kartu mahasiswa. Cetak KRS melalui menu KRS di portal.',
    },
    {
      'id': 'p3', 'tanggal': '05 Juni 2026',
      'judul': 'Wajib Isi Angket Dosen Sebelum Lihat KHS',
      'isi': 'Sesuai kebijakan akademik, mahasiswa harus menyelesaikan angket evaluasi dosen pengampu sebelum KHS dapat diakses.',
    },
    {
      'id': 'p4', 'tanggal': '01 Juni 2026',
      'judul': 'Libur Nasional Hari Lahir Pancasila',
      'isi': 'Kampus tutup pada 1 Juni 2026. Perkuliahan dilanjutkan 2 Juni 2026 sesuai jadwal.',
    },
  ];

  static final List<Map<String, dynamic>> _defaultProgramStudi = [
    {'id': 'ps1', 'kode': 'MI', 'nama': 'Manajemen Informatika', 'akreditasi': 'B', 'ketua': 'Dr. Ahmad, M.Kom'},
    {'id': 'ps2', 'kode': 'TI', 'nama': 'Teknik Informatika', 'akreditasi': 'B', 'ketua': 'Prof. Siti, M.T'},
    {'id': 'ps3', 'kode': 'SI', 'nama': 'Sistem Informasi', 'akreditasi': 'B', 'ketua': 'Budi Santoso, M.Kom'},
    {'id': 'ps4', 'kode': 'BD', 'nama': 'Bisnis Digital', 'akreditasi': 'C', 'ketua': 'Rina Wati, S.Kom'},
    {'id': 'ps5', 'kode': 'KA', 'nama': 'Komputerisasi Akuntansi', 'akreditasi': 'B', 'ketua': 'Agus Wijaya, M.Ak'},
  ];

  static final List<Map<String, dynamic>> _defaultJadwal = [
    {'id': 'j1', 'hari': 0, 'matkul': 'Agama', 'kode': 'MI401', 'jam': '08:00 – 09:40', 'ruangan': 'Ruang 101', 'dosen_id': 'dosen_ext_1', 'dosen_nama': 'Drs. H. Syahrul, M.Ag', 'color_hex': '7E57C2'},
    {'id': 'j2', 'hari': 0, 'matkul': 'Pemrograman Berorientasi Objek', 'kode': 'MI406', 'jam': '13:00 – 15:30', 'ruangan': 'Lab Komputer 2', 'dosen_id': 'dosen_ext_2', 'dosen_nama': 'Ir. Siti Aminah, M.T', 'color_hex': '78909C'},
    {'id': 'j3', 'hari': 1, 'matkul': 'Bahasa Inggris Informatika', 'kode': 'MI402', 'jam': '10:00 – 11:40', 'ruangan': 'Ruang 102', 'dosen_id': 'dosen_ext_3', 'dosen_nama': 'Dra. Rina Sari, M.Pd', 'color_hex': '42A5F5'},
    {'id': 'j4', 'hari': 1, 'matkul': 'Sistem Basis Data', 'kode': 'MI407', 'jam': '13:00 – 15:30', 'ruangan': 'Lab Komputer 3', 'dosen_id': 'dosen_ext_4', 'dosen_nama': 'Dra. Ani Kusuma, M.Kom', 'color_hex': '26A69A'},
    {'id': 'j5', 'hari': 2, 'matkul': 'Kewarganegaraan', 'kode': 'MI403', 'jam': '08:00 – 09:40', 'ruangan': 'Ruang 103', 'dosen_id': 'dosen_ext_5', 'dosen_nama': 'Dr. Hendra Wijaya, M.H', 'color_hex': '9575CD'},
    {'id': 'j6', 'hari': 2, 'matkul': 'Jaringan Komputer', 'kode': 'MI408', 'jam': '13:00 – 15:30', 'ruangan': 'Lab Jaringan', 'dosen_id': 'dosen_ext_6', 'dosen_nama': 'Dr. Fajar Nugroho, M.Cs', 'color_hex': '1565C0'},
    {'id': 'j7', 'hari': 3, 'matkul': 'Metodologi Penelitian', 'kode': 'MI404', 'jam': '10:00 – 12:30', 'ruangan': 'Ruang 201', 'dosen_id': 'dosen_2', 'dosen_nama': 'Dr. Budi Santoso, M.Kom', 'color_hex': 'BDBDBD'},
    {'id': 'j8', 'hari': 4, 'matkul': 'Pemrograman Aplikasi Bergerak', 'kode': 'MI405', 'jam': '08:00 – 10:30', 'ruangan': 'Lab Komputer 1', 'dosen_id': 'dosen_1', 'dosen_nama': 'M. Rizki, S.Kom, M.Cs', 'color_hex': '26A69A'},
  ];

  static final List<Map<String, dynamic>> _defaultTahunAkademik = [
    {'id': 'ta1', 'tahun': '2025/2026', 'semester': 'Ganjil', 'status': 'selesai', 'mulai': '2025-09-01', 'selesai': '2026-01-31'},
    {'id': 'ta2', 'tahun': '2025/2026', 'semester': 'Genap', 'status': 'aktif', 'mulai': '2026-02-01', 'selesai': '2026-06-30'},
  ];

  static final List<Map<String, dynamic>> _defaultKelas = [
    {
      'id': 'kelas_1', 'nama': '4MI Kelas A', 'jurusan': 'MI', 'semester': '4',
      'dosen_id': 'dosen_1', 'mahasiswa_ids': ['mhs_1', 'mhs_2', 'mhs_3'],
      'mata_kuliah': [
        {'kode': 'MI405', 'nama': 'Pemrograman Aplikasi Bergerak', 'sks': 3},
        {'kode': 'MI406', 'nama': 'Pemrograman Berorientasi Objek', 'sks': 3},
        {'kode': 'MI407', 'nama': 'Sistem Basis Data', 'sks': 3},
        {'kode': 'MI408', 'nama': 'Jaringan Komputer', 'sks': 3},
        {'kode': 'MI402', 'nama': 'Bahasa Inggris Informatika', 'sks': 2},
        {'kode': 'MI404', 'nama': 'Metodologi Penelitian', 'sks': 3},
        {'kode': 'MI401', 'nama': 'Agama', 'sks': 2},
        {'kode': 'MI403', 'nama': 'Kewarganegaraan', 'sks': 2},
      ],
    },
    {
      'id': 'kelas_2', 'nama': '4MI Kelas B', 'jurusan': 'MI', 'semester': '4',
      'dosen_id': 'dosen_2', 'mahasiswa_ids': [],
      'mata_kuliah': [
        {'kode': 'MP', 'nama': 'Metodologi Penelitian', 'sks': 3},
      ],
    },
    {
      'id': 'kelas_bd', 'nama': '4BD Kelas A', 'jurusan': 'BD', 'semester': '4',
      'dosen_id': 'dosen_1', 'mahasiswa_ids': ['mhs_4'],
      'mata_kuliah': [
        {'kode': 'BD401', 'nama': 'Digital Marketing', 'sks': 3},
        {'kode': 'BD402', 'nama': 'E-Commerce', 'sks': 3},
        {'kode': 'BD403', 'nama': 'Analisis Bisnis', 'sks': 3},
        {'kode': 'BD404', 'nama': 'Kewirausahaan Digital', 'sks': 2},
        {'kode': 'BD405', 'nama': 'Statistika Bisnis', 'sks': 3},
        {'kode': 'BD406', 'nama': 'Manajemen Proyek', 'sks': 3},
      ],
    },
    {
      'id': 'kelas_si', 'nama': '4SI Kelas A', 'jurusan': 'SI', 'semester': '4',
      'dosen_id': 'dosen_2', 'mahasiswa_ids': ['mhs_5'],
      'mata_kuliah': [
        {'kode': 'SI401', 'nama': 'Analisis Sistem', 'sks': 3},
        {'kode': 'SI402', 'nama': 'Manajemen Proyek TI', 'sks': 3},
        {'kode': 'SI403', 'nama': 'ERP', 'sks': 3},
        {'kode': 'SI404', 'nama': 'Audit Sistem Informasi', 'sks': 3},
        {'kode': 'SI405', 'nama': 'Keamanan Informasi', 'sks': 3},
        {'kode': 'SI406', 'nama': 'Integrasi Sistem', 'sks': 3},
      ],
    },
    {
      'id': 'kelas_ka', 'nama': '4KA Kelas A', 'jurusan': 'KA', 'semester': '4',
      'dosen_id': 'dosen_1', 'mahasiswa_ids': ['mhs_6', 'mhs_7'],
      'mata_kuliah': [
        {'kode': 'KA401', 'nama': 'Akuntansi Menengah', 'sks': 3},
        {'kode': 'KA402', 'nama': 'Sistem Akuntansi', 'sks': 3},
        {'kode': 'KA403', 'nama': 'Perpajakan', 'sks': 3},
        {'kode': 'KA404', 'nama': 'Audit', 'sks': 3},
        {'kode': 'KA405', 'nama': 'Akuntansi Biaya', 'sks': 3},
        {'kode': 'KA406', 'nama': 'Komputerisasi Akuntansi', 'sks': 3},
      ],
    },
  ];

  static final List<Map<String, dynamic>> _defaultNilai = [
    {'id': 'n1', 'mahasiswa_id': 'mhs_1', 'kelas_id': 'kelas_1', 'mata_kuliah': 'Pemrograman Web', 'kode': 'MI301', 'sks': 3, 'nilai': 'A', 'bobot': 4.0, 'semester': '3', 'tahun_akademik_id': 'ta1', 'tahun': '2025/2026', 'semester_angka': 'Ganjil', 'dosen_id': 'dosen_1'},
    {'id': 'n2', 'mahasiswa_id': 'mhs_1', 'kelas_id': 'kelas_1', 'mata_kuliah': 'Basis Data', 'kode': 'MI302', 'sks': 3, 'nilai': 'B+', 'bobot': 3.5, 'semester': '3', 'tahun_akademik_id': 'ta1', 'tahun': '2025/2026', 'semester_angka': 'Ganjil', 'dosen_id': 'dosen_1'},
    {'id': 'n3', 'mahasiswa_id': 'mhs_2', 'kelas_id': 'kelas_1', 'mata_kuliah': 'Pemrograman Web', 'kode': 'MI301', 'sks': 3, 'nilai': 'A-', 'bobot': 3.75, 'semester': '3', 'tahun_akademik_id': 'ta1', 'tahun': '2025/2026', 'semester_angka': 'Ganjil', 'dosen_id': 'dosen_1'},
  ];

  // ── Generic helpers ──
  Future<List<Map<String, dynamic>>> _getList(String key, List<Map<String, dynamic>> defaults) async {
    await _ensureInit();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) {
      await prefs.setString(key, jsonEncode(defaults));
      return defaults.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return List<Map<String, dynamic>>.from((jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)));
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(data));
  }

  Future<void> _ensureInit() async {
    final prefs = await SharedPreferences.getInstance();
    final savedVersion = prefs.getInt(_dbVersionKey) ?? 0;
    if (savedVersion < _currentDbVersion) {
      await _saveUsers(_defaultUsers);
      await prefs.setString(_pengumumanKey, jsonEncode(_defaultPengumuman));
      await prefs.setString(_programStudiKey, jsonEncode(_defaultProgramStudi));
      await prefs.setString(_tahunAkademikKey, jsonEncode(_defaultTahunAkademik));
      await prefs.setString(_kelasKey, jsonEncode(_defaultKelas));
      await prefs.setString(_materiKey, jsonEncode([]));
      await prefs.setString(_krsKey, jsonEncode([]));
      await prefs.setString(_nilaiKey, jsonEncode(_defaultNilai));
      await prefs.setString(_angketKey, jsonEncode([]));
      await prefs.setString(_absensiKey, jsonEncode([]));
      await prefs.setString(_ujianSusulanKey, jsonEncode([]));
      await prefs.setString(_jadwalKey, jsonEncode(_defaultJadwal));
      await prefs.setString(_dosenKrsApprovalKey, jsonEncode([]));
      await prefs.setString(_prodiKrsOpenKey, jsonEncode([]));
      await prefs.setInt(_dbVersionKey, _currentDbVersion);
    }
  }

  static String _normName(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), '').trim();

  /// Hapus dosen yang namanya/username-nya bentrok dengan mahasiswa
  static List<Map<String, dynamic>> _removeDuplicateDosen(List<Map<String, dynamic>> users) {
    final mhs = users.where((u) => u['role'] == 'mahasiswa').toList();
    final mhsNames = mhs.map((u) => _normName(u['nama'] as String? ?? '')).where((n) => n.isNotEmpty).toSet();
    final mhsUsernames = mhs.map((u) => u['username'] as String? ?? '').toSet();
    return users.where((u) {
      if (u['role'] != 'dosen') return true;
      if (mhsUsernames.contains(u['username'])) return false;
      final dn = _normName(u['nama'] as String? ?? '');
      for (final mn in mhsNames) {
        if (dn == mn || dn.startsWith('$mn ') || mn.startsWith('$dn ')) return false;
      }
      return true;
    }).toList();
  }

  // ── Users ──
  Future<List<Map<String, dynamic>>> getUsers() async {
    await _ensureInit();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    List<Map<String, dynamic>> users;
    if (raw == null) {
      users = _defaultUsers.map((u) => Map<String, dynamic>.from(u)).toList();
    } else {
      users = List<Map<String, dynamic>>.from((jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e)));
    }
    final cleaned = _removeDuplicateDosen(users);
    if (cleaned.length != users.length) await _saveUsers(cleaned);
    return cleaned;
  }

  Future<void> _saveUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  Future<Map<String, dynamic>?> login(String username, String password) async {
    final users = await getUsers();
    for (final u in users) {
      if (u['username'] == username.trim() && u['password'] == password && u['is_active'] == true) return u;
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    return (await getUsers()).where((u) => u['role'] == role).toList();
  }

  Future<bool> addUser(Map<String, dynamic> user) async {
    final users = await getUsers();
    if (users.any((u) => u['username'] == user['username'])) return false;
    users.add(user);
    await _saveUsers(users);
    return true;
  }

  Future<bool> updateUser(String id, Map<String, dynamic> updates) async {
    final users = await getUsers();
    final idx = users.indexWhere((u) => u['id'] == id);
    if (idx == -1) return false;
    users[idx] = {...users[idx], ...updates};
    await _saveUsers(users);
    return true;
  }

  Future<bool> deleteUser(String id) async {
    final users = await getUsers();
    final before = users.length;
    users.removeWhere((u) => u['id'] == id);
    if (users.length == before) return false;
    await _saveUsers(users);
    return true;
  }

  /// Reset password ke default: NPM (username) untuk mahasiswa, username untuk dosen
  Future<bool> adminResetPasswordToDefault(String id) async {
    final user = await getUserById(id);
    if (user == null) return false;
    final role = user['role'] as String?;
    if (role == 'admin') return false;
    return updateUser(id, {
      'password': user['username'],
      'password_changed': false,
    });
  }

  Future<bool> userChangePassword(String id, String oldPassword, String newPassword) async {
    final users = await getUsers();
    final idx = users.indexWhere((u) => u['id'] == id);
    if (idx == -1) return false;
    if (oldPassword.isNotEmpty && users[idx]['password'] != oldPassword) return false;
    users[idx] = {...users[idx], 'password': newPassword, 'password_changed': true};
    await _saveUsers(users);
    return true;
  }

  Future<bool> toggleActive(String id, bool isActive) => updateUser(id, {'is_active': isActive});

  Future<Map<String, dynamic>?> getUserById(String id) async {
    try { return (await getUsers()).firstWhere((u) => u['id'] == id); } catch (_) { return null; }
  }

  Future<void> resetToDefault() async {
    final prefs = await SharedPreferences.getInstance();
    await _saveUsers(_defaultUsers);
    await prefs.setString(_pengumumanKey, jsonEncode(_defaultPengumuman));
    await prefs.setString(_programStudiKey, jsonEncode(_defaultProgramStudi));
    await prefs.setString(_tahunAkademikKey, jsonEncode(_defaultTahunAkademik));
    await prefs.setString(_kelasKey, jsonEncode(_defaultKelas));
    await prefs.setString(_materiKey, jsonEncode([]));
    await prefs.setString(_krsKey, jsonEncode([]));
    await prefs.setString(_nilaiKey, jsonEncode(_defaultNilai));
    await prefs.setString(_angketKey, jsonEncode([]));
    await prefs.setString(_absensiKey, jsonEncode([]));
    await prefs.setString(_ujianSusulanKey, jsonEncode([]));
    await prefs.setString(_jadwalKey, jsonEncode(_defaultJadwal));
    await prefs.setString(_dosenKrsApprovalKey, jsonEncode([]));
    await prefs.setString(_prodiKrsOpenKey, jsonEncode([]));
    await prefs.setInt(_dbVersionKey, _currentDbVersion);
  }

  String generateId(String prefix) => '${prefix}_${DateTime.now().millisecondsSinceEpoch}';

  // ── Jadwal ──
  Future<List<Map<String, dynamic>>> getJadwal() => _getList(_jadwalKey, _defaultJadwal);

  Future<List<Map<String, dynamic>>> getJadwalByDosen(String dosenId) async {
    return (await getJadwal()).where((j) => j['dosen_id'] == dosenId).toList();
  }

  Future<bool> saveJadwal(Map<String, dynamic> item) async {
    final list = await getJadwal();
    final idx = list.indexWhere((e) => e['id'] == item['id']);
    if (idx >= 0) list[idx] = item; else list.add(item);
    await _saveList(_jadwalKey, list);
    return true;
  }

  Future<bool> deleteJadwal(String id) async {
    final list = await getJadwal();
    list.removeWhere((e) => e['id'] == id);
    await _saveList(_jadwalKey, list);
    return true;
  }

  // ── Reset requests ──
  Future<List<Map<String, dynamic>>> getResetRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_resetRequestsKey);
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw) as List);
  }

  Future<void> saveResetRequests(List<Map<String, dynamic>> requests) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_resetRequestsKey, jsonEncode(requests));
  }

  Future<String?> createResetRequest(String identifier) async {
    final users = await getUsers();
    Map<String, dynamic>? user;
    for (final u in users) {
      if (u['username'] == identifier || u['email'] == identifier) { user = u; break; }
    }
    if (user == null) return null;
    final code = (Random().nextInt(900000) + 100000).toString();
    final reqs = await getResetRequests();
    reqs.add({
      'id': generateId('reset'), 'userId': user['id'], 'nama': user['nama'],
      'username': user['username'], 'email': user['email'], 'code': code, 'status': 'pending',
    });
    await saveResetRequests(reqs);
    return code;
  }

  Future<bool> verifyResetCode(String identifier, String code) async {
    final users = await getUsers();
    Map<String, dynamic>? user;
    for (final u in users) {
      if (u['username'] == identifier || u['email'] == identifier) { user = u; break; }
    }
    if (user == null) return false;
    final reqs = await getResetRequests();
    return reqs.any((r) => r['userId'] == user!['id'] && r['code'] == code && r['status'] == 'pending');
  }

  Future<bool> completeResetPassword(String identifier, String newPassword) async {
    final users = await getUsers();
    Map<String, dynamic>? user;
    for (final u in users) {
      if (u['username'] == identifier || u['email'] == identifier) { user = u; break; }
    }
    if (user == null) return false;
    await updateUser(user['id'] as String, {'password': newPassword, 'password_changed': true});
    final reqs = await getResetRequests();
    for (var i = 0; i < reqs.length; i++) {
      if (reqs[i]['userId'] == user['id'] && reqs[i]['status'] == 'pending') reqs[i]['status'] = 'completed';
    }
    await saveResetRequests(reqs);
    return true;
  }

  Future<bool> approveResetRequest(String requestId) async {
    final reqs = await getResetRequests();
    final idx = reqs.indexWhere((r) => r['id'] == requestId);
    if (idx == -1) return false;
    final userId = reqs[idx]['userId'] as String;
    await adminResetPasswordToDefault(userId);
    reqs[idx]['status'] = 'approved';
    await saveResetRequests(reqs);
    return true;
  }

  // ── Pengumuman ──
  Future<List<Map<String, dynamic>>> getPengumuman() => _getList(_pengumumanKey, _defaultPengumuman);

  Future<bool> addPengumuman(Map<String, dynamic> item) async {
    final list = await getPengumuman();
    list.insert(0, item);
    await _saveList(_pengumumanKey, list);
    return true;
  }

  Future<bool> deletePengumuman(String id) async {
    final list = await getPengumuman();
    list.removeWhere((e) => e['id'] == id);
    await _saveList(_pengumumanKey, list);
    return true;
  }

  // ── Program Studi ──
  Future<List<Map<String, dynamic>>> getProgramStudi() => _getList(_programStudiKey, _defaultProgramStudi);

  Future<bool> saveProgramStudi(Map<String, dynamic> item) async {
    final list = await getProgramStudi();
    final idx = list.indexWhere((e) => e['id'] == item['id']);
    if (idx >= 0) list[idx] = item; else list.add(item);
    await _saveList(_programStudiKey, list);
    return true;
  }

  Future<bool> deleteProgramStudi(String id) async {
    final list = await getProgramStudi();
    list.removeWhere((e) => e['id'] == id);
    await _saveList(_programStudiKey, list);
    return true;
  }

  // ── Tahun Akademik ──
  Future<List<Map<String, dynamic>>> getTahunAkademik() => _getList(_tahunAkademikKey, _defaultTahunAkademik);

  Future<Map<String, dynamic>?> getTahunAkademikAktif() async {
    final list = await getTahunAkademik();
    try { return list.firstWhere((e) => e['status'] == 'aktif'); } catch (_) { return list.isNotEmpty ? list.last : null; }
  }

  Future<bool> saveTahunAkademik(Map<String, dynamic> item) async {
    final list = await getTahunAkademik();
    if (item['status'] == 'aktif') {
      for (var i = 0; i < list.length; i++) {
        if (list[i]['status'] == 'aktif' && list[i]['id'] != item['id']) list[i]['status'] = 'selesai';
      }
    }
    final idx = list.indexWhere((e) => e['id'] == item['id']);
    if (idx >= 0) list[idx] = item; else list.add(item);
    await _saveList(_tahunAkademikKey, list);
    return true;
  }

  Future<bool> deleteTahunAkademik(String id) async {
    final list = await getTahunAkademik();
    list.removeWhere((e) => e['id'] == id);
    await _saveList(_tahunAkademikKey, list);
    return true;
  }

  // ── Kelas ──
  Future<List<Map<String, dynamic>>> getKelas() => _getList(_kelasKey, _defaultKelas);

  Future<List<Map<String, dynamic>>> getKelasByDosen(String dosenId) async {
    return (await getKelas()).where((k) => k['dosen_id'] == dosenId).toList();
  }

  Future<List<Map<String, dynamic>>> getKelasByMahasiswa(String mhsId) async {
    return (await getKelas()).where((k) {
      final ids = List<String>.from((k['mahasiswa_ids'] as List?) ?? []);
      return ids.contains(mhsId);
    }).toList();
  }

  Future<bool> saveKelas(Map<String, dynamic> kelas) async {
    final list = await getKelas();
    final idx = list.indexWhere((e) => e['id'] == kelas['id']);
    if (idx >= 0) list[idx] = kelas; else list.add(kelas);
    await _saveList(_kelasKey, list);
    return true;
  }

  Future<bool> deleteKelas(String id) async {
    final list = await getKelas();
    list.removeWhere((e) => e['id'] == id);
    await _saveList(_kelasKey, list);
    return true;
  }

  // ── Materi ──
  Future<List<Map<String, dynamic>>> getMateri() => _getList(_materiKey, []);

  Future<List<Map<String, dynamic>>> getMateriByKelas(String kelasId) async {
    return (await getMateri()).where((m) => m['kelas_id'] == kelasId).toList();
  }

  Future<bool> saveMateri(Map<String, dynamic> materi) async {
    final list = await getMateri();
    final idx = list.indexWhere((e) => e['id'] == materi['id']);
    if (idx >= 0) list[idx] = materi; else list.add(materi);
    await _saveList(_materiKey, list);
    return true;
  }

  Future<bool> deleteMateri(String id) async {
    final list = await getMateri();
    list.removeWhere((e) => e['id'] == id);
    await _saveList(_materiKey, list);
    return true;
  }

  // ── KRS ──
  Future<List<Map<String, dynamic>>> getKrs() => _getList(_krsKey, []);

  Future<List<Map<String, dynamic>>> getKrsByMahasiswa(String mhsId) async {
    return (await getKrs()).where((k) => k['mahasiswa_id'] == mhsId).toList();
  }

  Future<bool> saveKrs(Map<String, dynamic> krs) async {
    final list = await getKrs();
    final exists = list.any((k) =>
        k['mahasiswa_id'] == krs['mahasiswa_id'] &&
        k['kode_mk'] == krs['kode_mk'] &&
        k['tahun_akademik_id'] == krs['tahun_akademik_id']);
    if (exists) return false;
    list.add(krs);
    await _saveList(_krsKey, list);
    return true;
  }

  Future<bool> deleteKrs(String id) async {
    final list = await getKrs();
    list.removeWhere((e) => e['id'] == id);
    await _saveList(_krsKey, list);
    return true;
  }

  // ── Nilai / KHS ──
  Future<List<Map<String, dynamic>>> getNilai() => _getList(_nilaiKey, _defaultNilai);

  Future<List<Map<String, dynamic>>> getNilaiByMahasiswa(String mhsId) async {
    return (await getNilai()).where((n) => n['mahasiswa_id'] == mhsId).toList();
  }

  /// KHS hanya bisa dilihat setelah KRS disetujui Prodi
  Future<bool> canViewKhs(String mhsId) => hasApprovedKrs(mhsId);

  /// Nilai dikelompokkan per tahun akademik + ganjil/genap
  Future<Map<String, List<Map<String, dynamic>>>> getNilaiGroupedByMahasiswa(String mhsId) async {
    final list = await getNilaiByMahasiswa(mhsId);
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final n in list) {
      final tahun = n['tahun'] as String? ?? '-';
      final angka = n['semester_angka'] as String? ?? 'Ganjil';
      final key = '$tahun — Semester $angka';
      grouped.putIfAbsent(key, () => []).add(n);
    }
    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return {for (final k in keys) k: grouped[k]!};
  }

  Future<bool> saveNilai(Map<String, dynamic> nilai) async {
    final list = await getNilai();
    list.removeWhere((e) =>
        e['mahasiswa_id'] == nilai['mahasiswa_id'] &&
        e['kode'] == nilai['kode'] &&
        e['tahun_akademik_id'] == nilai['tahun_akademik_id']);
    final idx = list.indexWhere((e) => e['id'] == nilai['id']);
    if (idx >= 0) {
      list[idx] = nilai;
    } else {
      list.add(nilai);
    }
    await _saveList(_nilaiKey, list);
    return true;
  }

  // ── Angket ──
  Future<List<Map<String, dynamic>>> getAngket() => _getList(_angketKey, []);

  Future<List<Map<String, dynamic>>> getAngketByMahasiswa(String mhsId) async {
    return (await getAngket()).where((a) => a['mahasiswa_id'] == mhsId).toList();
  }

  /// Angket hanya untuk mata kuliah yang sudah diambil di KRS
  Future<List<Map<String, dynamic>>> getAngketItemsForMahasiswa(String mhsId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    final krsList = (await getKrsByMahasiswa(mhsId)).where((k) => k['tahun_akademik_id'] == taId).toList();
    if (krsList.isEmpty) return [];
    final jadwal = await getJadwal();
    final kelasList = await getKelasByMahasiswa(mhsId);
    final items = <Map<String, dynamic>>[];
    for (final k in krsList) {
      final kode = k['kode_mk'] as String? ?? '';
      Map<String, dynamic>? j;
      for (final x in jadwal) {
        if (x['kode'] == kode) { j = x; break; }
      }
      final kelasId = k['kelas_id'] as String? ?? '';
      final kelas = kelasList.cast<Map<String, dynamic>?>().firstWhere(
        (c) => c?['id'] == kelasId, orElse: () => kelasList.isNotEmpty ? kelasList.first : null);
      items.add({
        'kelas_id': kelasId,
        'kelas_nama': kelas?['nama'] ?? '-',
        'kode_mk': kode,
        'nama_mk': k['nama_mk'],
        'sks': k['sks'],
        'dosen_id': j?['dosen_id'] ?? k['dosen_id'] ?? kelas?['dosen_id'],
        'dosen_nama': j?['dosen_nama'] ?? '',
      });
    }
    return items;
  }

  Future<bool> hasKrsEntries(String mhsId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    return (await getKrsByMahasiswa(mhsId)).any((k) => k['tahun_akademik_id'] == taId);
  }

  Future<bool> isAngketComplete(String mhsId) async {
    final items = await getAngketItemsForMahasiswa(mhsId);
    if (items.isEmpty) return true;
    final angket = await getAngketByMahasiswa(mhsId);
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    for (final item in items) {
      final kode = item['kode_mk'] as String;
      final dosenId = item['dosen_id'] as String;
      final filled = angket.any((a) =>
          a['kode_mk'] == kode &&
          a['dosen_id'] == dosenId &&
          a['tahun_akademik_id'] == taId);
      if (!filled) return false;
    }
    return true;
  }

  Future<bool> saveAngket(Map<String, dynamic> angket) async {
    final list = await getAngket();
    list.removeWhere((a) =>
        a['mahasiswa_id'] == angket['mahasiswa_id'] &&
        a['dosen_id'] == angket['dosen_id'] &&
        a['kode_mk'] == angket['kode_mk'] &&
        a['tahun_akademik_id'] == angket['tahun_akademik_id']);
    list.add(angket);
    await _saveList(_angketKey, list);
    return true;
  }

  // ── Persetujuan KRS (Dosen Wali → Prodi) ──
  Future<List<Map<String, dynamic>>> getDosenKrsApprovals() => _getList(_dosenKrsApprovalKey, []);

  Future<bool> isDosenKrsApproved(String mhsId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    return (await getDosenKrsApprovals()).any((a) =>
        a['mahasiswa_id'] == mhsId &&
        a['tahun_akademik_id'] == taId &&
        a['status'] == 'disetujui');
  }

  Future<bool> approveDosenKrs(String mhsId, String dosenId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    final list = await getDosenKrsApprovals();
    list.removeWhere((a) => a['mahasiswa_id'] == mhsId && a['tahun_akademik_id'] == taId);
    list.add({
      'id': generateId('dkrs'),
      'mahasiswa_id': mhsId,
      'dosen_id': dosenId,
      'tahun_akademik_id': taId,
      'status': 'disetujui',
      'approved_at': DateTime.now().toIso8601String(),
    });
    await _saveList(_dosenKrsApprovalKey, list);
    return true;
  }

  Future<List<Map<String, dynamic>>> getProdiKrsOpen() => _getList(_prodiKrsOpenKey, []);

  Future<bool> isProdiKrsOpen(String jurusan) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    return (await getProdiKrsOpen()).any((p) =>
        p['jurusan'] == jurusan && p['tahun_akademik_id'] == taId && p['is_open'] == true);
  }

  Future<bool> setProdiKrsOpen(String jurusan, bool isOpen, String prodiId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    final list = await getProdiKrsOpen();
    list.removeWhere((p) => p['jurusan'] == jurusan && p['tahun_akademik_id'] == taId);
    list.add({
      'jurusan': jurusan,
      'tahun_akademik_id': taId,
      'is_open': isOpen,
      'opened_by': prodiId,
      'updated_at': DateTime.now().toIso8601String(),
    });
    await _saveList(_prodiKrsOpenKey, list);
    return true;
  }

  Future<bool> submitKrsToProdi(String mhsId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    final list = await getKrs();
    var changed = false;
    for (var i = 0; i < list.length; i++) {
      if (list[i]['mahasiswa_id'] == mhsId &&
          list[i]['tahun_akademik_id'] == taId &&
          (list[i]['status'] == 'draft' || list[i]['status'] == null)) {
        list[i] = {...list[i], 'status': 'menunggu_prodi', 'submitted_at': DateTime.now().toIso8601String()};
        changed = true;
      }
    }
    if (changed) await _saveList(_krsKey, list);
    return changed;
  }

  Future<int> countDraftKrs(String mhsId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    return (await getKrsByMahasiswa(mhsId)).where((k) =>
        k['tahun_akademik_id'] == taId && (k['status'] == 'draft' || k['status'] == null)).length;
  }

  Future<List<Map<String, dynamic>>> getApprovedKrsByMahasiswa(String mhsId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    return (await getKrsByMahasiswa(mhsId)).where((k) =>
        k['tahun_akademik_id'] == taId && k['status'] == 'disetujui').toList();
  }

  Future<bool> hasApprovedKrs(String mhsId) async {
    return (await getApprovedKrsByMahasiswa(mhsId)).isNotEmpty;
  }

  Future<bool> updateKrsStatus(String id, String status) async {
    final list = await getKrs();
    final idx = list.indexWhere((k) => k['id'] == id);
    if (idx < 0) return false;
    list[idx] = {...list[idx], 'status': status, 'updated_at': DateTime.now().toIso8601String()};
    await _saveList(_krsKey, list);
    return true;
  }

  Future<bool> approveAllKrsMahasiswa(String mhsId) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    final list = await getKrs();
    var changed = false;
    for (var i = 0; i < list.length; i++) {
      if (list[i]['mahasiswa_id'] == mhsId &&
          list[i]['tahun_akademik_id'] == taId &&
          list[i]['status'] == 'menunggu_prodi') {
        list[i] = {...list[i], 'status': 'disetujui', 'updated_at': DateTime.now().toIso8601String()};
        changed = true;
      }
    }
    if (changed) await _saveList(_krsKey, list);
    return changed;
  }

  Future<List<Map<String, dynamic>>> getPendingKrsByJurusan(String jurusan) async {
    final ta = await getTahunAkademikAktif();
    final taId = ta?['id'] ?? '';
    final allMhs = await getUsersByRole('mahasiswa');
    final mhs = jurusan == 'ALL'
        ? allMhs
        : allMhs.where((u) => u['jurusan'] == jurusan).toList();
    final mhsIds = mhs.map((u) => u['id'] as String).toSet();
    return (await getKrs()).where((k) =>
        mhsIds.contains(k['mahasiswa_id']) &&
        k['tahun_akademik_id'] == taId &&
        k['status'] == 'menunggu_prodi').toList();
  }

  // ── Absensi ──
  Future<List<Map<String, dynamic>>> getAbsensi() => _getList(_absensiKey, []);

  Future<List<Map<String, dynamic>>> getAbsensiByKelas(String kelasId) async {
    return (await getAbsensi()).where((a) => a['kelas_id'] == kelasId).toList();
  }

  Future<List<Map<String, dynamic>>> getAbsensiFiltered({String? jurusan, String? semester, String? kelasNama}) async {
    var list = await getAbsensi();
    if (jurusan != null && jurusan != 'ALL') {
      list = list.where((a) => a['jurusan'] == jurusan).toList();
    }
    if (semester != null && semester.isNotEmpty) {
      list = list.where((a) => a['semester'] == semester).toList();
    }
    if (kelasNama != null && kelasNama.isNotEmpty) {
      list = list.where((a) => a['kelas_nama'] == kelasNama).toList();
    }
    return list.reversed.toList();
  }

  Future<bool> saveAbsensi(Map<String, dynamic> absensi) async {
    final list = await getAbsensi();
    final idx = list.indexWhere((e) => e['id'] == absensi['id']);
    if (idx >= 0) list[idx] = absensi; else list.add(absensi);
    await _saveList(_absensiKey, list);
    return true;
  }

  // ── Ujian Susulan ──
  Future<List<Map<String, dynamic>>> getUjianSusulan() => _getList(_ujianSusulanKey, []);

  Future<bool> saveUjianSusulan(Map<String, dynamic> item) async {
    final list = await getUjianSusulan();
    final idx = list.indexWhere((e) => e['id'] == item['id']);
    if (idx >= 0) list[idx] = item; else list.add(item);
    await _saveList(_ujianSusulanKey, list);
    return true;
  }
}
