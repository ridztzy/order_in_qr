import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/common/widgets/app_button.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/menu_controller.dart';
import '../models/menu_model.dart';
import 'edit_menu_page.dart';

class MenuDetailPage extends ConsumerWidget {
  const MenuDetailPage({super.key, required this.menu});

  final MenuModel menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(
        title: Text(
          'Detail Menu',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppPallete.getTextPrimary(context),
          ),
        ),
        backgroundColor: AppPallete.getCardColor(context),
        elevation: 1,
        iconTheme: IconThemeData(color: AppPallete.getTextPrimary(context)),
        foregroundColor: AppPallete.getTextPrimary(context),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildHeroImage(context),
          const SizedBox(height: 16),
          _buildHeader(context),
          const SizedBox(height: 16),
          _buildInfoCard(context),
          const SizedBox(height: 16),
          _buildDescription(context),
          const SizedBox(height: 24),
          _buildActions(context, ref),
        ],
      ),
    );
  }

  Widget _buildHeroImage(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(18),
        image: menu.imageUrl != null
            ? DecorationImage(
                image: NetworkImage(menu.imageUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: menu.imageUrl == null
          ? Center(
              child: Icon(
                Icons.restaurant_menu,
                size: 56,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[400]
                    : Colors.grey,
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            menu.name,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: !menu.isActive
                ? Colors.grey.withOpacity(0.2)
                : menu.isAvailable
                ? AppPallete.greenPrimary.withOpacity(0.1)
                : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: !menu.isActive
                  ? Colors.grey.withOpacity(0.3)
                  : menu.isAvailable
                  ? AppPallete.greenPrimary.withOpacity(0.2)
                  : Colors.red.withOpacity(0.2),
            ),
          ),
          child: Text(
            menu.isActive
                ? (menu.isAvailable ? 'Tersedia' : 'Habis')
                : 'Nonaktif',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: !menu.isActive
                  ? AppPallete.getTextSecondary(context)
                  : menu.isAvailable
                  ? AppPallete.greenPrimary
                  : Colors.red,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildInfoItem(
              context,
              label: 'Harga',
              value: Formatters.formatRupiah(menu.price),
              icon: Icons.payments,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoItem(
              context,
              label: 'Kategori',
              value: menu.category?.isNotEmpty == true ? menu.category! : '-',
              icon: Icons.category,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPallete.greenPrimary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppPallete.greenPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppPallete.getTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppPallete.getTextPrimary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Deskripsi',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppPallete.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            menu.description?.isNotEmpty == true
                ? menu.description!
                : 'Belum ada deskripsi.',
            style: TextStyle(
              fontSize: 12,
              color: AppPallete.getTextSecondary(context),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, WidgetRef ref) {
    if (!menu.isActive) {
      return AppButton(
        text: 'Pulihkan Menu',
        onPressed: () async {
          await ref
              .read(menuControllerProvider.notifier)
              .restoreMenu(menuId: menu.id, context: context);
          if (context.mounted) {
            Navigator.pop(context);
          }
        },
        backgroundColor: AppPallete.greenPrimary,
        textColor: Colors.white,
        height: 48,
      );
    }

    return Row(
      children: [
        Expanded(
          child: AppButton(
            text: 'Edit',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EditMenuPage(menu: menu)),
              );
            },
            backgroundColor: AppPallete.greenPrimary,
            textColor: Colors.white,
            height: 48,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            text: 'Nonaktifkan',
            onPressed: () => _confirmDelete(context, ref),
            backgroundColor: Colors.red,
            textColor: Colors.white,
            height: 48,
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nonaktifkan Menu'),
          content: Text("Nonaktifkan menu '${menu.name}'?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await ref
                    .read(menuControllerProvider.notifier)
                    .deleteMenu(menuId: menu.id, context: context);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text(
                'Nonaktifkan',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}
