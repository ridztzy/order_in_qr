import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/report_controller.dart';
import '../models/report_models.dart';
import '../pages/report_pdf_preview_page.dart';
import '../utils/report_pdf_builder.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key});

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  String _searchQuery = '';
  ReportFilter _selectedFilter = ReportFilter.today;
  double _appBarElevation = 0;

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(reportDataProvider(_selectedFilter));
    final reportData = reportAsync.asData?.value;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: _buildReportAppBar(reportData),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels > 10 && _appBarElevation == 0) {
            setState(() => _appBarElevation = 1);
          } else if (notification.metrics.pixels <= 10 &&
              _appBarElevation == 1) {
            setState(() => _appBarElevation = 0);
          }
          return false;
        },
        child: RefreshIndicator(
          color: AppPallete.greenPrimary,
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[800]!
              : Colors.white,
          displacement: 40,
          strokeWidth: 3,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 300));
            ref.invalidate(reportDataProvider(_selectedFilter));
          },
          child: reportAsync.when(
            data: (data) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                children: [
                  _buildSummarySection(context, data),
                  const SizedBox(height: 18),
                  _buildChartPlaceholder(context, data),
                  const SizedBox(height: 18),
                  _buildReportList(context, data),
                ],
              );
            },
            loading: () => ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
              children: [
                _buildLoadingCard(context, 'Memuat ringkasan laporan...'),
              ],
            ),
            error: (err, stack) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
              children: [_buildErrorCard(context, err.toString())],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildReportAppBar(ReportData? reportData) {
    final filterLabel = _getFilterLabel(_selectedFilter);
    final canExport = reportData != null;
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Laporan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
          Text(
            'Periode: $filterLabel',
            style: TextStyle(
              fontSize: 12,
              color: AppPallete.greenPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      backgroundColor: AppPallete.getCardColor(context),
      elevation: _appBarElevation,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
      ),
      actions: [
        IconButton(
          onPressed: _showFilterDialog,
          icon: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: _selectedFilter != ReportFilter.today
                  ? AppPallete.greenPrimary.withOpacity(0.1)
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.filter_list, color: AppPallete.greenPrimary),
          ),
        ),
        IconButton(
          onPressed: canExport ? () => _openPdfPreview(reportData!) : null,
          icon: Icon(
            Icons.picture_as_pdf,
            color: canExport ? AppPallete.greenPrimary : Colors.grey,
          ),
          tooltip: 'Preview PDF',
        ),
        IconButton(
          onPressed: canExport ? () => _downloadPdf(reportData!) : null,
          icon: Icon(
            Icons.download,
            color: canExport ? AppPallete.greenPrimary : Colors.grey,
          ),
          tooltip: 'Download PDF',
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppPallete.greenPrimary.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari laporan atau metrik...',
                prefixIcon: Icon(Icons.search, color: AppPallete.greenPrimary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]!
                    : Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey,
                        ),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
              ),
              onChanged: (value) =>
                  setState(() => _searchQuery = value.toLowerCase()),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context, ReportData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ringkasan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppPallete.getTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        _buildSummaryWideCard(context, data),
      ],
    );
  }

  Widget _buildSummaryWideCard(BuildContext context, ReportData data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.12 : 0.04,
            ),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppPallete.greenPrimary.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.stacked_line_chart,
                  size: 20,
                  color: AppPallete.greenPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ringkasan Performa',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppPallete.getTextPrimary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppPallete.greenPrimary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Update',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppPallete.greenPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  context,
                  label: 'Omzet',
                  value: Formatters.formatRupiah(data.totalRevenue),
                  icon: Icons.payments,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryMetric(
                  context,
                  label: 'Order',
                  value: data.totalOrders.toString(),
                  icon: Icons.receipt_long,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryMetric(
                  context,
                  label: 'Terjual',
                  value: data.totalItems.toString(),
                  icon: Icons.restaurant_menu,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetric(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppPallete.greenPrimary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppPallete.greenPrimary),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: AppPallete.getTextSecondary(context),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildChartPlaceholder(BuildContext context, ReportData data) {
    final spots = data.chartPoints.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.value);
    }).toList();

    final maxY = spots.isEmpty
        ? 1.0
        : spots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b);
    final yMax = maxY <= 0 ? 1.0 : maxY * 1.2;
    final skip = _chartLabelSkip(data.chartPoints.length);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Grafik Penjualan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 160,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppPallete.greenPrimary.withOpacity(0.05),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: yMax,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: yMax / 4,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: AppPallete.greenPrimary.withOpacity(0.08),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: yMax / 4,
                        reservedSize: 36,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            _formatAxisValue(value),
                            style: TextStyle(
                              fontSize: 10,
                              color: AppPallete.getTextSecondary(context),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= data.chartPoints.length) {
                            return const SizedBox.shrink();
                          }
                          if (index % skip != 0) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            data.chartPoints[index].label,
                            style: TextStyle(
                              fontSize: 10,
                              color: AppPallete.getTextSecondary(context),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      color: AppPallete.greenPrimary,
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            AppPallete.greenPrimary.withOpacity(0.25),
                            AppPallete.greenPrimary.withOpacity(0.02),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      dotData: FlDotData(show: spots.length <= 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _chartLabelSkip(int count) {
    if (count <= 6) return 1;
    if (count <= 12) return 2;
    if (count <= 18) return 3;
    return 4;
  }

  String _formatAxisValue(double value) {
    if (value >= 1000000) {
      final v = value / 1000000;
      return '${v.toStringAsFixed(v >= 10 ? 0 : 1)}jt';
    }
    if (value >= 1000) {
      final v = value / 1000;
      return '${v.toStringAsFixed(v >= 10 ? 0 : 1)}rb';
    }
    return value.toStringAsFixed(0);
  }

  Widget _buildReportList(BuildContext context, ReportData data) {
    final items = _buildDetailItems(data);
    final filteredItems = items.where((item) {
      if (_searchQuery.isEmpty) return true;
      return item.title.toLowerCase().contains(_searchQuery) ||
          item.value.toLowerCase().contains(_searchQuery);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detail Laporan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppPallete.getTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        if (filteredItems.isEmpty)
          _buildEmptyState(context)
        else
          ...filteredItems
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildReportItem(
                    context,
                    title: item.title,
                    value: item.value,
                    icon: item.icon,
                  ),
                ),
              )
              .toList(),
      ],
    );
  }

  Widget _buildReportItem(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppPallete.greenPrimary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppPallete.greenPrimary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppPallete.getTextPrimary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppPallete.getTextSecondary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: AppPallete.getTextSecondary(context),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppPallete.greenPrimary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off,
              color: AppPallete.greenPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Tidak ada laporan yang cocok',
              style: TextStyle(
                fontSize: 13,
                color: AppPallete.getTextSecondary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard(BuildContext context, String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppPallete.greenPrimary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: AppPallete.getTextSecondary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline, color: Colors.red, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: AppPallete.getTextSecondary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppPallete.getCardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Filter Periode',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 20),
              ...[
                _FilterItem(ReportFilter.today, 'Hari Ini', Icons.today),
                _FilterItem(
                  ReportFilter.week,
                  '7 Hari Terakhir',
                  Icons.date_range,
                ),
                _FilterItem(
                  ReportFilter.month,
                  'Bulan Ini',
                  Icons.calendar_month,
                ),
              ].map((item) {
                return ListTile(
                  leading: Icon(item.icon, color: AppPallete.greenPrimary),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      fontWeight: _selectedFilter == item.value
                          ? FontWeight.w700
                          : FontWeight.normal,
                      color: AppPallete.getTextPrimary(context),
                    ),
                  ),
                  trailing: _selectedFilter == item.value
                      ? Icon(Icons.check, color: AppPallete.greenPrimary)
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedFilter = item.value;
                    });
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  void _openPdfPreview(ReportData data) {
    final range = _getDateRange(_selectedFilter);
    final reportTitle = 'Laporan Penjualan';
    final filterLabel = _getFilterLabel(_selectedFilter);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportPdfPreviewPage(
          data: data,
          reportTitle: reportTitle,
          periodLabel: filterLabel,
          startDate: range.start,
          endDate: range.end,
        ),
      ),
    );
  }

  Future<void> _downloadPdf(ReportData data) async {
    final range = _getDateRange(_selectedFilter);
    final reportTitle = 'Laporan Penjualan';
    final filterLabel = _getFilterLabel(_selectedFilter);
    final bytes = await buildReportPdf(
      data: data,
      reportTitle: reportTitle,
      periodLabel: filterLabel,
      startDate: range.start,
      endDate: range.end,
    );
    final fileName = _buildPdfFileName(range);
    await Printing.sharePdf(bytes: bytes, filename: fileName);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('PDF siap dibagikan: $fileName'),
        backgroundColor: AppPallete.greenPrimary,
      ),
    );
  }

  String _buildPdfFileName(_DateRange range) {
    final start =
        '${range.start.year}${range.start.month.toString().padLeft(2, '0')}${range.start.day.toString().padLeft(2, '0')}';
    final end =
        '${range.end.year}${range.end.month.toString().padLeft(2, '0')}${range.end.day.toString().padLeft(2, '0')}';
    return 'laporan_${start}_$end.pdf';
  }

  String _getFilterLabel(ReportFilter value) {
    switch (value) {
      case ReportFilter.week:
        return '7 Hari Terakhir';
      case ReportFilter.month:
        return 'Bulan Ini';
      case ReportFilter.today:
      default:
        return 'Hari Ini';
    }
  }

  _DateRange _getDateRange(ReportFilter filter) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    if (filter == ReportFilter.week) {
      final start = startOfToday.subtract(const Duration(days: 6));
      final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
      return _DateRange(start, end);
    }
    if (filter == ReportFilter.month) {
      final start = DateTime(now.year, now.month, 1);
      final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
      return _DateRange(start, end);
    }
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return _DateRange(startOfToday, end);
  }

  List<_ReportItem> _buildDetailItems(ReportData data) {
    final topMenuText = data.topMenuName == '-'
        ? 'Belum ada data'
        : '${data.topMenuName} (${data.topMenuQty}x)';

    return [
      _ReportItem(
        title: 'Jam Ramai',
        value: data.peakHourLabel,
        icon: Icons.schedule,
      ),
      _ReportItem(
        title: 'Menu Terlaris',
        value: topMenuText,
        icon: Icons.local_fire_department,
      ),
      _ReportItem(
        title: 'Pembayaran',
        value: data.paymentSummary,
        icon: Icons.credit_card,
      ),
      _ReportItem(
        title: 'Rata-rata Order',
        value: Formatters.formatRupiah(data.avgOrderValue),
        icon: Icons.trending_up,
      ),
    ];
  }
}

class _DateRange {
  final DateTime start;
  final DateTime end;
  const _DateRange(this.start, this.end);
}

class _ReportItem {
  final String title;
  final String value;
  final IconData icon;

  const _ReportItem({
    required this.title,
    required this.value,
    required this.icon,
  });
}

class _FilterItem {
  final ReportFilter value;
  final String label;
  final IconData icon;

  const _FilterItem(this.value, this.label, this.icon);
}
