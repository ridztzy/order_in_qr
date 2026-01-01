import 'package:intl/intl.dart';

class Formatters {
  // 1. Format Rupiah
  // Contoh input: 15000 -> Output: "Rp 15.000"
  static String formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID', 
      symbol: 'Rp ', 
      decimalDigits: 0, // Gak usah pake sen (,00) di belakang
    ).format(amount);
  }

  // 2. Format Tanggal Singkat (Buat List Order)
  // Output: "23 Des, 14:30"
  static String formatDateShort(DateTime date) {
    return DateFormat('d MMM, HH:mm', 'id_ID').format(date);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yy HH:mm').format(dateTime);
    // atau format lain sesuai kebutuhan
}

  // 3. Format Tanggal Lengkap (Buat Detail/Laporan)
  // Output: "Senin, 23 Desember 2025"
  static String formatDateLong(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
  }
}