import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;

import '../../../domain/crm/entities/customer.dart';

class CustomerListPdfBuilder {
  Future<Uint8List> build({required List<Customer> customers}) async {
    final pdf = pw.Document();

    final logoData = await rootBundle.load('assets/images/logo_koheren.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape.applyMargin(
          left: 1.5 * PdfPageFormat.cm,
          top: 1.5 * PdfPageFormat.cm,
          right: 1.5 * PdfPageFormat.cm,
          bottom: 1.5 * PdfPageFormat.cm,
        ),
        header: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Image(logoImage, height: 60),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'DAFTAR NASABAH (CUSTOMER)',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        'Tanggal Cetak: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}',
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
        footer: (pw.Context context) {
          return pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Divider(),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'PT. KOHEREN ESHCC JAKARTA',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
            ],
          );
        },
        build: (pw.Context context) {
          return [
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(width: 0.5, color: PdfColors.grey400),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
                fontSize: 10,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blueGrey700,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellPadding: const pw.EdgeInsets.all(5),
              columnWidths: {
                0: const pw.FixedColumnWidth(30), // No
                1: const pw.FlexColumnWidth(2), // Nama
                2: const pw.FlexColumnWidth(2), // Perusahaan
                3: const pw.FlexColumnWidth(1), // Tipe
                4: const pw.FlexColumnWidth(3), // Alamat Utama
                5: const pw.FlexColumnWidth(1.5), // Telepon
                6: const pw.FlexColumnWidth(2), // PIC
              },
              headers: [
                'No',
                'Nama Lengkap',
                'Perusahaan',
                'Tipe',
                'Alamat Utama',
                'Telepon',
                'PIC',
              ],
              data: List<List<String>>.generate(customers.length, (index) {
                final c = customers[index];
                final alamat = c.locations.isNotEmpty
                    ? c.locations.first.address
                    : '-';
                final perusahan = c.companyName?.isNotEmpty == true
                    ? c.companyName!
                    : '-';
                final pic = c.type == 'Kontraktor' && c.pics.isNotEmpty
                    ? c.pics.join(', ')
                    : (c.marketingPic ?? '-');

                return [
                  '${index + 1}',
                  c.name,
                  perusahan,
                  c.type,
                  alamat,
                  c.phone ?? '-',
                  pic,
                ];
              }),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }
}
