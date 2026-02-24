import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../../infrastructure/database/app_database.dart';

class ExportService {
  static final ExportService instance = ExportService._();
  ExportService._();

  final AppDatabase _db = AppDatabase();

  Future<List<Map<String, dynamic>>> _fetchData({DateTime? start, DateTime? end}) async {
    final db = await _db.database;
    String dateFilter = '';
    List<dynamic> args = [];

    if (start != null && end != null) {
      dateFilter = 'WHERE e.event_datetime >= ? AND e.event_datetime <= ?';
      args = [start.millisecondsSinceEpoch, end.millisecondsSinceEpoch];
    } else if (start != null) {
      dateFilter = 'WHERE e.event_datetime >= ?';
      args = [start.millisecondsSinceEpoch];
    } else if (end != null) {
      dateFilter = 'WHERE e.event_datetime <= ?';
      args = [end.millisecondsSinceEpoch];
    }

    final query = '''
      SELECT 
        e.event_datetime, e.title, e.category, e.event_type, e.notes,
        f.amount, f.currency, f.transaction_type, f.payment_method
      FROM life_events e
      LEFT JOIN financial_details f ON e.id = f.event_id
      $dateFilter
      ORDER BY e.event_datetime DESC
    ''';

    return await db.rawQuery(query, args);
  }

  Future<void> exportToCSV({DateTime? start, DateTime? end}) async {
    final data = await _fetchData(start: start, end: end);
    
    List<List<dynamic>> rows = [];
    rows.add([
      'Date', 'Time', 'Title', 'Event Type', 'Category', 'Transaction Type', 'Amount', 'Currency', 'Payment Method', 'Notes'
    ]);

    for (var row in data) {
      final dt = DateTime.fromMillisecondsSinceEpoch(row['event_datetime'] as int);
      rows.add([
        DateFormat('yyyy-MM-dd').format(dt),
        DateFormat('HH:mm').format(dt),
        row['title'] ?? '',
        row['event_type'] ?? '',
        row['category'] ?? '',
        row['transaction_type'] ?? '',
        row['amount'] ?? 0.0,
        row['currency'] ?? '',
        row['payment_method'] ?? '',
        row['notes'] ?? ''
      ]);
    }

    // Generate CSV
    String csv = const CsvEncoder().convert(rows);
    
    final Directory dir = await getApplicationDocumentsDirectory();
    final String path = '${dir.path}/life_ledger_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    
    final File file = File(path);
    await file.writeAsString(csv);
    
    await Share.shareXFiles([XFile(path)], text: 'Life Ledger Data Export (CSV)');
  }

  Future<void> exportToPDF({DateTime? start, DateTime? end}) async {
    final data = await _fetchData(start: start, end: end);
    final pdf = pw.Document();

    final currencyFormat = NumberFormat.currency(symbol: '', decimalDigits: 2);
    final dateFormat = DateFormat('MMM dd, yyyy');

    // Split data into chunks of ~30 items per page
    const int itemsPerPage = 30;
    for (int i = 0; i < data.length; i += itemsPerPage) {
      final chunk = data.skip(i).take(itemsPerPage).toList();
      
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (i == 0) ...[
                  pw.Header(
                    level: 0,
                    child: pw.Text('Life Ledger Data Export', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Text('Record count: ${data.length}', style: const pw.TextStyle(color: PdfColors.grey700)),
                  pw.SizedBox(height: 20),
                ],
                pw.Table.fromTextArray(
                  context: context,
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  headerHeight: 25,
                  cellHeight: 20,
                  cellAlignments: {
                    0: pw.Alignment.centerLeft,
                    1: pw.Alignment.centerLeft,
                    2: pw.Alignment.centerLeft,
                    3: pw.Alignment.centerRight,
                    4: pw.Alignment.centerRight,
                  },
                  cellStyle: const pw.TextStyle(fontSize: 9),
                  headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                  data: <List<String>>[
                    <String>['Date', 'Title', 'Category', 'Type', 'Amount'],
                    ...chunk.map((row) {
                      final dt = DateTime.fromMillisecondsSinceEpoch(row['event_datetime'] as int);
                      final amount = (row['amount'] ?? 0.0) as double;
                      final type = (row['transaction_type'] as String?) ?? '';
                      final symbol = (row['currency'] as String?) ?? 'INR';
                      
                      String fmtAmount = currencyFormat.format(amount);
                      if (type == 'expense' && amount > 0) fmtAmount = '-$fmtAmount';
                      
                      return [
                        dateFormat.format(dt),
                        (row['title'] as String?) ?? '',
                        (row['category'] as String?) ?? '',
                        type.toUpperCase(),
                        '$symbol $fmtAmount',
                      ];
                    }),
                  ],
                ),
                pw.Spacer(),
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text('Page ${(i / itemsPerPage).floor() + 1}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
                )
              ]
            );
          }
        )
      );
    }

    if (data.isEmpty) {
      pdf.addPage(
        pw.Page(
          build: (context) => pw.Center(child: pw.Text('No data found for this period.'))
        )
      );
    }

    final bytes = await pdf.save();
    final Directory dir = await getApplicationDocumentsDirectory();
    final String path = '${dir.path}/life_ledger_export_${DateTime.now().millisecondsSinceEpoch}.pdf';
    
    final File file = File(path);
    await file.writeAsBytes(bytes);
    
    await Share.shareXFiles([XFile(path)], text: 'Life Ledger Data Export (PDF)');
  }
}
