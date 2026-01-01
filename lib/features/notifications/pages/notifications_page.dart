import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/notification_controller.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsControllerProvider);

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(
        title: const Text("Notifikasi"),
        foregroundColor: AppPallete.getTextPrimary(context),
        backgroundColor: AppPallete.getCardColor(context),
        elevation: 1,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        actions: [
          TextButton(
            onPressed: notifications.isEmpty
                ? null
                : () => ref
                      .read(notificationsControllerProvider.notifier)
                      .clearAll(),
            child: Text(
              "Bersihkan",
              style: TextStyle(
                color: notifications.isEmpty
                    ? AppPallete.getTextSecondary(context)
                    : AppPallete.greenPrimary,
              ),
            ),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? _buildEmptyState(context)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return _buildNotificationTile(
                  context,
                  notif.title,
                  notif.message,
                  notif.createdAt,
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemCount: notifications.length,
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: AppPallete.getCardColor(context),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                Theme.of(context).brightness == Brightness.dark ? 0.12 : 0.05,
              ),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppPallete.greenPrimary.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                color: AppPallete.greenPrimary,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Belum ada notifikasi",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppPallete.getTextPrimary(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Notifikasi order baru akan tampil di sini",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppPallete.getTextSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTile(
    BuildContext context,
    String title,
    String message,
    DateTime createdAt,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppPallete.greenPrimary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AppPallete.greenPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppPallete.getTextPrimary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppPallete.getTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.formatDateShort(createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: AppPallete.getTextSecondary(context),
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
