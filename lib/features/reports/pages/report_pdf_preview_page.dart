import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/report_models.dart';
import '../utils/report_pdf_builder.dart';

class ReportPdfPreviewPage extends StatelessWidget {
  const ReportPdfPreviewPage({
    super.key,
    required this.data,
    required this.reportTitle,
    required this.periodLabel,
    required this.startDate,
    required this.endDate,
  });

  final ReportData data;
  final String reportTitle;
  final String periodLabel;
  final DateTime startDate;
  final DateTime endDate;

  Future<Uint8List> _buildPdf() {
    return buildReportPdf(
      data: data,
      reportTitle: reportTitle,
      periodLabel: periodLabel,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preview PDF')),
      body: PdfPreview(
        build: (_) => _buildPdf(),
        canChangePageFormat: false,
        canChangeOrientation: false,
        allowPrinting: true,
        allowSharing: true,
      ),
    );
  }
}
