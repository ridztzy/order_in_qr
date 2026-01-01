import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final bool isObscure; // Buat password biar jadi bintang-bintang
  final TextInputType keyboardType;
  final String? Function(String?)?
  validator; // Buat ngecek error (kosong/salah)
  final String? label; // <-- tambah
  final IconData? prefixIcon; // <-- tambah
  final int maxLines; // <-- tambah

  const AppTextField({
    super.key,
    required this.hintText,
    required this.controller,
    this.isObscure = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.label,
    this.prefixIcon,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    // Border & active border harus dideklarasikan di luar list children
    final borderSide = OutlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
      ),
      borderRadius: BorderRadius.circular(12), // Sudut tumpul modern
    );

    final activeBorder = borderSide.copyWith(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.primary, // Warna utama pas aktif
        width: 2,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              label!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
        TextFormField(
          controller: controller,
          obscureText: isObscure,
          keyboardType: keyboardType,
          validator: validator,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            contentPadding: const EdgeInsets.all(20), // Biar lega
            border: borderSide,
            enabledBorder: borderSide,
            focusedBorder: activeBorder,
            errorBorder: borderSide.copyWith(
              borderSide: const BorderSide(color: Colors.red),
            ),
            prefixIcon: prefixIcon != null
                ? Icon(
                    prefixIcon,
                    color: Theme.of(context).colorScheme.onSurface,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
