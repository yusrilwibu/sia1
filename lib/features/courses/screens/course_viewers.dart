import 'dart:async';
import 'package:flutter/material.dart';

// ─── PDF VIEWER SCREEN ───
class PdfViewerScreen extends StatefulWidget {
  final String title;
  final String courseName;
  const PdfViewerScreen({super.key, required this.title, required this.courseName});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  int _currentPage = 1;
  final int _totalPages = 8;
  double _zoomScale = 1.0;

  List<Map<String, String>> _getSlidesContent() {
    if (widget.courseName.contains('Bergerak')) {
      return [
        {'title': '1. Pengenalan Mobile Development', 'body': '• Sejarah Aplikasi Bergerak & Perkembangan OS.\n• Perbedaan Native vs Cross-Platform.\n• Kenapa Memilih Flutter?'},
        {'title': '2. Arsitektur Framework Flutter', 'body': '• Framework Architecture (Engine & Framework layers).\n• Konsep Rendering Skia/Impeller.\n• Hubungan Flutter dengan C/C++ Engine.'},
        {'title': '3. Everything is a Widget!', 'body': '• Dasar Pemikiran Flutter: Widget Tree.\n• Perbedaan Stateless vs Stateful Widget.\n• Siklus Hidup (Lifecycle) Widget.'},
        {'title': '4. Tata Letak (Layout) & Row/Column', 'body': '• Layout Constraints: Constraints go down, Sizes go up, Parent sets position.\n• Row, Column, Stack, dan Flex.'},
        {'title': '5. State Management Dasar', 'body': '• Kebutuhan Pengelolaan State.\n• setState() dan batasannya.\n• Pengenalan Provider & ChangeNotifier.'},
        {'title': '6. Navigasi & Routing', 'body': '• Navigator 1.0 vs Navigator 2.0.\n• Push, Pop, and Named Routes.'},
        {'title': '7. Integrasi API & Networking', 'body': '• Mengambil data menggunakan paket HTTP.\n• Menguraikan format JSON ke Model Dart.'},
        {'title': '8. Kesimpulan & Penutup', 'body': '• Rangkuman materi dasar mobile development.\n• Tugas Mandiri: Membuat halaman profil sederhana.'},
      ];
    } else if (widget.courseName.contains('Objek') || widget.courseName.contains('PBO')) {
      return [
        {'title': '1. Konsep Dasar PBO / OOP', 'body': '• Apa itu pemrograman deklaratif vs imperatif?\n• 4 Pilar OOP: Encapsulation, Inheritance, Polymorphism, Abstraction.'},
        {'title': '2. Class dan Object', 'body': '• Blueprint vs Instance.\n• Constructor, Attribute, dan Method.'},
        {'title': '3. Encapsulation (Enkapsulasi)', 'body': '• Access Modifier: public, private, protected.\n• Getter dan Setter.'},
        {'title': '4. Inheritance (Pewarisan)', 'body': '• Keyword extends & super.\n• Hubungan Is-A.'},
        {'title': '5. Polymorphism (Polimorfisme)', 'body': '• Method Overloading vs Overriding.\n• Dinamik Binding.'},
        {'title': '6. Abstraction (Abstraksi)', 'body': '• Abstract Class vs Interface.\n• Kapan menggunakan abstract class?'},
        {'title': '7. UML Diagram', 'body': '• Membaca Class Diagram.\n• Relasi Asosiasi, Agregasi, dan Komposisi.'},
        {'title': '8. Kesimpulan PBO', 'body': '• Pentingnya OOP dalam pengembangan aplikasi skala besar.'},
      ];
    } else {
      return [
        {'title': '1. Pendahuluan & Pengantar Kuliah', 'body': '• Silabus dan Kontrak Perkuliahan.\n• Pengenalan topik secara umum.\n• Kriteria penilaian dan tugas akhir.'},
        {'title': '2. Konsep Teoretis Utama', 'body': '• Definisi & Terminologi Penting.\n• Kerangka Kerja Konseptual.'},
        {'title': '3. Analisis Kasus & Studi Kasus', 'body': '• Contoh Kasus Nyata di Industri.\n• Metodologi Penyelesaian Masalah.'},
        {'title': '4. Diskusi dan Tanya Jawab', 'body': '• Pertanyaan Kunci Untuk Ujian.\n• Diskusi Kelompok Interaktif.'},
        {'title': '5. Prosedur Praktis', 'body': '• Langkah Demi Langkah Implementasi.\n• Software yang dibutuhkan.'},
        {'title': '6. Kesalahan Umum', 'body': '• Apa yang harus dihindari saat ujian.\n• Tips pengerjaan tugas.'},
        {'title': '7. Referensi & Buku Panduan', 'body': '• Daftar Pustaka pendukung.\n• Link resource eksternal.'},
        {'title': '8. Ringkasan & Tindak Lanjut', 'body': '• Hal-hal penting yang harus dikuasai.\n• Persiapan untuk kuliah minggu depan.'},
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF5F5F5);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    final slides = _getSlidesContent();
    final currentContent = slides[_currentPage - 1];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: cardBg,
        foregroundColor: textPrimary,
        elevation: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
          Text(widget.courseName, style: TextStyle(fontSize: 11, color: textSecondary)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.zoom_out, size: 20), onPressed: () => setState(() => _zoomScale = (_zoomScale - 0.1).clamp(0.7, 1.8))),
          Text('${(_zoomScale * 100).toInt()}%', style: TextStyle(fontSize: 12, color: textSecondary, fontWeight: FontWeight.bold)),
          IconButton(icon: const Icon(Icons.zoom_in, size: 20), onPressed: () => setState(() => _zoomScale = (_zoomScale + 0.1).clamp(0.7, 1.8))),
          IconButton(
            icon: const Icon(Icons.download_rounded, size: 20),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File berhasil disimpan ke Unduhan!'), backgroundColor: Color(0xFF2E7D32))),
          ),
        ],
      ),
      body: Column(
        children: [
          // Control Bar
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              color: cardBg,
              border: Border(bottom: BorderSide(color: border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton.icon(
                  onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                  icon: const Icon(Icons.chevron_left, size: 16),
                  label: const Text('Prev', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    minimumSize: const Size(0, 32),
                  ),
                ),
                Text('Slide $_currentPage of $_totalPages', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: textPrimary)),
                ElevatedButton.icon(
                  onPressed: _currentPage < _totalPages ? () => setState(() => _currentPage++) : null,
                  icon: const Icon(Icons.chevron_right, size: 16),
                  label: const Text('Next', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                    minimumSize: const Size(0, 32),
                  ),
                ),
              ],
            ),
          ),
          // PDF Canvas area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Transform.scale(
                  scale: _zoomScale,
                  child: Container(
                    width: 600,
                    height: 380,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF131C26) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: border, width: 2),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, 4))],
                    ),
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Slide Header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFF1565C0), borderRadius: BorderRadius.circular(4)),
                              child: const Text('STMIK KAPUTAMA', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                            const Spacer(),
                            Text(widget.courseName, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textSecondary)),
                          ],
                        ),
                        const Divider(height: 24, thickness: 1.5),
                        const SizedBox(height: 12),
                        // Slide Title
                        Text(
                          currentContent['title']!,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1565C0)),
                        ),
                        const SizedBox(height: 20),
                        // Slide Body
                        Expanded(
                          child: SingleChildScrollView(
                            child: Text(
                              currentContent['body']!,
                              style: TextStyle(fontSize: 14, height: 1.6, color: textPrimary),
                            ),
                          ),
                        ),
                        // Slide Footer
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Dosen Pengampu: Moodle Kaputama', style: TextStyle(fontSize: 9, color: textSecondary)),
                            Text('Halaman $_currentPage dari $_totalPages', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: textSecondary)),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── VIDEO PLAYER SCREEN ───
