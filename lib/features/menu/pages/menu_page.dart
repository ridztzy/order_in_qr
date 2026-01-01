import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../core/common/widgets/loader.dart';
import '../../../core/theme/app_pallete.dart';
import '../controllers/menu_controller.dart';
import '../widgets/menu_card.dart';
import 'add_menu_page.dart';
import 'edit_menu_page.dart';
import 'menu_trash_page.dart';
import '../models/menu_model.dart';
import 'menu_detail_page.dart';

class MenuPage extends ConsumerStatefulWidget {
  const MenuPage({super.key});

  @override
  ConsumerState<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<MenuPage> {
  String _searchQuery = '';
  double _appBarElevation = 0;

  final _dummyMenus = List.generate(
    4,
    (_) => MenuModel(
      id: 'dummy',
      restaurantId: 'dummy_rest',
      name: 'Nama Menu yang Panjang Biar Bagus Skeletonnya',
      description: 'Deskripsi contoh',
      category: 'Makanan',
      price: 50000.0,
      imageUrl: null,
      isAvailable: true,
      isActive: true,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final menuData = ref.watch(menuStreamProvider);
    final bool isLoading = menuData.isLoading;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: _buildModernAppBar(isLoading),
      floatingActionButton: _buildModernFAB(context),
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
              final activeMenus = menus.where((menu) => menu.isActive).toList();
              if (activeMenus.isEmpty) {
                return _buildEmptyState(context);
              }

              final filteredMenus = _filterMenus(activeMenus);
              if (filteredMenus.isEmpty) {
                return _buildNoResultsState(context);
              }

              return _buildMenuGrid(filteredMenus, isLoading: false);
            },
            error: (err, stack) => _buildErrorState(context, err.toString()),
            loading: () => _buildMenuGrid(_dummyMenus, isLoading: true),
          ),
        ),
      ),
    );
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
            onLongPress: () => _showMenuActions(context, menu),
            child: MenuCard(menu: menu),
          );
        },
      ),
    );
  }

  AppBar _buildModernAppBar(bool isLoading) {
    return AppBar(
      foregroundColor: AppPallete.getTextPrimary(context),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daftar Menu',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
          Skeletonizer(
            enabled: isLoading,
            child: Text(
              isLoading ? "12 menu tersedia" : "Menu tersedia",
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
      actions: [
        IconButton(
          onPressed: () => _showFilterDialog(context),
          icon: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.filter_alt_outlined,
              color: AppPallete.greenPrimary,
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MenuTrashPage()),
            );
          },
          icon: Icon(
            Icons.delete_outline,
            color: AppPallete.getTextSecondary(context),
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
                hintText: 'Cari nama menu atau kategori...',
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

  Widget _buildModernFAB(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 30),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppPallete.greenPrimary.withOpacity(0.3),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: FloatingActionButton.extended(
        heroTag: 'fab_add_menu',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMenuPage()),
          );
        },
        backgroundColor: AppPallete.greenPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        icon: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.9),
                Colors.white.withOpacity(0.7),
              ],
            ),
          ),
          child: Icon(Icons.add, color: AppPallete.greenPrimary, size: 22),
        ),
        label: const Text(
          'Tambah Menu',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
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

  Widget _buildEmptyState(BuildContext context) {
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 500),
      child: Center(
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
                  color: AppPallete.greenPrimary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  size: 50,
                  color: AppPallete.greenPrimary,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                "Belum ada menu",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Tambahkan menu pertama Anda untuk memulai",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppPallete.getTextSecondary(context),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 25),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.tips_and_updates,
                      color: AppPallete.greenPrimary,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Klik tombol + untuk tambah menu",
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

  void _showMenuActions(BuildContext context, MenuModel menu) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppPallete.getCardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        final isActive = menu.isActive;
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
                leading: Icon(Icons.edit, color: AppPallete.greenPrimary),
                title: Text(
                  "Edit Menu",
                  style: TextStyle(
                    color: AppPallete.getTextPrimary(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditMenuPage(menu: menu)),
                  );
                },
              ),
              if (isActive)
                ListTile(
                  leading: const Icon(
                    Icons.do_not_disturb_on_outlined,
                    color: Colors.red,
                  ),
                  title: const Text(
                    "Nonaktifkan Menu",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDeleteMenu(context, menu);
                  },
                )
              else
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
            ],
          ),
        );
      },
    );
  }

  void _confirmDeleteMenu(BuildContext context, MenuModel menu) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Nonaktifkan Menu"),
          content: Text("Nonaktifkan menu '${menu.name}'?"),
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
                    .deleteMenu(menuId: menu.id, context: context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                "Nonaktifkan",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNoResultsState(BuildContext context) {
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 500),
      child: Center(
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
                "Tidak ada menu dengan '$_searchQuery'",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppPallete.getTextSecondary(context),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 25),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: AppPallete.greenPrimary,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppPallete.greenPrimary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () => setState(() => _searchQuery = ''),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                    child: const Text(
                      "Reset Pencarian",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return AnimatedOpacity(
      opacity: 1,
      duration: const Duration(milliseconds: 500),
      child: Center(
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
              const SizedBox(height: 25),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: AppPallete.greenPrimary,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: AppPallete.greenPrimary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      ref.invalidate(menuStreamProvider);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 15,
                      ),
                    ),
                    child: const Text(
                      "Coba Lagi",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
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
                "Filter Menu",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 20),
              _buildFilterOption(context, Icons.all_inbox, "Semua Menu"),
              _buildFilterOption(context, Icons.check_circle, "Tersedia"),
              _buildFilterOption(context, Icons.remove_circle, "Habis"),
              _buildFilterOption(context, Icons.local_dining, "Makanan"),
              _buildFilterOption(context, Icons.local_drink, "Minuman"),
              _buildFilterOption(context, Icons.cake, "Dessert"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterOption(BuildContext context, IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: AppPallete.greenPrimary),
      title: Text(
        title,
        style: TextStyle(
          color: AppPallete.getTextPrimary(context),
          fontWeight: FontWeight.normal,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppPallete.getTextSecondary(context),
      ),
      onTap: () {
        Navigator.pop(context);
      },
    );
  }
}
