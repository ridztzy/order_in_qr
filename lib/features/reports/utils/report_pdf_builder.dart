import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/report_models.dart';

Future<Uint8List> buildReportPdf({
  required ReportData data,
  required String reportTitle,
  required String periodLabel,
  required DateTime startDate,
  required DateTime endDate,
}) async {
  final doc = pw.Document();
  final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');
  final generatedAt = DateFormat('dd MMM yyyy HH:mm', 'id_ID');
  final rangeText =
      '${dateFormat.format(startDate)} - ${dateFormat.format(endDate)}';

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      build: (context) {
        return [
          pw.Text(
            reportTitle,
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text('Periode: $periodLabel'),
          pw.Text('Rentang: $rangeText'),
          pw.Text('Dibuat: ${generatedAt.format(DateTime.now())}'),
          pw.SizedBox(height: 18),
          _buildSectionTitle('Ringkasan'),
          pw.SizedBox(height: 8),
          _buildKeyValueTable([
            _KeyValueRow('Omzet', _formatCurrency(data.totalRevenue)),
            _KeyValueRow('Order', data.totalOrders.toString()),
            _KeyValueRow('Item Terjual', data.totalItems.toString()),
            _KeyValueRow(
              'Rata-rata Order',
              _formatCurrency(data.avgOrderValue),
            ),
          ]),
          pw.SizedBox(height: 16),
          _buildSectionTitle('Detail'),
          pw.SizedBox(height: 8),
          _buildKeyValueTable([
            _KeyValueRow('Jam Ramai', data.peakHourLabel),
            _KeyValueRow(
              'Menu Terlaris',
              data.topMenuName == '-'
                  ? '-'
                  : '${data.topMenuName} (${data.topMenuQty}x)',
            ),
            _KeyValueRow('Pembayaran', data.paymentSummary),
          ]),
          pw.SizedBox(height: 16),
          _buildSectionTitle('Grafik Penjualan'),
          pw.SizedBox(height: 8),
          _buildChartTable(data.chartPoints),
        ];
      },
    ),
  );

  return doc.save();
}

pw.Widget _buildSectionTitle(String text) {
  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: 6),
    decoration: pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(width: 1, color: PdfColors.grey300),
      ),
    ),
    child: pw.Text(
      text,
      style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
    ),
  );
}

pw.Widget _buildKeyValueTable(List<_KeyValueRow> rows) {
  return pw.Table(
    columnWidths: {
      0: const pw.FlexColumnWidth(2),
      1: const pw.FlexColumnWidth(3),
    },
    children: rows.map((row) {
      return pw.TableRow(
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            child: pw.Text(row.label),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            child: pw.Text(row.value),
          ),
        ],
      );
    }).toList(),
  );
}

pw.Widget _buildChartTable(List<ChartPoint> points) {
  if (points.isEmpty) {
    return pw.Text('Tidak ada data grafik.');
  }

  final rows = points.map((point) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          child: pw.Text(point.label),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          child: pw.Text(_formatCurrency(point.value)),
        ),
      ],
    );
  }).toList();

  return pw.Table(
    columnWidths: {
      0: const pw.FlexColumnWidth(2),
      1: const pw.FlexColumnWidth(3),
    },
    children: [
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey200),
        children: [
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            child: pw.Text(
              'Label',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 6),
            child: pw.Text(
              'Total',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
      ...rows,
    ],
  );
}

String _formatCurrency(double value) {
  final formatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  return formatter.format(value);
}

class _KeyValueRow {
  final String label;
  final String value;
  _KeyValueRow(this.label, this.value);
}
