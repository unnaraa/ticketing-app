class Variable {
  static const String baseUrl = 'http://172.16.234.177:8000';

// bikin endpoint untk gambar
  static String imageBaseUrl(String? path) {
    // ngecek kaalu path nya null / kosong, return string kosong
    if(path == null || path.isEmpty) return '';
    // dicek apakah path diawali dengan / atau tidak
    // kalau ada / nya, maka dipotong pakai substring (1) -> artinya ambil dari index 1 atau mulai dari karakter 1
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl/$cleanPath';
  }
} 