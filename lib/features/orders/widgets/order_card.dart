import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/order_controller.dart';
import '../models/order_model.dart';
import '../utils/order_status_helper.dart';

class OrderCard extends ConsumerWidget {
  final OrderModel order;
  final OrderStatusHelper statusHelper;
  final bool isLoading;

  const OrderCard({
    super.key,
    required this.order,
    required this.statusHelper,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Skeletonizer(
      enabled: isLoading,
      effect: ShimmerEffect(
        baseColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]!
            : Colors.grey[300]!,
        highlightColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[600]!
            : Colors.grey[100]!,
        duration: const Duration(milliseconds: 1500),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppPallete.getCardColor(context),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.05,
              ),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Meja ${order.tableNumber}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppPallete.getTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.createdAt.toString().substring(0, 16),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppPallete.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                  _buildStatusBadge(context),
                ],
              ),
              const SizedBox(height: 16),
              Divider(height: 1, color: Colors.grey.withOpacity(0.3)),
              const SizedBox(height: 16),

              ...order.items.map((item) => _buildOrderItem(item, context)),

              const SizedBox(height: 16),
              Divider(height: 1, color: Colors.grey.withOpacity(0.3)),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTotalPrice(context),
                  _buildActionButton(ref, context),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusHelper.getStatusColor(order.status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: statusHelper.getStatusColor(order.status).withOpacity(0.3),
        ),
        gradient: LinearGradient(
          colors: [
            statusHelper.getStatusColor(order.status).withOpacity(0.1),
            statusHelper.getStatusColor(order.status).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusHelper.getStatusIcon(order.status),
            size: 14,
            color: statusHelper.getStatusColor(order.status),
          ),
          const SizedBox(width: 6),
          Text(
            statusHelper.getStatusLabel(order.status),
            style: TextStyle(
              color: statusHelper.getStatusColor(order.status),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(OrderItemModel item, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            alignment: Alignment.center,
            child: Text(
              "${item.qty}x",
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppPallete.greenPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.menuName,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppPallete.getTextPrimary(context),
                  ),
                ),
                if (item.note != null && item.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      "Note: ${item.note}",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppPallete.getTextSecondary(context),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            Formatters.formatRupiah(item.price * item.qty),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalPrice(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Total",
          style: TextStyle(
            fontSize: 12,
            color: AppPallete.getTextSecondary(context),
          ),
        ),
        Text(
          Formatters.formatRupiah(order.totalPrice),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppPallete.greenPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(WidgetRef ref, BuildContext context) {
    final buttonConfig = _getButtonConfig(order.status);
    if (order.status == 'done' || order.status == 'cancelled') {
      return const SizedBox.shrink();
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: buttonConfig.color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: buttonConfig.color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: () {
            if (order.status == 'pending_payment') {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pembayaran lewat scan token ya (menu Scan)'),
                ),
              );
              return;
            }

            ref
                .read(orderControllerProvider.notifier)
                .updateStatus(order.id, buttonConfig.nextStatus, context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(buttonConfig.icon, size: 18),
              const SizedBox(width: 8),
              Text(buttonConfig.label),
            ],
          ),
        ),
      ),
    );
  }

  _ButtonConfig _getButtonConfig(String status) {
    switch (status) {
      case 'pending_payment':
        return _ButtonConfig(
          label: 'Menunggu Bayar',
          nextStatus: 'pending_payment',
          color: Colors.grey,
          icon: Icons.hourglass_empty,
        );

      case 'queued':
        return _ButtonConfig(
          label: 'Mulai Masak',
          nextStatus: 'cooking',
          color: Colors.red,
          icon: Icons.local_fire_department,
        );

      case 'cooking':
        return _ButtonConfig(
          label: 'Selesai Saji',
          nextStatus: 'done',
          color: Colors.blue,
          icon: Icons.check,
        );

      case 'done':
        return _ButtonConfig(
          label: 'Selesai',
          nextStatus: 'done',
          color: Colors.green,
          icon: Icons.check_circle,
        );

      case 'cancelled':
        return _ButtonConfig(
          label: 'Dibatalkan',
          nextStatus: 'cancelled',
          color: Colors.grey,
          icon: Icons.block,
        );

      default:
        return _ButtonConfig(
          label: 'Update',
          nextStatus: 'done',
          color: Colors.grey,
          icon: Icons.update,
        );
    }
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Pilih Metode Pembayaran"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Total Tagihan: ${Formatters.formatRupiah(order.totalPrice)}",
              ),
              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.money, color: Colors.green),
                title: const Text("Tunai (Cash)"),
                onTap: () {
                  ref
                      .read(orderControllerProvider.notifier)
                      .processPayment(
                        order.id,
                        'cash',
                        order.totalPrice,
                        context,
                      );
                },
              ),

              ListTile(
                leading: const Icon(Icons.qr_code, color: Colors.blue),
                title: const Text("QRIS"),
                onTap: () {
                  ref
                      .read(orderControllerProvider.notifier)
                      .processPayment(
                        order.id,
                        'qris',
                        order.totalPrice,
                        context,
                      );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ButtonConfig {
  final String label;
  final String nextStatus;
  final Color color;
  final IconData icon;

  _ButtonConfig({
    required this.label,
    required this.nextStatus,
    required this.color,
    required this.icon,
  });
}
