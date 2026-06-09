import 'package:barcode_widget/barcode_widget.dart' as bw;
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class KrsPrintService {
  static Future<void> showPrintPreview(
    BuildContext context, {
    required String npm,
    required String nama,
    required String jurusan,
    required String kelas,
    required String semester,
    required String tahunAkademik,
    required List<Map<String, dynamic>> krsItems,
    required Map<String, String> dosenByKode,
  }) async {
    final barcodeData = 'KRS-$npm-${DateTime.now().millisecondsSinceEpoch}';
    final totalSks = krsItems.fold<int>(0, (s, k) => s + ((k['sks'] as int?) ?? 0));

    await showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              _krsDocument(
                npm: npm, nama: nama, jurusan: jurusan, kelas: kelas,
                semester: semester, tahunAkademik: tahunAkademik,
                krsItems: krsItems, dosenByKode: dosenByKode,
                barcodeData: barcodeData, totalSks: totalSks,
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close, size: 18),
                  label: const Text('Tutup'),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton.icon(
                  onPressed: () => _downloadPdf(
                    npm: npm, nama: nama, jurusan: jurusan, kelas: kelas,
                    semester: semester, tahunAkademik: tahunAkademik,
                    krsItems: krsItems, dosenByKode: dosenByKode,
                    barcodeData: barcodeData, totalSks: totalSks,
                  ),
                  icon: const Icon(Icons.download, size: 18),
                  label: const Text('Download PDF'),
                )),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  static Widget _krsDocument({
    required String npm, required String nama, required String jurusan,
    required String kelas, required String semester, required String tahunAkademik,
    required List<Map<String, dynamic>> krsItems,
    required Map<String, String> dosenByKode,
    required String barcodeData, required int totalSks,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFF1565C0), width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Center(child: Text('STMIK KAPUTAMA BINJAI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)))),
        const Center(child: Text('KARTU RENCANA STUDI (KRS)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        const Divider(height: 24),
        _row('NPM', npm), _row('Nama', nama), _row('Jurusan', jurusan),
        _row('Kelas', kelas), _row('Semester', semester), _row('Tahun Akademik', tahunAkademik),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(border: Border.all(color: const Color(0xFFDDDDDD))),
          child: Column(children: [
            Container(
              color: const Color(0xFF1565C0),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: const Row(children: [
                Expanded(flex: 1, child: Text('Kode', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                Expanded(flex: 3, child: Text('Mata Kuliah', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                Expanded(flex: 2, child: Text('Dosen', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                Expanded(child: Text('SKS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              ]),
            ),
            ...krsItems.map((k) {
              final kode = k['kode_mk'] as String? ?? '';
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
                child: Row(children: [
                  Expanded(flex: 1, child: Text(kode, style: const TextStyle(fontSize: 10))),
                  Expanded(flex: 3, child: Text(k['nama_mk'] as String? ?? '', style: const TextStyle(fontSize: 10))),
                  Expanded(flex: 2, child: Text(dosenByKode[kode] ?? '-', style: const TextStyle(fontSize: 9))),
                  Expanded(child: Text('${k['sks']}', style: const TextStyle(fontSize: 10), textAlign: TextAlign.center)),
                ]),
              );
            }),
          ]),
        ),
        const SizedBox(height: 8),
        Text('Total SKS: $totalSks  •  Jumlah MK: ${krsItems.length}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Center(
          child: Column(children: [
            bw.BarcodeWidget(barcode: bw.Barcode.code128(), data: barcodeData, width: 220, height: 60, drawText: true),
            const SizedBox(height: 4),
            Text(barcodeData, style: const TextStyle(fontSize: 9, color: Color(0xFF888888))),
            const Text('Bawa KRS ini saat ujian', style: TextStyle(fontSize: 9, fontStyle: FontStyle.italic, color: Color(0xFF888888))),
          ]),
        ),
      ]),
    );
  }

  static Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [
      SizedBox(width: 110, child: Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF666666)))),
      Text(': $value', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
    ]),
  );

  static Future<void> _downloadPdf({
    required String npm, required String nama, required String jurusan,
    required String kelas, required String semester, required String tahunAkademik,
    required List<Map<String, dynamic>> krsItems,
    required Map<String, String> dosenByKode,
    required String barcodeData, required int totalSks,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Center(child: pw.Text('STMIK KAPUTAMA BINJAI', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold))),
          pw.Center(child: pw.Text('KARTU RENCANA STUDI (KRS)', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold))),
          pw.SizedBox(height: 16),
          pw.Text('NPM: $npm'), pw.Text('Nama: $nama'), pw.Text('Jurusan: $jurusan'),
          pw.Text('Kelas: $kelas'), pw.Text('Semester: $semester'), pw.Text('TA: $tahunAkademik'),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headers: ['Kode', 'Mata Kuliah', 'Dosen', 'SKS'],
            data: krsItems.map((k) {
              final kode = k['kode_mk'] as String? ?? '';
              return [kode, k['nama_mk'], dosenByKode[kode] ?? '-', '${k['sks']}'];
            }).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
            cellStyle: const pw.TextStyle(fontSize: 9),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Total SKS: $totalSks  |  MK: ${krsItems.length}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 16),
          pw.BarcodeWidget(barcode: pw.Barcode.code128(), data: barcodeData, width: 200, height: 50),
          pw.SizedBox(height: 4),
          pw.Text(barcodeData, style: const pw.TextStyle(fontSize: 8)),
        ]),
      ),
    );
    await Printing.layoutPdf(onLayout: (_) async => pdf.save());
  }
}
