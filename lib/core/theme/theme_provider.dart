import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_provider.g.dart'; 

@riverpod
class ThemeNotifier extends _$ThemeNotifier {
  @override
  ThemeMode build() {
    // Default awal: Ikut Sistem HP
    return ThemeMode.system;
  }

  // Fungsi untuk mengubah tema
  void changeTheme(ThemeMode mode) {
    state = mode;
  }
}