import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;

import '../../../domain/operations/entities/spk.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/marketing/entities/quotation.dart';
import '../../../domain/auth/entities/user.dart';

class SpkPdfBuilder {
  Future<Uint8List> build({
    required Spk spk,
    required Customer customer,
    required Survey survey,
    required Quotation quotation,
    required User? technician,
  }) async {
    final pdf = pw.Document();

    final logoData = await rootBundle.load('assets/images/logo_koheren.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.applyMargin(
          left: 2.54 * PdfPageFormat.cm,
          top: 2.54 * PdfPageFormat.cm,
          right: 2.54 * PdfPageFormat.cm,
          bottom: 2.54 * PdfPageFormat.cm,
        ),
        header: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Center(child: pw.Image(logoImage, height: 100)),
              pw.SizedBox(height: 25),
            ],
          );
        },
        footer: (pw.Context context) {
          return pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.SizedBox(height: 20),
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'Rukan Gading Bukit Indah Blok TC No. 6 Kelapa Gading - Jakarta Utara',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'Phone : 085100933285, 08118782827 Fax. (021) - 29451017',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
        build: (pw.Context context) {
          final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);
          final fmt = NumberFormat.currency(
            locale: 'id_ID',
            symbol: 'Rp. ',
            decimalDigits: 0,
          );

          // Calculate total area
          double totalArea = 0;
          if (survey.floors.isNotEmpty) {
            for (var floor in survey.floors) {
              totalArea += (floor.areaSqm ?? 0);
            }
          }

          return [
            pw.Center(
              child: pw.Text(
                'SURAT PERINTAH KERJA',
                style: bold.copyWith(
                  fontSize: 14,
                  decoration: pw.TextDecoration.underline,
                ),
              ),
            ),
            pw.SizedBox(height: 20),

            pw.Text(
              'Berdasarkan surat penawaran nomor : ${quotation.quotationNumber} Tanggal : ${DateFormat('dd MMMM yyyy', 'id_ID').format(quotation.quotationDate ?? quotation.createdAt)} yang disetujui, maka kami dari Pihak PT. KOHEREN ESHCC JAKARTA memberikan perintah kepada tenaga ahli kami untuk melaksanakan pekerjaan dengan data-data sebagai berikut : ',
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 15),

            _buildSectionRow(
              'I.',
              'PROYEK',
              customer.companyName?.isNotEmpty == true
                  ? '${customer.name} (${customer.companyName})'
                  : customer.name,
              isBoldVal: true,
            ),
            _buildSectionRow(
              '',
              'Alamat',
              '${survey.address}, ${survey.city ?? ''}',
            ),
            pw.SizedBox(height: 5),

            _buildSectionRow(
              'II.',
              'JENIS PEKERJAAN',
              survey.surveyType,
              isBoldVal: true,
            ),
            pw.SizedBox(height: 5),

            _buildSectionRow(
              'III.',
              'LUAS BANGUNAN',
              '${totalArea.toStringAsFixed(0)} M2',
            ),
            pw.SizedBox(height: 5),

            _buildSectionRow(
              'IV.',
              'MULAI DIKERJAKAN',
              DateFormat('dd MMMM yyyy', 'id_ID').format(spk.scheduleDate),
            ),
            pw.SizedBox(height: 5),

            _buildSectionRow(
              'V.',
              'BIAYA SERVICE',
              '${fmt.format(quotation.grandTotal)},- / ${totalArea > 0 ? totalArea.toStringAsFixed(0) : 0} M2',
            ),
            pw.SizedBox(height: 5),

            _buildSectionRow(
              'VI.',
              'TEKNISI',
              technician?.name ?? 'Tim Teknis',
            ),
            pw.SizedBox(height: 5),

            _buildSectionRow(
              'VII.',
              'GARANSI',
              '${quotation.warrantyYears} (${_terbilang(quotation.warrantyYears)}) Tahun',
              isBoldVal: true,
            ),
            pw.SizedBox(height: 5),

            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 30, child: pw.Text('VIII.', style: bold)),
                pw.SizedBox(
                  width: 120,
                  child: pw.Text('LAIN-LAIN', style: bold),
                ),
                pw.Text(': '),
                pw.Expanded(
                  child: pw.Text(
                    spk.notes?.isNotEmpty == true ? spk.notes! : '-',
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 30),

            pw.Text(
              'Demikian Surat Perintah Kerja ini kami sampaikan, agar dilaksanakan dengan sebaik-baiknya dengan penuh rasa tanggung jawab.',
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 30),

            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  children: [
                    pw.Text('Pemberi Tugas'),
                    pw.SizedBox(height: 60),
                    pw.Text('( Admin Operasional )', style: bold),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Pelaksana'),
                    pw.SizedBox(height: 60),
                    pw.Text(
                      '( ${technician?.name ?? "..................."} )',
                      style: bold,
                    ),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Mengetahui/Customer'),
                    pw.SizedBox(height: 60),
                    pw.Text('( ${customer.name} )', style: bold),
                  ],
                ),
              ],
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildSectionRow(
    String num,
    String title,
    String val, {
    bool isBoldVal = false,
  }) {
    final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(width: 30, child: pw.Text(num, style: bold)),
        pw.SizedBox(
          width: 120,
          child: pw.Text(title, style: num.isNotEmpty ? bold : null),
        ),
        pw.Text(': '),
        pw.Expanded(
          child: pw.Text(
            val,
            style: isBoldVal ? bold : null,
            textAlign: pw.TextAlign.justify,
          ),
        ),
      ],
    );
  }

  String _terbilang(int number) {
    if (number < 0) return "Minus ${_terbilang(-number)}";
    if (number == 0) return "Nol";
    return _terbilangHelper(number).trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  String _terbilangHelper(int number) {
    final List<String> huruf = [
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

    if (number < 12) return huruf[number];
    if (number < 20) return "${_terbilangHelper(number - 10)} Belas";
    if (number < 100) {
      return "${_terbilangHelper(number ~/ 10)} Puluh ${_terbilangHelper(number % 10)}";
    }
    return number.toString();
  }
}
