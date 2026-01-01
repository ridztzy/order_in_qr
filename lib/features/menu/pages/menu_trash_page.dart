import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/theme/app_pallete.dart';
import '../controllers/menu_controller.dart';
import '../models/menu_model.dart';
import '../widgets/menu_card.dart';
import 'menu_detail_page.dart';

class MenuTrashPage extends ConsumerStatefulWidget {
  const MenuTrashPage({super.key});

  @override
  ConsumerState<MenuTrashPage> createState() => _MenuTrashPageState();
}

class _MenuTrashPageState extends ConsumerState<MenuTrashPage> {
  String _searchQuery = '';
  double _appBarElevation = 0;

  final _dummyMenus = List.generate(
    4,
    (_) => MenuModel(
      id: 'dummy',
      restaurantId: 'dummy_rest',
      name: 'Menu Nonaktif',
      description: 'Deskripsi contoh',
      category: 'Makanan',
      price: 50000.0,
      imageUrl: null,
      isAvailable: false,
      isActive: false,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final menuData = ref.watch(menuStreamProvider);
    final isLoading = menuData.isLoading;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: _buildAppBar(isLoading),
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
          backgroundColor: AppPallete.getCardColor(context),
          displacement: 40,
          strokeWidth: 3,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 300));
            ref.invalidate(menuStreamProvider);
          },
          child: menuData.when(
            data: (menus) {
              final inactiveMenus = menus
                  .where((menu) => !menu.isActive)
                  .toList();
              if (inactiveMenus.isEmpty) {
                return _buildEmptyState(context);
              }

              final filtered = _filterMenus(inactiveMenus);
              if (filtered.isEmpty) {
                return _buildNoResultsState(context);
              }

              return _buildMenuGrid(filtered, isLoading: false);
            },
            error: (err, stack) => _buildErrorState(context, err.toString()),
            loading: () => _buildMenuGrid(_dummyMenus, isLoading: true),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(bool isLoading) {
    return AppBar(
      foregroundColor: AppPallete.getTextPrimary(context),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sampah Menu',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
          Skeletonizer(
            enabled: isLoading,
            child: Text(
              isLoading ? "Memuat menu..." : "Menu nonaktif",
              style: TextStyle(
                fontSize: 12,
                color: isLoading
                    ? Colors.green
                    : AppPallete.getTextSecondary(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
      centerTitle: false,
      backgroundColor: AppPallete.getCardColor(context),
      elevation: _appBarElevation,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
      ),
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
                hintText: 'Cari menu nonaktif...',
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

  List<MenuModel> _filterMenus(List<MenuModel> menus) {
    if (_searchQuery.isEmpty) return menus;

    return menus.where((menu) {
      return menu.name.toLowerCase().contains(_searchQuery) ||
          (menu.category?.toLowerCase().contains(_searchQuery) ?? false) ||
          menu.price.toString().contains(_searchQuery);
    }).toList();
  }

  Widget _buildMenuGrid(List<MenuModel> menus, {required bool isLoading}) {
    return Skeletonizer(
      enabled: isLoading,
      effect: ShimmerEffect(
        baseColor: AppPallete.getSkeletonBase(context),
        highlightColor: AppPallete.getSkeletonHighlight(context),
        duration: const Duration(milliseconds: 1500),
      ),
      child: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.75,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
        ),
        itemCount: menus.length,
        itemBuilder: (context, index) {
          final menu = menus[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => MenuDetailPage(menu: menu)),
              );
            },
            onLongPress: () => _showRestoreActions(context, menu),
            child: MenuCard(menu: menu),
          );
        },
      ),
    );
  }

  void _showRestoreActions(BuildContext context, MenuModel menu) {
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
                menu.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: Icon(Icons.restore, color: AppPallete.greenPrimary),
                title: Text(
                  "Pulihkan Menu",
                  style: TextStyle(
                    color: AppPallete.getTextPrimary(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ref
                      .read(menuControllerProvider.notifier)
                      .restoreMenu(menuId: menu.id, context: context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text(
                  "Hapus Permanen",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _confirmPermanentDelete(context, menu);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmPermanentDelete(BuildContext context, MenuModel menu) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Hapus Permanen"),
          content: Text("Hapus permanen menu '${menu.name}'?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ref
                    .read(menuControllerProvider.notifier)
                    .deleteMenuPermanently(menuId: menu.id, context: context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                "Hapus Permanen",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: AppPallete.getCardColor(context),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.05,
              ),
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
                color: Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline,
                size: 50,
                color: AppPallete.getTextSecondary(context),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              "Sampah kosong",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppPallete.getTextPrimary(context),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Menu yang dinonaktifkan akan muncul di sini",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppPallete.getTextSecondary(context),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: AppPallete.getCardColor(context),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.05,
              ),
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
                color: Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off,
                size: 50,
                color: AppPallete.getTextSecondary(context),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              "Menu tidak ditemukan",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppPallete.getTextPrimary(context),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Tidak ada menu nonaktif dengan '$_searchQuery'",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppPallete.getTextSecondary(context),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: AppPallete.getCardColor(context),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.05,
              ),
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
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 25),
            Text(
              "Terjadi Kesalahan",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppPallete.getTextPrimary(context),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppPallete.getTextSecondary(context),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
