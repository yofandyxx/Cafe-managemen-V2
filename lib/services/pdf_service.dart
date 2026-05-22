import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:scms_pro/core/utils/pdf_generator.dart';

class PdfService {
  static Future<File> generateAndSaveTransactionReport({
    required String cafeName,
    required List<Map<String, dynamic>> transactions,
    required DateTime startDate,
    required DateTime endDate,
    required int totalRevenue,
  }) async {
    final pdfData = await PdfGenerator.generateTransactionReport(
      cafeName: cafeName,
      transactions: transactions,
      startDate: startDate,
      endDate: endDate,
      totalRevenue: totalRevenue,
    );

    final output = await _savePdf(pdfData,
        'transaction_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
    return output;
  }

  static Future<File> generateAndSaveProductReport({
    required String cafeName,
    required List<Map<String, dynamic>> products,
    required DateTime date,
  }) async {
    final pdfData = await PdfGenerator.generateProductReport(
      cafeName: cafeName,
      products: products,
      date: date,
    );

    final output = await _savePdf(
        pdfData, 'product_report_${DateTime.now().millisecondsSinceEpoch}.pdf');
    return output;
  }

  static Future<File> _savePdf(Uint8List pdfData, String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(pdfData);
    return file;
  }

  static Future<void> sharePdf(File pdfFile) async {
    await Printing.sharePdf(
      bytes: await pdfFile.readAsBytes(),
      filename: pdfFile.uri.pathSegments.last,
    );
  }

  static Future<void> previewAndShare({
    required String cafeName,
    required List<Map<String, dynamic>> transactions,
    required DateTime startDate,
    required DateTime endDate,
    required int totalRevenue,
  }) async {
    final file = await generateAndSaveTransactionReport(
      cafeName: cafeName,
      transactions: transactions,
      startDate: startDate,
      endDate: endDate,
      totalRevenue: totalRevenue,
    );
    await sharePdf(file);
  }
}
