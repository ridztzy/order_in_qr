import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_pallete.dart';
import '../controllers/order_controller.dart';
import '../widgets/order_app_bar.dart';
import '../widgets/order_card.dart';
import '../widgets/order_empty_state.dart';
import '../widgets/order_error_state.dart';
import '../utils/order_status_helper.dart';
import '../models/order_model.dart';

class OrderPage extends ConsumerStatefulWidget {
  const OrderPage({super.key});

  @override
  ConsumerState<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends ConsumerState<OrderPage> {
  String _searchQuery = '';
  String _selectedFilter = 'all';
  double _appBarElevation = 0;
  final OrderStatusHelper _statusHelper = OrderStatusHelper();

  final _dummyOrder = OrderModel(
    id: '123',
    tableNumber: 'XX',
    restaurantId: 'dummy',
    status: 'pending_payment',
    totalPrice: 150000,
    createdAt: DateTime.now(),
    items: List.generate(
      3,
      (index) => OrderItemModel(
        id: '$index',
        menuName:
            'Menu Makanan Yang Namanya Lumayan Panjang Biar Skeleton Bagus',
        price: 50000,
        qty: 2,
        note: 'Catatan pesanan contoh',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final orderData = ref.watch(orderStreamProvider);
    final bool isLoading = orderData.isLoading;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: OrderAppBar(
        ref: ref,
        isLoading: isLoading,
        selectedFilter: _selectedFilter,
        searchQuery: _searchQuery,
        appBarElevation: _appBarElevation,
        onFilterPressed: () => _showFilterDialog(context),
        onSearchChanged: (value) =>
            setState(() => _searchQuery = value.toLowerCase()),
        onSearchCleared: () => setState(() => _searchQuery = ''),
        onAppBarElevationChanged: (elevation) =>
            setState(() => _appBarElevation = elevation),
      ),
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
        child: orderData.when(
          data: (orders) {
            if (orders.isEmpty) {
              return OrderEmptyState(
                title: "Belum ada pesanan",
                message: "Semua pesanan akan muncul di sini",
                icon: Icons.receipt_long,
                backgroundColor: AppPallete.greenPrimary.withOpacity(0.1),
              );
            }

            final filteredOrders = _filterOrders(orders);

            if (filteredOrders.isEmpty) {
              return _buildNoResultsState(context);
            }

            return _buildOrderList(filteredOrders, isLoading: false);
          },
          error: (err, stack) => OrderErrorState(
            error: err.toString(),
            onRetry: () => ref.invalidate(orderStreamProvider),
          ),
          loading: () => _buildOrderList(
            List.generate(5, (_) => _dummyOrder),
            isLoading: true,
          ),
        ),
      ),
    );
  }

  Widget _buildOrderList(List<OrderModel> orders, {required bool isLoading}) {
    return RefreshIndicator(
      color: AppPallete.greenPrimary,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[800]!
          : Colors.white,
      displacement: 40,
      strokeWidth: 3,
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 300));
        ref.invalidate(orderStreamProvider);
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return OrderCard(
            order: order,
            statusHelper: _statusHelper,
            isLoading: isLoading,
          );
        },
      ),
    );
  }

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    return orders.where((order) {
      final matchesStatus =
          _selectedFilter == 'all' || order.status == _selectedFilter;
      final matchesSearch =
          _searchQuery.isEmpty ||
          order.tableNumber.toLowerCase().contains(_searchQuery) ||
          order.items.any(
            (item) => item.menuName.toLowerCase().contains(_searchQuery),
          );
      return matchesStatus && matchesSearch;
    }).toList();
  }

  Widget _buildNoResultsState(BuildContext context) {
    return Center(
      child: OrderEmptyState(
        title: "Tidak ditemukan",
        message: _searchQuery.isNotEmpty
            ? "Tidak ada pesanan dengan '$_searchQuery'"
            : "Tidak ada pesanan dengan filter '${_statusHelper.getStatusLabel(_selectedFilter)}'",
        icon: Icons.search_off,
        backgroundColor: Colors.grey.withOpacity(0.1),
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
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
                "Filter Status",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 20),
              ...[
                'all',
                'pending_payment',
                'queued',
                'cooking',
                'done',
                'cancelled',
              ].map((status) {
                return ListTile(
                  leading: Icon(
                    _statusHelper.getStatusIcon(status),
                    color: _statusHelper.getStatusColor(status),
                  ),
                  title: Text(
                    _statusHelper.getStatusLabel(status),
                    style: TextStyle(
                      fontWeight: _selectedFilter == status
                          ? FontWeight.w700
                          : FontWeight.normal,
                      color: AppPallete.getTextPrimary(context),
                    ),
                  ),
                  trailing: _selectedFilter == status
                      ? Icon(Icons.check, color: AppPallete.greenPrimary)
                      : null,
                  onTap: () {
                    setState(() {
                      _selectedFilter = status;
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
}
