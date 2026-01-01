import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/report_models.dart';

class ReportRepository {
  final SupabaseClient _supabase;
  ReportRepository(this._supabase);

  Future<ReportData> getReportData(ReportFilter filter) async {
    final restaurantId = await _getMyRestaurantId();
    final range = _getDateRange(filter);
    final startIso = range.start.toIso8601String();
    final endIso = range.end.toIso8601String();

    final orders = await _supabase
        .from('orders')
        .select('id, total_price, created_at, status')
        .eq('restaurant_id', restaurantId)
        .not('status', 'eq', 'cancelled')
        .gte('created_at', startIso)
        .lte('created_at', endIso);

    double totalRevenue = 0;
    int totalOrders = 0;
    final Map<int, int> hourCounts = {};
    final List<String> orderIds = [];

    for (final raw in (orders as List)) {
      final map = raw as Map<String, dynamic>;
      totalOrders += 1;
      orderIds.add(map['id']?.toString() ?? '');
      totalRevenue += (map['total_price'] as num?)?.toDouble() ?? 0;
      final createdAt = DateTime.tryParse(map['created_at']?.toString() ?? '');
      if (createdAt != null) {
        final hour = createdAt.toLocal().hour;
        hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
      }
    }

    orderIds.removeWhere((id) => id.isEmpty);

    final avgOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0.0;

    final itemsResult = await _fetchOrderItems(orderIds);
    final totalItems = itemsResult.totalItems;
    final topMenuName = itemsResult.topMenuName;
    final topMenuQty = itemsResult.topMenuQty;

    final paymentResult = await _fetchPayments(restaurantId, startIso, endIso);

    return ReportData(
      totalRevenue: totalRevenue,
      totalOrders: totalOrders,
      totalItems: totalItems,
      avgOrderValue: avgOrderValue,
      topMenuName: topMenuName,
      topMenuQty: topMenuQty,
      peakHourLabel: _formatPeakHour(hourCounts),
      paymentSummary: paymentResult.summary,
      paymentPercentages: paymentResult.percentages,
      chartPoints: _buildChartPoints(filter, orders),
    );
  }

  Future<String> _getMyRestaurantId() async {
    final userId = _supabase.auth.currentUser!.id;
    final data = await _supabase
        .from('users')
        .select('restaurant_id')
        .eq('id', userId)
        .single();
    return data['restaurant_id'];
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

  Future<_OrderItemsResult> _fetchOrderItems(List<String> orderIds) async {
    if (orderIds.isEmpty) {
      return const _OrderItemsResult(
        totalItems: 0,
        topMenuName: '-',
        topMenuQty: 0,
      );
    }

    final items = await _supabase
        .from('order_items')
        .select('qty, menus(name)')
        .filter('order_id', 'in', orderIds);

    int totalItems = 0;
    final Map<String, int> menuCounts = {};

    for (final raw in (items as List)) {
      final map = raw as Map<String, dynamic>;
      final qty = (map['qty'] as num?)?.toInt() ?? 0;
      totalItems += qty;
      final menuName = (map['menus'] as Map?)?['name']?.toString().trim() ?? '';
      if (menuName.isNotEmpty) {
        menuCounts[menuName] = (menuCounts[menuName] ?? 0) + qty;
      }
    }

    if (menuCounts.isEmpty) {
      return _OrderItemsResult(
        totalItems: totalItems,
        topMenuName: '-',
        topMenuQty: 0,
      );
    }

    final top = menuCounts.entries.reduce((a, b) => a.value >= b.value ? a : b);

    return _OrderItemsResult(
      totalItems: totalItems,
      topMenuName: top.key,
      topMenuQty: top.value,
    );
  }

  Future<_PaymentSummaryResult> _fetchPayments(
    String restaurantId,
    String startIso,
    String endIso,
  ) async {
    final payments = await _supabase
        .from('payments')
        .select(
          'method, amount, status, created_at, orders!inner(restaurant_id)',
        )
        .eq('orders.restaurant_id', restaurantId)
        .eq('status', 'paid')
        .gte('created_at', startIso)
        .lte('created_at', endIso);

    double totalAmount = 0;
    final Map<String, double> byMethod = {};

    for (final raw in (payments as List)) {
      final map = raw as Map<String, dynamic>;
      final method = map['method']?.toString() ?? 'lainnya';
      final amount = (map['amount'] as num?)?.toDouble() ?? 0;
      totalAmount += amount;
      byMethod[method] = (byMethod[method] ?? 0) + amount;
    }

    if (totalAmount <= 0) {
      return const _PaymentSummaryResult(
        summary: 'Belum ada pembayaran',
        percentages: {},
      );
    }

    final Map<String, double> percentages = {};
    byMethod.forEach((key, value) {
      percentages[key] = (value / totalAmount) * 100;
    });

    final summary = _formatPaymentSummary(percentages);

    return _PaymentSummaryResult(summary: summary, percentages: percentages);
  }

  String _formatPeakHour(Map<int, int> hourCounts) {
    if (hourCounts.isEmpty) return '-';
    final peak = hourCounts.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );
    final hour = peak.key;
    final start = hour.toString().padLeft(2, '0');
    final end = ((hour + 1) % 24).toString().padLeft(2, '0');
    return '$start:00 - $end:00';
  }

