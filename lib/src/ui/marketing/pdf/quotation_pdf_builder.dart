import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter/services.dart' show rootBundle;

import '../../../domain/marketing/entities/quotation.dart';
import '../../../domain/crm/entities/customer.dart';
import '../../../domain/crm/entities/location.dart';
import '../../../domain/survey/entities/survey.dart';
import '../../../domain/auth/entities/user.dart';

class QuotationPdfBuilder {
  Future<Uint8List> build({
    required Quotation quotation,
    required Customer customer,
    required CustomerLocation location,
    required Survey survey,
    required User? sales,
  }) async {
    final pdf = pw.Document();

    // Load company logo based on user request
    final logoData = await rootBundle.load('assets/images/logo_koheren.png');
    final logoImage = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.applyMargin(
          left: 2.54 * PdfPageFormat.cm,
          top: 1.6 * PdfPageFormat.cm,
          right: 2.54 * PdfPageFormat.cm,
          bottom: 2.54 * PdfPageFormat.cm,
        ),
        header: (pw.Context context) {
          return pw.Column(
            children: [
              pw.Center(child: pw.Image(logoImage, height: 80)),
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

          return [
            // NOMOR & TANGGAL
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Row(
                  children: [
                    pw.SizedBox(width: 130, child: pw.Text('Nomor')),
                    pw.Text(': ${quotation.quotationNumber}'),
                  ],
                ),
                pw.Text(
                  'Jakarta, ${DateFormat('d MMMM yyyy', 'id_ID').format(quotation.quotationDate ?? quotation.createdAt)}',
                ),
              ],
            ),
            pw.SizedBox(height: 15),

            // KEPADA YTH
            pw.Text('Kepada Yth.'),
            pw.Text(customer.name, style: bold),
            if (customer.companyName != null &&
                customer.companyName!.isNotEmpty)
              pw.Text(customer.companyName!),
            pw.Text(location.address),
            if (location.city != null && location.city != '-')
              pw.Text(location.city!),
            pw.SizedBox(height: 20),

            // DENGAN HORMAT
            pw.Text('Dengan hormat,'),
            pw.SizedBox(height: 10),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 130, child: pw.Text('Perihal')),
                pw.Text(': '),
                pw.Expanded(
                  child: pw.Text(
                    quotation.subject ?? 'Surat Penawaran Termite Control',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      decoration: pw.TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Bersama ini kami sampaikan penawaran ${quotation.subject?.contains("Pest") == true ? "Pest Control" : "Pengendalian Rayap (Termite Control)"} sebagai berikut :',
              textAlign: pw.TextAlign.justify,
            ),
            pw.SizedBox(height: 15),

            // I. PROYEK
            _buildSectionRow(
              'I.',
              'Proyek',
              customer.companyName != null && customer.companyName!.isNotEmpty
                  ? 'Komersial / Perusahaan'
                  : 'Rumah Tinggal',
              isBoldVal: true,
            ),
            _buildSectionRow('', 'Alamat', location.address),
            pw.SizedBox(height: 15),

            // II. SCOPE PEKERJAAN
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 30, child: pw.Text('II.', style: bold)),
                pw.Expanded(
                  child: pw.Text(
                    'Scope pekerjaan dengan sistem pra konstruksi sebagai berikut :',
                    style: bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 30),
              child: _buildParagraphs(quotation.scopeOfWork ?? ''),
            ),
            pw.SizedBox(height: 15),

            // III. BAHAN
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 30, child: pw.Text('III.', style: bold)),
                pw.Expanded(
                  child: pw.Text(
                    'Adapun bahan yang dipakai adalah sebagai berikut :',
                    style: bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 30),
              child: _buildParagraphs(quotation.materials ?? ''),
            ),
            pw.SizedBox(height: 15),

            // IV. LUAS BANGUNAN
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 30, child: pw.Text('IV.', style: bold)),
                pw.SizedBox(
                  width: 100,
                  child: pw.Text('Luas bangunan', style: bold),
                ),
                pw.Text(': '),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 140),
              child: pw.Column(children: _buildAreaRows(survey)),
            ),
            pw.SizedBox(height: 15),

            // V. JUMLAH BIAYA
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 30, child: pw.Text('V.', style: bold)),
                pw.Expanded(
                  child: pw.Text(
                    'Jumlah biaya untuk pekerjaan ${quotation.subject?.contains("Pest") == true ? "Pest Control" : "Termite Control"}, sebagai berikut :',
                    style: bold,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 5),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: 30),
              child: pw.Column(
                children: [
                  _buildCostRow(
                    'Harga',
                    '=',
                    quotation.totalAmount,
                    underline:
                        quotation.discountPercent == 0 && !quotation.includeTax,
                  ),
                  if (quotation.discountPercent > 0)
                    _buildCostRow(
                      'Discount ${quotation.discountPercent.toStringAsFixed(0)}%',
                      '=',
                      quotation.totalAmount * (quotation.discountPercent / 100),
                      isDiscount: true,
                      underline: !quotation.includeTax,
                    ),
                  if (quotation.includeTax)
                    _buildCostRow(
                      'PPN 11%',
                      '=',
                      quotation.taxAmount,
                      isTax: true,
                      underline: true,
                    ),
                  _buildCostRow(
                    'Total Harga',
                    '=',
                    quotation.grandTotal,
                    isTotal: true,
                  ),
                  pw.SizedBox(height: 5),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.SizedBox(
                        width: 100,
                        child: pw.Text('Terbilang', style: bold),
                      ),
                      pw.Text(': ', style: bold),
                      pw.Expanded(
                        child: pw.Text(
                          '${_terbilang(quotation.grandTotal.toInt())} Rupiah.',
                          style: pw.TextStyle(fontStyle: pw.FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // VI. GARANSI
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 30, child: pw.Text('VI.', style: bold)),
                pw.SizedBox(width: 100, child: pw.Text('Garansi', style: bold)),
                pw.Text(': '),
                pw.Expanded(
                  child: pw.Text(
                    '${quotation.warrantyYears} (${_terbilang(quotation.warrantyYears)}) Tahun, terhitung sejak pekerjaan dimulai, dalam arti apabila dalam jangka waktu tersebut masih timbul hama pada bangunan tersebut maka kami akan segera mengadakan service ulang tanpa dipungut biaya apapun / cuma-cuma pada tempat dimana timbulnya hama.',
                    textAlign: pw.TextAlign.justify,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 15),

            // VII. CATATAN
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(width: 30, child: pw.Text('VII.', style: bold)),
                pw.SizedBox(width: 100, child: pw.Text('Catatan', style: bold)),
                pw.Text(': '),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: () {
                      int index = 1;
                      final List<pw.Widget> bullets = [];
                      if (quotation.includeTax) {
                        bullets.add(
                          _buildBulletRow(
                            '${index++}.',
                            'Harga diatas nett dan sudah termasuk PPN 11%.',
                          ),
                        );
                      }
                      bullets.add(
                        _buildBulletRow(
                          '${index++}.',
                          'Cara pembayaran : ${quotation.paymentTerm ?? ''}',
                        ),
                      );
                      bullets.add(
                        _buildBulletRow(
                          '${index++}.',
                          'Pelaksanaan pekerjaan sesuai dengan dilapangan setiap hari kerja Senin sampai dengan Sabtu.',
                        ),
                      );
                      bullets.add(
                        _buildBulletRow(
                          '${index++}.',
                          'Penawaran berlaku selama 1 (satu) bulan.',
                        ),
                      );
                      return bullets;
                    }(),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 30),

            // FOOTER
            pw.Text(
              'Demikianlah penawaran kami, atas perhatian dan kerjasamanya kami ucapkan terima kasih.',
            ),
            pw.SizedBox(height: 20),
            pw.Text('Hormat kami,'),
            pw.SizedBox(height: 60),
            pw.Text(
              sales?.name ?? customer.marketingPic ?? 'Marketing / Sales',
              style: pw.TextStyle(
                decoration: pw.TextDecoration.underline,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text('Marketing Department'),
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
          width: 100,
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

  List<pw.Widget> _buildAreaRows(Survey survey) {
    if (survey.floors.isEmpty) {
      return [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(width: 20, child: pw.Text('a.')),
            pw.SizedBox(width: 100, child: pw.Text('Luas Area')),
            pw.Text('= 0 M2 (Estimasi)'),
          ],
        ),
      ];
    }

    final List<pw.Widget> rows = [];
    final letters = [
      'a.',
      'b.',
      'c.',
      'd.',
      'e.',
      'f.',
      'g.',
      'h.',
      'i.',
      'j.',
    ];

    final sortedFloors = survey.floors.toList()
      ..sort((a, b) => a.floorNumber.compareTo(b.floorNumber));

    for (int i = 0; i < sortedFloors.length; i++) {
      final floor = sortedFloors[i];
      final area = floor.areaSqm ?? 0;
      final letter = i < letters.length ? letters[i] : '-';

      rows.add(
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(width: 20, child: pw.Text(letter)),
            pw.SizedBox(
              width: 100,
              child: pw.Text(floor.floorName ?? 'Lantai ${floor.floorNumber}'),
            ),
            pw.Text('= '),
            pw.Expanded(child: pw.Text('${area.toStringAsFixed(0)} M2')),
          ],
        ),
      );
    }
    return rows;
  }

  pw.Widget _buildCostRow(
    String title,
    String symbol,
    double amount, {
    bool isDiscount = false,
    bool isTax = false,
    bool isTotal = false,
    bool underline = false,
  }) {
    final fmt = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp. ',
      decimalDigits: 0,
    );
    final bold = pw.TextStyle(fontWeight: pw.FontWeight.bold);

    pw.Widget rightPart = pw.Row(
      children: [
        pw.Text('$symbol '),
        pw.SizedBox(
          width: 100,
          child: pw.Text(
            '${fmt.format(amount)},-',
            style: isTotal ? bold : null,
            textAlign: pw.TextAlign.right,
          ),
        ),
      ],
    );

    if (underline) {
      rightPart = pw.Container(
        decoration: const pw.BoxDecoration(
          border: pw.Border(bottom: pw.BorderSide(width: 1)),
        ),
        child: rightPart,
      );
    }

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 100,
          child: pw.Text(title, style: isTotal ? bold : null),
        ),
        rightPart,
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
    if (number < 200) return "Seratus ${_terbilangHelper(number - 100)}";
    if (number < 1000) {
      return "${_terbilangHelper(number ~/ 100)} Ratus ${_terbilangHelper(number % 100)}";
    }
    if (number < 2000) return "Seribu ${_terbilangHelper(number - 1000)}";
    if (number < 1000000) {
      return "${_terbilangHelper(number ~/ 1000)} Ribu ${_terbilangHelper(number % 1000)}";
    }
    if (number < 1000000000) {
      return "${_terbilangHelper(number ~/ 1000000)} Juta ${_terbilangHelper(number % 1000000)}";
    }
    return "${_terbilangHelper(number ~/ 1000000000)} Miliar ${_terbilangHelper(number % 1000000000)}";
  }

  pw.Widget _buildParagraphs(String text) {
    if (text.isEmpty) return pw.SizedBox();

    final lines = text.split('\n');
    final widgets = <pw.Widget>[];

    for (final line in lines) {
      if (line.trim().isEmpty) {
        widgets.add(pw.SizedBox(height: 5));
        continue;
      }

      final bulletMatch = RegExp(
        r'^(\s*)([-•]|[a-zA-Z]\.|\d+\.)\s+(.*)$',
      ).firstMatch(line);

      if (bulletMatch != null) {
        final leadingSpaces = bulletMatch.group(1)!;
        final bulletStr = bulletMatch.group(2)!;
        final content = bulletMatch.group(3)!;

        double leftPad = leadingSpaces.length * 5.0;

        widgets.add(
          pw.Padding(
            padding: pw.EdgeInsets.only(left: leftPad, bottom: 2),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 25,
                  child: pw.Text(bulletStr, textAlign: pw.TextAlign.left),
                ),
                pw.Expanded(
                  child: pw.Text(
                    content.trim(),
                    textAlign: pw.TextAlign.justify,
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        final spaceMatch = RegExp(r'^(\s+)(.*)$').firstMatch(line);
        double leftPad = 0;
        String content = line.trim();

        if (spaceMatch != null) {
          final leadingSpaces = spaceMatch.group(1)!;
          content = spaceMatch.group(2)!;
          leftPad = leadingSpaces.length * 5.0 + 25.0;
        }

        final colonMatch = RegExp(r'^([^:]+?)\s*:\s*(.*)$').firstMatch(content);
        if (colonMatch != null && colonMatch.group(1)!.length < 40) {
          widgets.add(
            pw.Padding(
              padding: pw.EdgeInsets.only(left: leftPad, bottom: 2),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(
                    width: 90,
                    child: pw.Text(colonMatch.group(1)!.trim()),
                  ),
                  pw.Text(' : '),
                  pw.Expanded(
                    child: pw.Text(
                      colonMatch.group(2)!.trim(),
                      textAlign: pw.TextAlign.justify,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          widgets.add(
            pw.Padding(
              padding: pw.EdgeInsets.only(left: leftPad, bottom: 2),
              child: pw.Text(content, textAlign: pw.TextAlign.justify),
            ),
          );
        }
      }
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: widgets,
    );
  }

  pw.Widget _buildBulletRow(String bullet, String content) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 20, child: pw.Text(bullet)),
          pw.Expanded(child: pw.Text(content, textAlign: pw.TextAlign.justify)),
        ],
      ),
    );
  }
}
