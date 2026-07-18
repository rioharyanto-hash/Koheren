import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;

import '../../../domain/survey/entities/survey.dart';

class SurveyPdfBuilder {
  Future<Uint8List> build({required Survey survey}) async {
    final pdf = pw.Document();

    final logoData = await rootBundle.load('assets/images/logo_koheren.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.applyMargin(
          left: 2.0 * PdfPageFormat.cm,
          top: 2.0 * PdfPageFormat.cm,
          right: 2.0 * PdfPageFormat.cm,
          bottom: 2.0 * PdfPageFormat.cm,
        ),
        header: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Image(logoImage, height: 60),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'LAPORAN HASIL SURVEY',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Tanggal Cetak: ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 15),
              pw.Divider(),
              pw.SizedBox(height: 15),
            ],
          );
        },
        build: (pw.Context context) {
          final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);

          return [
            // INFORMASI NASABAH
            pw.Text('INFORMASI NASABAH', style: bold.copyWith(fontSize: 14)),
            pw.SizedBox(height: 10),
            _buildInfoRow('Nama / Perusahaan', survey.prospectName),
            _buildInfoRow(
              'Alamat Lokasi',
              '${survey.address}\n${survey.city ?? ''}',
            ),
            _buildInfoRow('Tipe Bangunan', survey.buildingType ?? '-'),
            _buildInfoRow('Tipe Survey', survey.surveyType),
            _buildInfoRow(
              'Tanggal Survey',
              DateFormat('dd MMMM yyyy', 'id_ID').format(survey.surveyDate),
            ),
            _buildInfoRow('Status', survey.status.toUpperCase()),
            pw.SizedBox(height: 20),

            // HASIL SURVEY / TEMUAN
            pw.Text(
              'HASIL SURVEY & TEMUAN',
              style: bold.copyWith(fontSize: 14),
            ),
            pw.SizedBox(height: 10),
            if (survey.floors.isEmpty)
              pw.Text('Belum ada data lantai dan temuan.')
            else
              ...survey.floors.map((floor) {
                return pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 15),
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey400),
                    borderRadius: const pw.BorderRadius.all(
                      pw.Radius.circular(5),
                    ),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text(
                            floor.floorName ?? 'Lantai ${floor.floorNumber}',
                            style: bold.copyWith(fontSize: 12),
                          ),
                          pw.Text('${floor.areaSqm ?? '-'} m²', style: bold),
                        ],
                      ),
                      pw.SizedBox(height: 10),
                      if (floor.pestFindings.isNotEmpty) ...[
                        pw.Text('Temuan Hama:', style: bold),
                        ...floor.pestFindings.map((t) => pw.Text('• $t')),
                        pw.SizedBox(height: 8),
                      ],
                      if (floor.recommendations?.isNotEmpty == true) ...[
                        pw.Text('Rekomendasi:', style: bold),
                        pw.Text(floor.recommendations!),
                      ],
                    ],
                  ),
                );
              }),

            pw.SizedBox(height: 20),
            pw.Text('CATATAN TAMBAHAN', style: bold.copyWith(fontSize: 14)),
            pw.SizedBox(height: 10),
            pw.Text(survey.notes?.isNotEmpty == true ? survey.notes! : '-'),

            pw.SizedBox(height: 50),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  children: [
                    pw.Text('Mengetahui,'),
                    pw.SizedBox(height: 60),
                    pw.Text('( Nasabah )', style: bold),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Surveyor,'),
                    pw.SizedBox(height: 60),
                    pw.Text('( PT. KOHEREN ESHCC )', style: bold),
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

  pw.Widget _buildInfoRow(String title, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              title,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text(': '),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }
}
