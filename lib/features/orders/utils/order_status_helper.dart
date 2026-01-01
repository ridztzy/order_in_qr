import 'package:flutter/material.dart';

class OrderStatusHelper {
  Color getStatusColor(String status) {
    switch (status) {
      case 'pending_payment':
        return Colors.orange;
      case 'queued':
        return Colors.red;
      case 'cooking':
        return Colors.blue;
      case 'done':
        return Colors.green;
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String getStatusLabel(String status) {
    switch (status) {
      case 'pending_payment':
        return 'Belum Bayar';
      case 'queued':
        return 'ANTRIAN BARU';
      case 'cooking':
        return 'Sedang Dimasak';
      case 'done':
        return 'Selesai Disajikan';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'all':
        return Icons.all_inbox;
      case 'pending_payment':
        return Icons.payments_outlined;
      case 'queued':
        return Icons.receipt_long;
      case 'cooking':
        return Icons.restaurant_menu;
      case 'done':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.block;
      default:
        return Icons.info;
    }
  }
}
