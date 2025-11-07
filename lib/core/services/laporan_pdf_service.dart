import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class IuranData {
  final String nama;
  final String blok;
  final String bulan;
  final double jumlah;
  final bool lunas;

  IuranData(this.nama, this.blok, this.bulan, this.jumlah, this.lunas);
}

class LaporanPdfService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ambil data realtime dari Firestore
  Future<List<IuranData>> ambilDataIuran() async {
    final snapshot = await _firestore.collection('iuran').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return IuranData(
        data['nama'] ?? '-',
        data['blok'] ?? '-',
        data['bulan'] ?? '-',
        (data['jumlah'] ?? 0).toDouble(),
        data['lunas'] ?? false,
      );
    }).toList();
  }

  Future<void> generateAndPrintPdf(String periode) async {
    final pdf = pw.Document();
    final data = await ambilDataIuran();

    double totalPemasukan =
        data.where((x) => x.lunas).fold(0, (a, b) => a + b.jumlah);
    double totalTunggakan =
        data.where((x) => !x.lunas).fold(0, (a, b) => a + b.jumlah);

    final List<List<String>> tableData = [
      ['No', 'Nama Warga', 'Blok', 'Status', 'Jumlah'],
      ...data.asMap().entries.map((e) {
        final item = e.value;
        return [
          (e.key + 1).toString(),
          item.nama,
          item.blok,
          item.lunas ? 'Lunas' : 'Belum Bayar',
          _formatCurrency(item.jumlah),
        ];
      })
    ];

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          _buildHeader(periode),
          pw.SizedBox(height: 20),
          pw.Table.fromTextArray(
            headers: tableData.first,
            data: tableData.sublist(1),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.8),
            cellAlignment: pw.Alignment.centerLeft,
          ),
          pw.SizedBox(height: 20),
          _buildTotal(totalPemasukan, totalTunggakan),
        ],
        footer: (pw.Context context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text(
            'Halaman ${context.pageNumber} dari ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  pw.Widget _buildHeader(String periode) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Laporan Iuran Warga TiaraFin',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
        pw.Text('RT 001 / RW 002 Bukit Tiara',
            style: const pw.TextStyle(fontSize: 16)),
        pw.Text('Periode: $periode', style: const pw.TextStyle(fontSize: 14)),
        pw.Divider(thickness: 2),
      ],
    );
  }

  pw.Widget _buildTotal(double totalMasuk, double totalTunggakan) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            'Total Pemasukan: ${_formatCurrency(totalMasuk)}',
            style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.green800),
          ),
          pw.Text(
            'Total Tunggakan: ${_formatCurrency(totalTunggakan)}',
            style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.red800),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    final format =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return format.format(amount);
  }
}