  String _formatPaymentSummary(Map<String, double> percentages) {
    if (percentages.isEmpty) return 'Belum ada pembayaran';
    final entries = percentages.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(2).map((entry) {
      final label = _methodLabel(entry.key);
      final value = entry.value.toStringAsFixed(0);
      return '$label $value%';
    }).toList();
    return top.join(' / ');
  }

  String _methodLabel(String method) {
    switch (method) {
      case 'qris':
        return 'QRIS';
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Card';
      case 'ewallet':
        return 'E-Wallet';
      default:
        return method.toUpperCase();
    }
  }

  List<ChartPoint> _buildChartPoints(
    ReportFilter filter,
    List<dynamic> rawOrders,
  ) {
    final orders = rawOrders
        .map((e) => e as Map<String, dynamic>)
        .where((map) => map['created_at'] != null)
        .toList();

    if (orders.isEmpty) {
      return const [ChartPoint(label: '-', value: 0)];
    }

    if (filter == ReportFilter.today) {
      final Map<int, double> totals = {for (var i = 0; i < 24; i++) i: 0};
      for (final order in orders) {
        final createdAt = DateTime.tryParse(order['created_at'].toString());
        if (createdAt == null) continue;
        final hour = createdAt.toLocal().hour;
        totals[hour] =
            (totals[hour] ?? 0) +
            ((order['total_price'] as num?)?.toDouble() ?? 0);
      }
      return List.generate(24, (index) {
        final label = index.toString().padLeft(2, '0');
        return ChartPoint(label: label, value: totals[index] ?? 0);
      });
    }

    final now = DateTime.now();
    final int days = filter == ReportFilter.week ? 7 : now.day;
    final Map<String, double> totals = {};
    for (int i = days - 1; i >= 0; i--) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      totals[_dateKey(day)] = 0;
    }

    for (final order in orders) {
      final createdAt = DateTime.tryParse(order['created_at'].toString());
      if (createdAt == null) continue;
      final key = _dateKey(createdAt.toLocal());
      if (totals.containsKey(key)) {
        totals[key] =
            (totals[key] ?? 0) +
            ((order['total_price'] as num?)?.toDouble() ?? 0);
      }
    }

    return totals.entries.map((entry) {
      final parts = entry.key.split('-');
      final label = '${parts[2]}/${parts[1]}';
      return ChartPoint(label: label, value: entry.value);
    }).toList();
  }

  String _dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}

class _DateRange {
  final DateTime start;
  final DateTime end;
  const _DateRange(this.start, this.end);
}

class _OrderItemsResult {
  final int totalItems;
  final String topMenuName;
  final int topMenuQty;
  const _OrderItemsResult({
    required this.totalItems,
    required this.topMenuName,
    required this.topMenuQty,
  });
}

class _PaymentSummaryResult {
  final String summary;
  final Map<String, double> percentages;
  const _PaymentSummaryResult({
    required this.summary,
    required this.percentages,
  });
}
