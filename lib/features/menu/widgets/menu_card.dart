import 'package:flutter/material.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/formatters.dart';
import '../models/menu_model.dart';

class MenuCard extends StatelessWidget {
  final MenuModel menu;

  const MenuCard({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: menu.isActive
            ? AppPallete.getCardColor(context)
            : AppPallete.getCardColor(context).withOpacity(0.6),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.1 : 0.05,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[800]
                    : Colors.grey.shade200,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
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
                        size: 40,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[400]
                            : Colors.grey,
                      ),
                    )
                  : null,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!menu.isActive)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Nonaktif',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppPallete.getTextSecondary(context),
                      ),
                    ),
                  ),
                Text(
                  menu.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppPallete.getTextPrimary(context),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.formatRupiah(menu.price),
                  style: const TextStyle(
                    color: AppPallete.greenPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: !menu.isActive
                        ? Colors.grey.withOpacity(0.15)
                        : menu.isAvailable
                        ? AppPallete.greenPrimary.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: !menu.isActive
                          ? Colors.grey.withOpacity(0.3)
                          : menu.isAvailable
                          ? AppPallete.greenPrimary.withOpacity(0.2)
                          : Colors.red.withOpacity(0.2),
                      width: 1,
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
            ),
          ),
        ],
      ),
    );
  }
}
