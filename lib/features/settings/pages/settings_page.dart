import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/common/widgets/loader.dart';
import '../../../core/theme/app_pallete.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/settings_controller.dart';
import 'security_page.dart';
import 'help_center_page.dart';
import 'report_issue_page.dart';
import 'profile_page.dart';

import '../../../core/theme/theme_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _autoRefreshEnabled = true;
  bool _realtimeSyncEnabled = true;

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    final currentThemeMode = ref.watch(themeProvider);

    final isDarkMode =
        currentThemeMode == ThemeMode.dark ||
        (currentThemeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Pengaturan",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppPallete.getTextPrimary(context),
              ),
            ),
            Text(
              "Kelola akun dan preferensi aplikasi",
              style: TextStyle(
                fontSize: 12,
                color: AppPallete.getTextSecondary(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: AppPallete.getCardColor(context),
        elevation: 1,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      body: profileAsync.when(
        loading: () => const Loader(),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (profile) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
            children: [
              _buildProfileCard(
                context,
                profile.name,
                profile.email,
                profile.role,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProfilePage(
                        name: profile.name,
                        email: profile.email,
                        restaurantName: profile.restaurantName,
                        restaurantSlug: profile.restaurantSlug,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildSectionTitle(context, "Preferensi"),
              const SizedBox(height: 10),
              _buildCard(
                context,
                child: Column(
                  children: [
                    _buildSwitchTile(
                      context,
                      title: "Mode Gelap",
                      subtitle: "Atur tampilan aplikasi",
                      icon: isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      value: isDarkMode,
                      onChanged: (val) {
                        ref
                            .read(themeProvider.notifier)
                            .changeTheme(
                              val ? ThemeMode.dark : ThemeMode.light,
                            );
                      },
                    ),
                    const Divider(height: 1),
                    _buildSwitchTile(
                      context,
                      title: "Notifikasi",
                      subtitle: "Info pesanan dan update penting",
                      icon: Icons.notifications_active_outlined,
                      value: _notificationsEnabled,
                      onChanged: (val) {
                        setState(() => _notificationsEnabled = val);
                      },
                    ),
                    const Divider(height: 1),
                    _buildSwitchTile(
                      context,
                      title: "Auto Refresh",
                      subtitle: "Perbarui data secara berkala",
                      icon: Icons.refresh,
                      value: _autoRefreshEnabled,
                      onChanged: (val) {
                        setState(() => _autoRefreshEnabled = val);
                      },
                    ),
                    const Divider(height: 1),
                    _buildSwitchTile(
                      context,
                      title: "Sinkron Real-time",
                      subtitle: "Streaming pesanan terbaru",
                      icon: Icons.sync,
                      value: _realtimeSyncEnabled,
                      onChanged: (val) {
                        setState(() => _realtimeSyncEnabled = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSectionTitle(context, "Restoran"),
              const SizedBox(height: 10),
              _buildCard(
                context,
                child: Column(
                  children: [
                    _buildInfoRow(
                      context,
                      Icons.store,
                      "Nama Restoran",
                      profile.restaurantName,
                    ),
                    const Divider(height: 1),
                    _buildInfoRow(
                      context,
                      Icons.link,
                      "Slug URL",
                      "@${profile.restaurantSlug}",
                    ),
                    const Divider(height: 1),
                    _buildInfoRow(
                      context,
                      Icons.star,
                      "Paket Langganan",
                      "Free Plan",
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _buildSectionTitle(context, "Keamanan dan Bantuan"),
              const SizedBox(height: 10),
              _buildCard(
                context,
                child: Column(
                  children: [
                    _buildActionTile(
                      context,
                      icon: Icons.lock_outline,
                      title: "Keamanan Akun",
                      subtitle: "Ubah kata sandi dan akses",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SecurityPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      context,
                      icon: Icons.help_outline,
                      title: "Pusat Bantuan",
                      subtitle: "Panduan penggunaan aplikasi",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HelpCenterPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    _buildActionTile(
                      context,
                      icon: Icons.bug_report_outlined,
                      title: "Laporkan Masalah",
                      subtitle: "Kirim laporan bug",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ReportIssuePage(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(authControllerProvider.notifier).logout(context);
                  },
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text(
                    "Keluar Aplikasi",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  "Versi Aplikasi 1.0.0",
                  style: TextStyle(
                    color: AppPallete.getTextSecondary(context),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppPallete.getTextPrimary(context),
      ),
    );
  }

  Widget _buildCard(BuildContext context, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.12 : 0.05,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: child,
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    String name,
    String email,
    String role, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: _buildCard(
        context,
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppPallete.greenPrimary.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                size: 30,
                color: AppPallete.greenPrimary,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppPallete.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppPallete.getTextSecondary(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppPallete.greenPrimary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      role.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppPallete.greenPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppPallete.getTextSecondary(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: AppPallete.greenPrimary, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppPallete.getTextSecondary(context),
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppPallete.getTextPrimary(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppPallete.getTextPrimary(context),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: AppPallete.getTextSecondary(context),
        ),
      ),
      secondary: Icon(icon, color: AppPallete.greenPrimary),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppPallete.greenPrimary),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppPallete.getTextPrimary(context),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: AppPallete.getTextSecondary(context),
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppPallete.getTextSecondary(context),
      ),
    );
  }
}
