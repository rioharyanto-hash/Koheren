import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';

class PdfService {
  Future<void> printDocument({
    required String title,
    required Future<Uint8List> Function(PdfPageFormat) build,
  }) async {
    if (Platform.isWindows) {
      final bytes = await build(PdfPageFormat.a4);
      final dir = await getApplicationDocumentsDirectory();
      // Replace invalid filename characters
      final safeTitle = title.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
      final file = File('${dir.path}\\$safeTitle.pdf');
      await file.writeAsBytes(bytes);

      // Open with default PDF viewer on Windows
      await Process.run('explorer', [file.path]);
    } else {
      await Printing.layoutPdf(onLayout: build, name: title);
    }
  }

  Future<void> shareDocument({
    required String title,
    required Uint8List bytes,
    String? fileName,
  }) async {
    await Printing.sharePdf(bytes: bytes, filename: fileName ?? '$title.pdf');
  }

  /// Helper to load fonts if needed custom fonts
  Future<pw.Font> loadFont() async {
    final fontData = await rootBundle.load("assets/fonts/OpenSans-Regular.ttf");
    return pw.Font.ttf(fontData);
  }
}
