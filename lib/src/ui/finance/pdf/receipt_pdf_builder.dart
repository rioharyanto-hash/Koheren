import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;

import '../../../domain/finance/entities/invoice.dart';
import '../../../domain/crm/entities/customer.dart';

class ReceiptPdfBuilder {
  Future<Uint8List> build({
    required Invoice invoice,
    required Customer customer,
  }) async {
    final pdf = pw.Document();

    // Load company logo
    final logoData = await rootBundle.load('assets/images/logo_koheren.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat
            .a4
            .landscape, // Receipts often landscape or half-page, but let's stick to A4 or standard
        // Actually Kwitansi often small format, but A4 Landscape split is common. Let's use A5 or just A4 Landscape.
        // Let's use A4 Landscape for now as it mimics typical wide receipt books.
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(20),
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 2)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                _buildHeader(invoice, logoImage),
                pw.SizedBox(height: 20),
                _buildBody(invoice, customer),
                pw.SizedBox(height: 20),
                _buildFooter(invoice, customer),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(Invoice invoice, pw.MemoryImage logoImage) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Image(logoImage, width: 140, height: 44),
            pw.SizedBox(width: 10),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'PT. KARYA OPTIMA HERBAL ENJINIRING',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'PEST CONTROL & TERMITE CONTROL SERVICES',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
          ],
        ),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey300,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(
            'KWITANSI / RECEIPT',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildBody(Invoice invoice, Customer customer) {
    return pw.Column(
      children: [
        _buildRow('No.', invoice.invoiceNumber),
        _buildRow('Telah Terima Dari', customer.name),
        _buildRow(
          'Uang Sejumlah',
          '# ${_terbilang(invoice.grandTotal)} Rupiah #',
          isBold: true,
          isItalic: true,
          backgroundColor: PdfColors.grey200,
        ),
        _buildRow(
          'Untuk Pembayaran',
          'Pekerjaan Pest Control / Termite Control (Invoice: ${invoice.invoiceNumber})',
        ), // Dynamic description if available
      ],
    );
  }

  pw.Widget _buildRow(
    String label,
    String value, {
    bool isBold = false,
    bool isItalic = false,
    PdfColor? backgroundColor,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 150,
            child: pw.Text(
              '$label :',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(
            child: pw.Container(
              padding: backgroundColor != null
                  ? const pw.EdgeInsets.symmetric(horizontal: 4)
                  : null,
              color: backgroundColor,
              child: pw.Text(
                value,
                style: pw.TextStyle(
                  fontWeight: isBold ? pw.FontWeight.bold : null,
                  fontStyle: isItalic ? pw.FontStyle.italic : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(Invoice invoice, Customer customer) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
    );

    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(8),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(width: 2),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Text(
            currencyFormat.format(invoice.grandTotal),
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
        ),

        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text(
              'Jakarta, ${DateFormat('d MMMM yyyy', 'id_ID').format(invoice.createdAt)}',
            ), // Date
            pw.Text('PT. KARYA OPTIMA HERBAL ENJINIRING'),
            pw.SizedBox(height: 50),
            pw.Text(
              '( Finance )',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  String _terbilang(double amount) {
    if (amount == 0) return "Nol";

    final units = [
      "",
      "Satu",
      "Dua",
      "Tiga",
      "Empat",
      "Lima",
      "Enam",
      "Tujuh",
      "Delapan",
      "Sembilan",
      "Sepuluh",
      "Sebelas",
    ];

    String convert(int n) {
      if (n < 12) return " ${units[n]}";
      if (n < 20) return "${convert(n - 10)} Belas";
      if (n < 100) return "${convert(n ~/ 10)} Puluh${convert(n % 10)}";
      if (n < 200) return " Seratus${convert(n - 100)}";
      if (n < 1000) return "${convert(n ~/ 100)} Ratus${convert(n % 100)}";
      if (n < 2000) return " Seribu${convert(n - 1000)}";
      if (n < 1000000) return "${convert(n ~/ 1000)} Ribu${convert(n % 1000)}";
      if (n < 1000000000) {
        return "${convert(n ~/ 1000000)} Juta${convert(n % 1000000)}";
      }
      return ""; // Simplified for reasonable amounts
    }

    return convert(amount.toInt()).trim();
  }
}
