import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb; // ✅ Deteksi Web/HP
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:printing/printing.dart'; // ✅ Pastikan package 'printing' ada
import '../models/wood_transaction_model.dart';

class TransactionReportService {
  static Future<String> generateReport(
    List<WoodTransaction> transactions, {
    String filterType = "Semua",
    String printedBy = "Admin",
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateStr = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID').format(now);
    final filenameDate = DateFormat('yyyyMMdd_HHmmss').format(now);
    final filename = 'Laporan_Transaksi_$filenameDate.pdf';

    // Definisikan Font dan Style
    final titleStyle = pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold);
    final headerStyle = pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white);
    final cellStyle = const pw.TextStyle(fontSize: 9);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => _buildHeader(titleStyle, dateStr, filterType, printedBy),
        footer: (context) => _buildFooter(context),
        build: (context) {
          return [
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: {
                0: const pw.FixedColumnWidth(30),  // No
                1: const pw.FixedColumnWidth(80),  // Tanggal
                2: const pw.FixedColumnWidth(80),  // Kode TRX
                3: const pw.FlexColumnWidth(2),    // Kayu
                4: const pw.FixedColumnWidth(60),  // Tipe
                5: const pw.FixedColumnWidth(60),  // Jumlah
              },
              children: [
                // Header Tabel
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.green700),
                  children: [
                    _cell("No", style: headerStyle, align: pw.TextAlign.center),
                    _cell("Tanggal", style: headerStyle, align: pw.TextAlign.center),
                    _cell("Kode TRX", style: headerStyle, align: pw.TextAlign.center),
                    _cell("Nama Kayu", style: headerStyle, align: pw.TextAlign.left),
                    _cell("Tipe", style: headerStyle, align: pw.TextAlign.center),
                    _cell("Jumlah", style: headerStyle, align: pw.TextAlign.center),
                  ],
                ),
                // Data Tabel
                ...List.generate(transactions.length, (index) {
                  final t = transactions[index];
                  final isEven = index % 2 == 0;
                  final rowColor = isEven ? PdfColors.white : PdfColors.grey100;
                  
                  return pw.TableRow(
                    decoration: pw.BoxDecoration(color: rowColor),
                    children: [
                      _cell("${index + 1}", style: cellStyle, align: pw.TextAlign.center),
                      _cell(DateFormat('dd/MM/yy HH:mm').format(t.createdAt), style: cellStyle),
                      _cell(t.transactionCode, style: cellStyle),
                      _cell("${t.woodName}\n(${t.woodCode})", style: cellStyle),
                      _cell(_translateType(t.type), style: cellStyle, align: pw.TextAlign.center, color: _typeColor(t.type)),
                      _cell("${t.qty} ${t.woodUnit}", style: cellStyle, align: pw.TextAlign.right),
                    ],
                  );
                }),
              ],
            ),
          ];
        },
      ),
    );

    // ✅ LOGIKA PENYIMPANAN (Hybrid: Web & Mobile)
    try {
      final bytes = await pdf.save();

      // === JIKA DI WEB (CHROME) ===
      if (kIsWeb) {
        // Di Web, kita gunakan fitur 'sharePdf' dari plugin printing.
        // Ini akan memicu browser untuk mendownload file tersebut.
        await Printing.sharePdf(bytes: bytes, filename: filename);
        return "Folder Downloads Browser";
      } 
      
      // === JIKA DI HP (ANDROID/IOS) ===
      else {
        final dir = await getApplicationDocumentsDirectory();
        final file = File('${dir.path}/$filename');
        
        await file.writeAsBytes(bytes);
        await OpenFilex.open(file.path); // Buka otomatis di HP

        return file.path;
      }

    } catch (e) {
      throw Exception("Gagal memproses PDF: $e");
    }
  }

  // --- WIDGET HELPER (Sama seperti sebelumnya) ---
  static pw.Widget _buildHeader(pw.TextStyle style, String date, String filter, String user) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("LAPORAN GUDANG KAYU", style: style.copyWith(color: PdfColors.green800)),
            pw.Text("Dicetak oleh: $user", style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
          ],
        ),
        pw.Divider(color: PdfColors.green),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("Periode/Filter: $filter", style: const pw.TextStyle(fontSize: 12)),
            pw.Text("Tanggal Cetak: $date", style: const pw.TextStyle(fontSize: 12)),
          ],
        ),
        pw.SizedBox(height: 10),
      ],
    );
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Text(
        "Halaman ${context.pageNumber} dari ${context.pagesCount}",
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
      ),
    );
  }

  static pw.Widget _cell(
    String text, {
    pw.TextStyle? style,
    pw.TextAlign align = pw.TextAlign.left,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: style?.copyWith(color: color) ?? pw.TextStyle(fontSize: 9, color: color),
        textAlign: align,
      ),
    );
  }

  static String _translateType(String type) {
    switch (type) {
      case "IN": return "MASUK";
      case "OUT": return "KELUAR";
      case "DAMAGE": return "RUSAK";
      default: return type;
    }
  }

  static PdfColor _typeColor(String type) {
    switch (type) {
      case "IN": return PdfColors.green700;
      case "OUT": return PdfColors.blue700;
      case "DAMAGE": return PdfColors.orange700;
      default: return PdfColors.black;
    }
  }
}