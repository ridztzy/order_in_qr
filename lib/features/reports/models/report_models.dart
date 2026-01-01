enum ReportFilter {
  today,
  week,
  month,
}

class ReportData {
  final double totalRevenue;
  final int totalOrders;
  final int totalItems;
  final double avgOrderValue;
  final String topMenuName;
  final int topMenuQty;
  final String peakHourLabel;
  final String paymentSummary;
  final Map<String, double> paymentPercentages;
  final List<ChartPoint> chartPoints;

  const ReportData({
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalItems,
    required this.avgOrderValue,
    required this.topMenuName,
    required this.topMenuQty,
    required this.peakHourLabel,
    required this.paymentSummary,
    required this.paymentPercentages,
    required this.chartPoints,
  });
}

class ChartPoint {
  final String label;
  final double value;

  const ChartPoint({
    required this.label,
    required this.value,
  });
}
