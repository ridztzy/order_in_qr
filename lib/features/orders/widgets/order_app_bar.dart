import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/theme/app_pallete.dart';
import '../controllers/order_controller.dart';
import '../pages/payment_scan_page.dart';

class OrderAppBar extends StatelessWidget implements PreferredSizeWidget {
  final WidgetRef ref;
  final bool isLoading;
  final String selectedFilter;
  final String searchQuery;
  final double appBarElevation;
  final VoidCallback onFilterPressed;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final ValueChanged<double> onAppBarElevationChanged;

  const OrderAppBar({
    super.key,
    required this.ref,
    required this.isLoading,
    required this.selectedFilter,
    required this.searchQuery,
    required this.appBarElevation,
    required this.onFilterPressed,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onAppBarElevationChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(140);

  @override
  Widget build(BuildContext context) {
    final pendingCount = ref
        .watch(orderStreamProvider)
        .maybeWhen(
          data: (orders) => orders.where((o) => o.status == 'queued').length,
          orElse: () => 88,
        );

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Order Masuk",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
          Skeletonizer(
            enabled: isLoading,
            child: Text(
              "$pendingCount order pending",
              style: TextStyle(
                fontSize: 12,
                color: isLoading ? Colors.green : AppPallete.greenPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppPallete.getCardColor(context),
      elevation: appBarElevation,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
      ),
      actions: [
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentScanPage()),
            );
          },
          icon: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppPallete.greenPrimary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.qr_code_scanner,
              color: AppPallete.greenPrimary,
            ),
          ),
        ),
        IconButton(
          onPressed: onFilterPressed,
          icon: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: selectedFilter != 'all'
                  ? AppPallete.greenPrimary.withOpacity(0.1)
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.filter_list, color: AppPallete.greenPrimary),
          ),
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
              enabled: !isLoading,
              decoration: InputDecoration(
                hintText: 'Cari meja atau menu...',
                prefixIcon: Icon(
                  Icons.search,
                  color: isLoading ? Colors.grey : AppPallete.greenPrimary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]!
                    : Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[400]
                              : Colors.grey,
                        ),
                        onPressed: onSearchCleared,
                      )
                    : null,
              ),
              onChanged: onSearchChanged,
            ),
          ),
        ),
      ),
    );
  }
}
