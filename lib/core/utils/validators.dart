class Validators {
  // Cek apakah kolom diisi?
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Kolom ini wajib diisi ya brok!';
    }
    return null;
  }

  // Cek apakah format email benar?
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email harus diisi';
    }
    // Regex standar buat email
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email salah brok';
    }
    return null;
  }

  // Cek minimal karakter (misal password min 6)
  static String? minLength(String? value, int min) {
    if (value == null || value.length < min) {
      return 'Minimal $min karakter ya';
    }
    return null;
  }
}