class VideoPlayerScreen extends StatefulWidget {
  final String title;
  final String courseName;
  const VideoPlayerScreen({super.key, required this.title, required this.courseName});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool _isPlaying = false;
  double _playbackSpeed = 1.0;
  double _volume = 0.8;
  int _currentSeconds = 0;
  final int _totalSeconds = 180; // 3 menit
  Timer? _timer;

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _timer = Timer.periodic(Duration(milliseconds: (1000 / _playbackSpeed).round()), (timer) {
          if (mounted) {
            setState(() {
              if (_currentSeconds < _totalSeconds) {
                _currentSeconds++;
              } else {
                _isPlaying = false;
                _timer?.cancel();
              }
            });
          }
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  String _formatTime(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF5F5F5);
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
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
          Text(widget.courseName, style: TextStyle(fontSize: 11, color: textSecondary)),
        ]),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Video Viewer Container
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 400),
              color: Colors.black,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Video animation mockup
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      color: _isPlaying ? const Color(0xFF0B192C) : const Color(0xFF1E1E1E),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _isPlaying ? Icons.play_circle_fill_rounded : Icons.pause_circle_filled_rounded,
                              size: 70,
                              color: const Color(0xFF4FC3F7).withOpacity(0.8),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _isPlaying ? 'Video Sedang Berputar...' : 'Video Dihentikan',
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              _formatTime(_currentSeconds),
                              style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                            )
                          ],
                        ),
                      ),
                    ),
                    // Lecture graphics in real-time play
                    if (_isPlaying)
                      Positioned(
                        top: 20, left: 20,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          color: Colors.black.withOpacity(0.5),
                          child: const Row(children: [
                            Icon(Icons.graphic_eq_rounded, color: Colors.greenAccent, size: 16),
                            SizedBox(width: 8),
                            Text('Lecture Audio Active', style: TextStyle(color: Colors.white, fontSize: 10)),
                          ]),
                        ),
                      ),
                    // Video Controls Panel
                    Positioned(
                      bottom: 0, left: 0, right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Timeline slider
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              ),
                              child: Slider(
                                value: _currentSeconds.toDouble(),
                                min: 0,
                                max: _totalSeconds.toDouble(),
                                activeColor: const Color(0xFF1565C0),
                                inactiveColor: Colors.white.withOpacity(0.3),
                                onChanged: (v) {
                                  setState(() => _currentSeconds = v.toInt());
                                },
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
                                  onPressed: _togglePlay,
                                ),
                                Text(
                                  '${_formatTime(_currentSeconds)} / ${_formatTime(_totalSeconds)}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11),
                                ),
                                const Spacer(),
                                // Volume
                                Icon(_volume > 0 ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: Colors.white, size: 16),
                                SizedBox(
                                  width: 80,
                                  child: Slider(
                                    value: _volume,
                                    activeColor: Colors.white,
                                    inactiveColor: Colors.white.withOpacity(0.3),
                                    onChanged: (v) => setState(() => _volume = v),
                                  ),
                                ),
                                // Speed
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      if (_playbackSpeed == 1.0) _playbackSpeed = 1.5;
                                      else if (_playbackSpeed == 1.5) _playbackSpeed = 2.0;
                                      else _playbackSpeed = 1.0;
                                      if (_isPlaying) {
                                        // Reset timer to apply new speed
                                        _timer?.cancel();
                                        _isPlaying = false;
                                        _togglePlay();
                                      }
                                    });
                                  },
                                  child: Text('${_playbackSpeed}x', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            // Lecture Description / Details
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Catatan Kuliah & Rangkuman', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textPrimary)),
                    const Divider(height: 24),
                    Text(
                      'Video pembelajaran ini mengulas secara komprehensif aspek-aspek utama mata kuliah ${widget.courseName}. '
                      'Disarankan mahasiswa untuk mendengarkan presentasi dari dosen dan menyiapkan buku catatan kuliah.',
                      style: TextStyle(fontSize: 13, color: textSecondary, height: 1.6),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFF1565C0).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                          child: const Text('Video HD', style: TextStyle(color: Color(0xFF1565C0), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                          child: const Text('Terverifikasi', style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ─── QUIZ INTERACTIVE SCREEN ───
class QuizInteractiveScreen extends StatefulWidget {
  final String title;
  final String courseName;
  const QuizInteractiveScreen({super.key, required this.title, required this.courseName});

  @override
  State<QuizInteractiveScreen> createState() => _QuizInteractiveScreenState();
}

class _QuizInteractiveScreenState extends State<QuizInteractiveScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedAnswerIndex;
  int _score = 0;
  bool _quizCompleted = false;

  List<Map<String, dynamic>> _getQuestions() {
    if (widget.courseName.contains('Bergerak')) {
      return [
        {
          'question': '1. Mengapa layout Flutter dikatakan menggunakan arsitektur widget tree?',
          'options': [
            'A. Karena widget harus diatur seperti folder file.',
            'B. Karena layout disusun hierarkis dengan widget kontainer menampung child widget.',
            'C. Karena Flutter tidak mendukung flexbox model.',
            'D. Karena Flutter hanya mendukung widget berbentuk bulat.'
          ],
          'correct': 1
        },
        {
          'question': '2. Apa perbedaan utama antara StatelessWidget dengan StatefulWidget?',
          'options': [
            'A. StatelessWidget tidak memiliki data sama sekali.',
            'B. StatefulWidget dapat memperbarui antarmuka (re-build) ketika datanya berubah.',
            'C. StatelessWidget hanya bisa digunakan di mobile platform Android.',
            'D. StatefulWidget berukuran file 10x lebih besar.'
          ],
          'correct': 1
        },
        {
          'question': '3. Manakah state management di bawah ini yang direkomendasikan secara resmi oleh tim pengembang Flutter untuk pemula?',
          'options': [
            'A. Redux',
            'B. Bloc Pattern',
            'C. Provider',
            'D. MobX'
          ],
          'correct': 2
        }
      ];
    } else if (widget.courseName.contains('Objek') || widget.courseName.contains('PBO')) {
      return [
        {
          'question': '1. Manakah di bawah ini yang bukan merupakan 4 pilar utama Pemrograman Berorientasi Objek?',
          'options': [
            'A. Encapsulation (Enkapsulasi)',
            'B. Compilation (Kompilasi)',
            'C. Inheritance (Pewarisan)',
            'D. Polymorphism (Polimorfisme)'
          ],
          'correct': 1
        },
        {
          'question': '2. Keyword apa yang digunakan di Java/C# untuk mewarisi class induk?',
          'options': [
            'A. implements',
            'B. inherits',
            'C. extends',
            'D. super'
          ],
          'correct': 2
        },
        {
          'question': '3. Abstract class tidak dapat di-instansiasi menjadi objek secara langsung. Konsep ini adalah bagian dari...',
          'options': [
            'A. Abstraction',
            'B. Polymorphism',
            'C. Encapsulation',
            'D. Compilation'
          ],
          'correct': 0
        }
      ];
    } else {
      return [
        {
          'question': '1. Apa kepanjangan dari E-Learning di bidang akademis?',
          'options': [
            'A. Electric Learning',
            'B. Electronic Learning',
            'C. Economic Learning',
            'D. Essential Learning'
          ],
          'correct': 1
        },
        {
          'question': '2. Apa yang harus dilakukan mahasiswa apabila tenggat waktu tugas sudah terlewat?',
          'options': [
            'A. Membiarkannya saja tanpa melapor.',
            'B. Segera menghubungi dosen pengampu untuk konfirmasi.',
            'C. Menyerahkan file kosong agar sistem mencatat.',
            'D. Mengabaikan mata kuliah tersebut.'
          ],
          'correct': 1
        },
        {
          'question': '3. Manakah yang merupakan file format standar untuk pengumpulan slide makalah?',
          'options': [
            'A. EXE',
            'B. PDF / PPTX',
            'C. MP4',
            'D. ZIP saja'
          ],
          'correct': 1
        }
      ];
    }
  }

  void _nextQuestion(int totalQuestions) {
    if (_selectedAnswerIndex == null) return;
    
    final questions = _getQuestions();
    if (_selectedAnswerIndex == questions[_currentQuestionIndex]['correct']) {
      _score++;
    }

    if (_currentQuestionIndex < totalQuestions - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswerIndex = null;
      });
    } else {
      setState(() {
        _quizCompleted = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF5F5F5);
    final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);

    final questions = _getQuestions();
    final totalQ = questions.length;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: cardBg,
        foregroundColor: textPrimary,
        elevation: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
          Text(widget.courseName, style: TextStyle(fontSize: 11, color: textSecondary)),
        ]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))],
              ),
              child: _quizCompleted
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.stars_rounded, size: 72, color: Color(0xFFFFD54F)),
                        const SizedBox(height: 16),
                        Text('Quiz Selesai!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textPrimary)),
                        const SizedBox(height: 8),
                        Text('Skor Anda untuk quiz ini:', style: TextStyle(fontSize: 13, color: textSecondary)),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1565C0).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${((_score / totalQ) * 100).toInt()}%',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Jawaban Benar: $_score dari $totalQ Soal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textSecondary)),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _currentQuestionIndex = 0;
                                _selectedAnswerIndex = null;
                                _score = 0;
                                _quizCompleted = false;
                              });
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(side: BorderSide(color: border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                            child: Text('Kembali ke Materi', style: TextStyle(color: textPrimary)),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Progress bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Soal ${_currentQuestionIndex + 1} dari $totalQ', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1565C0))),
                            Text('Skor Sementara: $_score', style: TextStyle(fontSize: 11, color: textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_currentQuestionIndex + 1) / totalQ,
                            minHeight: 6,
                            backgroundColor: border,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1565C0)),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Question
                        Text(
                          questions[_currentQuestionIndex]['question'] as String,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary),
                        ),
                        const SizedBox(height: 20),
                        // Options
                        ...List.generate(4, (i) {
                          final opt = (questions[_currentQuestionIndex]['options'] as List)[i] as String;
                          final isSelected = _selectedAnswerIndex == i;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: InkWell(
                              onTap: () => setState(() => _selectedAnswerIndex = i),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF1565C0).withOpacity(0.08) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected ? const Color(0xFF1565C0) : border,
                                    width: isSelected ? 1.8 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                                      color: isSelected ? const Color(0xFF1565C0) : textSecondary,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text(opt, style: TextStyle(fontSize: 13, color: isSelected ? const Color(0xFF1565C0) : textPrimary))),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 42,
                          child: ElevatedButton(
                            onPressed: _selectedAnswerIndex != null ? () => _nextQuestion(totalQ) : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1565C0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text(
                              _currentQuestionIndex == totalQ - 1 ? 'Selesai Quiz' : 'Pertanyaan Berikutnya',
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                            ),
                          ),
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

// ─── SUBMISSION DETAIL DIALOG / SCREEN ───
class SubmittedTaskDetailScreen extends StatelessWidget {
  final String title;
  final String courseName;
  final String score;
  const SubmittedTaskDetailScreen({super.key, required this.title, required this.courseName, required this.score});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF5F5F5);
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
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
          Text(courseName, style: TextStyle(fontSize: 11, color: textSecondary)),
        ]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 550),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top submitted card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(color: const Color(0xFF2E7D32).withOpacity(0.12), shape: BoxShape.circle),
                            child: const Icon(Icons.assignment_turned_in_rounded, color: Color(0xFF2E7D32), size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Status Pengumpulan', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                Row(
                                  children: [
                                    const Text('Telah Diserahkan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFF2E7D32).withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                      child: const Text('Tepat Waktu', style: TextStyle(color: Color(0xFF2E7D32), fontSize: 9, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Divider(color: border),
                      const SizedBox(height: 12),
                      _rowDetail('Tanggal Diserahkan', '20 Okt 2024, 20:15 WIB', textPrimary, textSecondary),
                      _rowDetail('URL Lampiran', 'https://github.com/yusrilwibu/mobile-app-assignment-1', textPrimary, textSecondary, isLink: true),
                      _rowDetail('Catatan Mahasiswa', '"Mohon diperiksa pak, saya sudah menyelesaikan tugas analisis kasus."', textPrimary, textSecondary, italic: true),
                      const SizedBox(height: 8),
                      Divider(color: border),
                      const SizedBox(height: 12),
                      // Lecturer grade card
                      Row(
                        children: [
                          Icon(Icons.stars_rounded, color: const Color(0xFF2E7D32), size: 20),
                          const SizedBox(width: 8),
                          Text('Penilaian & Feedback Dosen', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF143A24) : const Color(0xFFF1F8E9),
                          border: Border.all(color: isDark ? const Color(0xFF2E7D32) : const Color(0xFFC5E1A5)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Nilai Tugas:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? const Color(0xFF81C784) : const Color(0xFF33691E))),
                                Text('$score / 100', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? const Color(0xFF81C784) : const Color(0xFF33691E))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Feedback: "Sangat baik! Penggunaan Clean Architecture sangat rapi, pemisahan layer data dan domain sudah tepat. Pertahankan kinerjamu!"',
                              style: TextStyle(fontSize: 12, height: 1.5, color: isDark ? const Color(0xFFC8E6C9) : const Color(0xFF33691E), fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1565C0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: const Text('Tutup Detail', style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rowDetail(String label, String value, Color textPrimary, Color textSecondary, {bool isLink = false, bool italic = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textSecondary)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: isLink ? const Color(0xFF1565C0) : textPrimary,
              decoration: isLink ? TextDecoration.underline : null,
              fontStyle: italic ? FontStyle.italic : null,
            ),
          ),
        ],
      ),
    );
  }
}
