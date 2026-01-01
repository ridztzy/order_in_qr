import 'package:flutter/material.dart';

// Fungsi Global (bisa dipanggil dimana aja asal ada context)
void showSnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar() // Tutup snackbar lama kalau ada
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: isError 
            ? Colors.red.shade700 // Merah kalau Error
            : Colors.green.shade700, // Hijau kalau Sukses
        behavior: SnackBarBehavior.floating, // Melayang (lebih modern)
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(15), // Jarak dari pinggir
      ),
    );
}