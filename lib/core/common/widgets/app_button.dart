import 'package:flutter/material.dart';
import '../../theme/app_pallete.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // <-- nullable
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double height;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.height = 55,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppPallete.greenPrimary;
    final fg = textColor ?? AppPallete.getTextPrimary(context);

    final VoidCallback? callback = (isLoading || onPressed == null)
        ? null
        : onPressed;

    return ElevatedButton(
      onPressed: callback, // Disable kalau lagi loading atau onPressed null
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        fixedSize: Size.fromHeight(height), // Tinggi tombol stabil
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          : Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: fg,
              ),
            ),
    );
  }
}
