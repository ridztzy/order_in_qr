import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_pallete.dart';
import '../../home/pages/home_page.dart';
import '../../menu/pages/menu_page.dart';
import '../../tables/pages/tables_page.dart';
import '../../orders/pages/order_page.dart';
import '../../reports/pages/report_page.dart';
import '../../settings/pages/settings_page.dart';
import '../../scan/pages/scan_page.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../notifications/controllers/notification_controller.dart';
import 'package:another_flushbar/flushbar.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProfileProvider);
    final userRole = userAsync.asData?.value.role ?? 'cashier';
    final bool isOwner = userRole == 'owner';

    final List<Widget> pages = _buildPages(isOwner);

    ref.listen(orderNotificationsStreamProvider, (previous, next) {
      next.whenData((orders) {
        final newItems = ref
            .read(notificationsControllerProvider.notifier)
            .ingestOrders(orders);
        if (newItems.isNotEmpty) {
          final latest = newItems.first;
          Flushbar(
            title: latest.title,
            message: latest.message,
            duration: const Duration(seconds: 3),
            flushbarPosition: FlushbarPosition.TOP,
            margin: const EdgeInsets.all(16),
            borderRadius: BorderRadius.circular(12),
            backgroundColor: AppPallete.getCardColor(context),
            boxShadows: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
            icon: Icon(
              Icons.notifications_active_outlined,
              color: AppPallete.greenPrimary,
            ),
            titleColor: AppPallete.getTextPrimary(context),
            messageColor: AppPallete.getTextSecondary(context),
          ).show(context);
        }
      });
    });

    return Scaffold(
      backgroundColor:
          Theme.of(context).navigationBarTheme.backgroundColor ??
          Theme.of(context).cardColor,
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: _buildModernBottomNavBar(isOwner),
    );
  }

  void _showFabActions(BuildContext context, bool isOwner) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: AppPallete.getCardColor(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                "Aksi Cepat",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 12),
              _buildFabActionTile(
                icon: Icons.restaurant_menu,
                title: "Menu",
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  if (isOwner) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MenuPage()),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => _buildModernRestrictedAccessPage(),
                      ),
                    );
                  }
                },
              ),
              _buildFabActionTile(
                icon: Icons.qr_code_2,
                title: "Meja",
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TablesPage()),
                  );
                },
              ),
              _buildFabActionTile(
                icon: Icons.qr_code_scanner,
                title: "Scan",
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScanPage()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFabActionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppPallete.greenPrimary.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppPallete.greenPrimary),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppPallete.getTextPrimary(context),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppPallete.getTextSecondary(context),
      ),
    );
  }

  Widget _buildModernBottomNavBar(bool isOwner) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:
            Theme.of(context).navigationBarTheme.backgroundColor ??
            Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: _buildNavItem(
                index: 0,
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Beranda',
                isOwner: isOwner,
              ),
            ),
            Expanded(
              child: _buildNavItem(
                index: 1,
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long,
                label: 'Order',
                isOwner: isOwner,
              ),
            ),
            _buildFabNavItem(isOwner),
            Expanded(
              child: _buildNavItem(
                index: 2,
                icon: Icons.insights_outlined,
                activeIcon: Icons.insights,
                label: 'Laporan',
                isOwner: isOwner,
              ),
            ),
            Expanded(
              child: _buildNavItem(
                index: 3,
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings,
                label: 'Pengaturan',
                isOwner: isOwner,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isOwner,
    bool isLocked = false,
  }) {
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppPallete.greenPrimary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  size: 22,
                  color: isLocked && !isOwner
                      ? Colors.grey
                      : isSelected
                      ? AppPallete.greenPrimary
                      : Colors.grey[600],
                ),
                if (isLocked && !isOwner && !isSelected)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock,
                        size: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isLocked && !isOwner
                    ? Colors.grey
                    : isSelected
                    ? AppPallete.greenPrimary
                    : Colors.grey[700],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFabNavItem(bool isOwner) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GestureDetector(
        onTap: () => _showFabActions(context, isOwner),
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppPallete.greenPrimary,
            boxShadow: [
              BoxShadow(
                color: AppPallete.greenPrimary.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  List<Widget> _buildPages(bool isOwner) {
    return [
      const HomePage(),
      const OrderPage(),
      const ReportPage(),
      const SettingsPage(),
    ];
  }

  Widget _buildModernRestrictedAccessPage() {
    return Scaffold(
      backgroundColor:
          Theme.of(context).navigationBarTheme.backgroundColor ??
          Theme.of(context).cardColor,
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.8,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppPallete.greenPrimary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_person,
                  size: 50,
                  color: AppPallete.greenPrimary,
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                "Akses Terbatas",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Fitur ini hanya tersedia untuk akun Owner",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
              ),
              const SizedBox(height: 25),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppPallete.greenPrimary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppPallete.greenPrimary.withOpacity(0.2),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppPallete.greenPrimary,
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Text(
                      "Hubungi Owner untuk akses",
                      style: TextStyle(
                        color: AppPallete.greenPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
