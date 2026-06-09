import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/database_service.dart';
import '../auth/providers/auth_provider.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> with AutomaticKeepAliveClientMixin {
  int _selectedDay = () {
    final wd = DateTime.now().weekday;
    return wd > 5 ? 0 : wd - 1;
  }();

  final _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum'];
  final _fullDays = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat'];

  List<Map<String, dynamic>> _jadwal = [];
  List<String> _approvedKodes = [];
  bool _loading = true;
  bool _hasKrs = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    final mhsId = auth.userData?['id'] as String? ?? '';
    final list = await DatabaseService().getJadwal();
    if (auth.isMahasiswa) {
      final approved = await DatabaseService().getApprovedKrsByMahasiswa(mhsId);
      if (mounted) {
        setState(() {
          _jadwal = list;
          _approvedKodes = approved.map((k) => k['kode_mk'] as String).toList();
          _hasKrs = approved.isNotEmpty;
          _loading = false;
        });
      }
    } else if (mounted) {
      setState(() { _jadwal = list; _loading = false; });
    }
  }

  static Color _colorFromHex(String? hex) {
    if (hex == null || hex.isEmpty) return const Color(0xFF1565C0);
    final h = hex.replaceAll('#', '');
    final v = int.tryParse(h.length == 6 ? 'FF$h' : h, radix: 16);
    return v == null ? const Color(0xFF1565C0) : Color(v);
  }

  List<Map<String, dynamic>> _forDay(int day, {String? dosenId, bool isMahasiswa = false}) {
    var items = _jadwal.where((j) => j['hari'] == day).toList();
    if (dosenId != null) return items.where((j) => j['dosen_id'] == dosenId).toList();
    if (isMahasiswa && _hasKrs) {
      return items.where((j) => _approvedKodes.contains(j['kode'])).toList();
    }
    return isMahasiswa ? [] : items;
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0F1923) : const Color(0xFFF2F2F2);
    final navBg = isDark ? const Color(0xFF1A2535) : Colors.white;
    final textPrimary = isDark ? const Color(0xFFECEFF1) : const Color(0xFF1A1A2E);
    final textSecondary = isDark ? const Color(0xFF90A4AE) : const Color(0xFF666666);
    final border = isDark ? const Color(0xFF2D3E52) : const Color(0xFFDDDDDD);
    final auth = context.watch<AuthProvider>();
    final isDosen = auth.isDosen;
    final dosenId = auth.userData?['id'] as String?;
    final today = _forDay(_selectedDay, dosenId: isDosen ? dosenId : null, isMahasiswa: auth.isMahasiswa);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (auth.isMahasiswa && !_hasKrs) {
      return Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: navBg,
          foregroundColor: textPrimary,
          title: Text('Jadwal Kuliah', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: textPrimary)),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.lock_outline, size: 64, color: textSecondary),
              const SizedBox(height: 16),
              const Text('Jadwal Belum Tersedia', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Isi KRS dan tunggu persetujuan prodi terlebih dahulu.', textAlign: TextAlign.center, style: TextStyle(color: textSecondary)),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: navBg,
        foregroundColor: textPrimary,
        elevation: 0,
        leading: Navigator.canPop(context) ? IconButton(
          icon: Icon(Icons.arrow_back, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ) : null,
        title: Text(isDosen ? 'Jadwal Mengajar Saya' : 'Jadwal Kuliah', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: textPrimary)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1), child: Divider(height: 1, color: border)),
      ),
      body: Column(
        children: [
          Container(
            color: navBg,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: List.generate(5, (i) {
                final isActive = i == _selectedDay;
                final isToday = i == (DateTime.now().weekday > 5 ? 0 : DateTime.now().weekday - 1);
                final hasItems = _forDay(i, dosenId: isDosen ? dosenId : null, isMahasiswa: auth.isMahasiswa).isNotEmpty;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDay = i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isActive ? const Color(0xFF1565C0) : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isActive ? const Color(0xFF1565C0) : isToday ? const Color(0xFF1565C0) : border,
                        ),
                      ),
                      child: Column(children: [
                        Text(_days[i], style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: isActive ? Colors.white : isToday ? const Color(0xFF1565C0) : textSecondary,
                        )),
                        if (hasItems)
                          Container(width: 4, height: 4, margin: const EdgeInsets.only(top: 3),
                              decoration: BoxDecoration(
                                color: isActive ? Colors.white : const Color(0xFF1565C0),
                                shape: BoxShape.circle,
                              )),
                      ]),
                    ),
                  ),
                );
              }),
            ),
          ),
          Divider(height: 1, color: border),
          Expanded(
            child: today.isEmpty
                ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.event_available_outlined, size: 60, color: textSecondary),
                    const SizedBox(height: 12),
                    Text(isDosen ? 'Tidak ada jadwal mengajar ${_fullDays[_selectedDay]}' : 'Tidak ada jadwal ${_fullDays[_selectedDay]}', style: TextStyle(color: textSecondary, fontSize: 15)),
                  ]))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: today.length,
                    itemBuilder: (_, i) {
                      final s = today[i];
                      final color = _colorFromHex(s['color_hex'] as String?);
                      final cardBg = isDark ? const Color(0xFF1A2535) : Colors.white;
                      final dosenNama = s['dosen_nama'] as String? ?? '-';
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: border)),
                        child: Row(children: [
                          Container(width: 5, height: 100,
                              decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)))),
                          Expanded(child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
                                    child: Text(s['kode'] as String? ?? '', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color))),
                                const Spacer(),
                                Icon(Icons.access_time, size: 13, color: textSecondary),
                                const SizedBox(width: 3),
                                Text(s['jam'] as String? ?? '', style: TextStyle(fontSize: 12, color: textSecondary)),
                              ]),
                              const SizedBox(height: 6),
                              Text(s['matkul'] as String? ?? '', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textPrimary)),
                              const SizedBox(height: 4),
                              Row(children: [
                                Icon(Icons.person_outline, size: 13, color: textSecondary),
                                const SizedBox(width: 4),
                                Expanded(child: Text(dosenNama, style: TextStyle(fontSize: 12, color: textSecondary))),
                              ]),
                              const SizedBox(height: 2),
                              Row(children: [
                                Icon(Icons.room_outlined, size: 13, color: textSecondary),
                                const SizedBox(width: 4),
                                Text(s['ruangan'] as String? ?? '', style: TextStyle(fontSize: 12, color: textSecondary)),
                              ]),
                            ]),
                          )),
                        ]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
