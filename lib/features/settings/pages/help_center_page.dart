import 'package:flutter/material.dart';
import '../../../core/theme/app_pallete.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  String _query = '';

  final List<_HelpItem> _items = const [
    _HelpItem(
      title: "Panduan Penggunaan",
      subtitle: "Langkah cepat operasional",
      icon: Icons.menu_book_outlined,
      detail:
          "Kelola menu, meja, dan order dari dashboard utama. Pastikan status order selalu diperbarui agar dapur dan kasir sinkron.",
    ),
    _HelpItem(
      title: "Panduan QR & Pembayaran",
      subtitle: "Cara scan dan konfirmasi",
      icon: Icons.qr_code_scanner,
      detail:
          "Gunakan menu Scan untuk memproses pembayaran. Setelah scan, pilih metode bayar dan konfirmasi.",
    ),
    _HelpItem(
      title: "Cara Baca Laporan",
      subtitle: "Ringkasan omzet dan performa",
      icon: Icons.report_outlined,
      detail:
          "Laporan menampilkan omzet, jumlah order, item terjual, jam ramai, dan metode pembayaran.",
    ),
    _HelpItem(
      title: "Sinkronisasi Real-time",
      subtitle: "Update order otomatis",
      icon: Icons.sync,
      detail:
          "Aktifkan Sinkron Real-time untuk melihat order baru tanpa refresh manual.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _items.where((item) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(
        title: const Text("Pusat Bantuan"),
        foregroundColor: AppPallete.getTextPrimary(context),
        backgroundColor: AppPallete.getCardColor(context),
        elevation: 1,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        children: [
          _buildSearchBox(context),
          const SizedBox(height: 16),
          _buildCard(
            context,
            child: Column(
              children: [
                if (filtered.isEmpty)
                  _buildEmptyState(context)
                else
                  ...filtered
                      .map(
                        (item) => Column(
                          children: [
                            _buildItem(
                              context,
                              icon: item.icon,
                              title: item.title,
                              subtitle: item.subtitle,
                              onTap: () => _showHelpDetail(context, item),
                            ),
                            if (item != filtered.last) const Divider(height: 1),
                          ],
                        ),
                      )
                      .toList(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(context, child: _buildSupportRow(context)),
        ],
      ),
    );
  }

  Widget _buildSearchBox(BuildContext context) {
    return Container(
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
        onChanged: (value) => setState(() => _query = value.trim()),
        decoration: InputDecoration(
          hintText: "Cari bantuan...",
          prefixIcon: Icon(Icons.search, color: AppPallete.greenPrimary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[800]!
              : Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        ),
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

  Widget _buildItem(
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

  Widget _buildSupportRow(BuildContext context) {
    return ListTile(
      onTap: () => _showSupportDialog(context),
      leading: Icon(Icons.headset_mic, color: AppPallete.greenPrimary),
      title: Text(
        "Hubungi Support",
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppPallete.getTextPrimary(context),
        ),
      ),
      subtitle: Text(
        "Respon cepat di jam operasional",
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

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        "Tidak ada bantuan yang cocok",
        style: TextStyle(
          fontSize: 12,
          color: AppPallete.getTextSecondary(context),
        ),
      ),
    );
  }

  void _showHelpDetail(BuildContext context, _HelpItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppPallete.getCardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.detail,
                style: TextStyle(
                  fontSize: 13,
                  color: AppPallete.getTextSecondary(context),
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Support"),
          content: const Text(
            "Email: support@orderinqr.app\nWhatsApp: 08xx-xxxx-xxxx",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Tutup"),
            ),
          ],
        );
      },
    );
  }
}

class _HelpItem {
  final String title;
  final String subtitle;
  final String detail;
  final IconData icon;

  const _HelpItem({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.icon,
  });
}
