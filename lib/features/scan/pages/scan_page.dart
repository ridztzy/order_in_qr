import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_pallete.dart';
import '../../orders/controllers/order_controller.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  final MobileScannerController _scanner = MobileScannerController();
  bool _processingScan = false;

  String _method = 'cash';

  String? _token;
  Map<String, dynamic>? _resolved;

  @override
  void dispose() {
    _scanner.dispose();
    super.dispose();
  }

  Future<void> _scanAgain() async {
    setState(() {
      _processingScan = false;
      _token = null;
      _resolved = null;
    });
    await _scanner.start();
  }

  Future<void> _handleToken(String raw) async {
    if (_processingScan) return;

    final token = raw.trim();
    if (token.isEmpty) return;

    setState(() => _processingScan = true);

    final data = await ref
        .read(orderControllerProvider.notifier)
        .resolveToken(token, context);

    if (!mounted) return;

    if (data == null) {
      setState(() => _processingScan = false);
      return;
    }

    await _scanner.stop();

    setState(() {
      _token = token;
      _resolved = data;
      _processingScan = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final controllerState = ref.watch(orderControllerProvider);
    final isLoading = controllerState.isLoading;

    final tableNumber = _resolved?['table_number']?.toString();
    final orderNumber = _resolved?['order_number']?.toString();
    final orderId = _resolved?['order_id']?.toString();
    final orderStatus = _resolved?['order_status']?.toString();
    final expiresAt = _resolved?['expires_at']?.toString();

    final totalNum = _resolved?['total_price'];
    final total = totalNum is num ? totalNum.toDouble() : null;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(
        title: const Text('Scan Token Pembayaran'),
        backgroundColor: AppPallete.getCardColor(context),
        elevation: 1,
        iconTheme: IconThemeData(color: AppPallete.getTextPrimary(context)),
        foregroundColor: AppPallete.getTextPrimary(context),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        actions: [
          IconButton(
            onPressed: isLoading ? null : _scanAgain,
            icon: const Icon(Icons.refresh),
            tooltip: 'Scan ulang',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                MobileScanner(
                  controller: _scanner,
                  onDetect: (capture) {
                    final barcodes = capture.barcodes;
                    if (barcodes.isEmpty) return;

                    final raw = barcodes.first.rawValue;
                    if (raw == null) return;

                    _handleToken(raw);
                  },
                ),
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppPallete.greenPrimary,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_processingScan || isLoading)
                  Container(
                    color: Colors.black.withOpacity(0.45),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            decoration: BoxDecoration(
              color: AppPallete.getCardColor(context),
              boxShadow: [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black.withOpacity(0.12),
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: _resolved == null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Arahkan kamera ke QR Token dari pelanggan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppPallete.getTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Setelah ter-scan, detail order dan total akan muncul otomatis.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppPallete.getTextSecondary(context),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detail Pesanan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppPallete.getTextPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(label: 'Meja', value: tableNumber ?? '-'),
                      _InfoRow(
                        label: 'Order',
                        value: (orderNumber != null && orderNumber!.isNotEmpty)
                            ? orderNumber!
                            : (orderId ?? '-'),
                      ),
                      _InfoRow(label: 'Status', value: orderStatus ?? '-'),
                      _InfoRow(
                        label: 'Total',
                        value: total == null ? '-' : _formatRupiah(total),
                      ),
                      if (expiresAt != null)
                        _InfoRow(label: 'Expire', value: expiresAt),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'Metode:',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppPallete.getTextPrimary(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          DropdownButton<String>(
                            value: _method,
                            items: const [
                              DropdownMenuItem(
                                value: 'cash',
                                child: Text('Cash'),
                              ),
                              DropdownMenuItem(
                                value: 'qris',
                                child: Text('QRIS'),
                              ),
                              DropdownMenuItem(
                                value: 'ewallet',
                                child: Text('Ewallet'),
                              ),
                              DropdownMenuItem(
                                value: 'card',
                                child: Text('Card'),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _method = v ?? 'cash'),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: isLoading ? null : _scanAgain,
                            icon: const Icon(Icons.qr_code_scanner),
                            label: const Text('Scan Ulang'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text(
                            'Konfirmasi Pembayaran',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          onPressed:
                              (isLoading || _token == null || total == null)
                                  ? null
                                  : () async {
                                      await ref
                                          .read(
                                            orderControllerProvider.notifier,
                                          )
                                          .confirmCashPaymentToken(
                                            _token!,
                                            _method,
                                            total,
                                            context,
                                          );
                                    },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Setelah konfirmasi, order otomatis pindah ke "queued" dan bisa diproses kitchen.',
                        style: TextStyle(
                          fontSize: 12,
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

  static String _formatRupiah(double value) {
    final v = value.round();
    final s = v.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idxFromEnd = s.length - i;
      buf.write(s[i]);
      if (idxFromEnd > 1 && idxFromEnd % 3 == 1) buf.write('.');
    }
    return 'Rp $buf';
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(color: AppPallete.getTextSecondary(context)),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppPallete.getTextPrimary(context),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
