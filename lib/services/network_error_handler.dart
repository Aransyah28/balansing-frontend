import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Helper kelas terpusat untuk memformat exception jaringan & server menjadi pesan Bahasa Indonesia.
class NetworkErrorHandler {
  /// Mengembalikan pesan error terformat dalam Bahasa Indonesia.
  static String parseError(dynamic error, {int? statusCode}) {
    if (statusCode != null && statusCode >= 500) {
      return 'Server Balansing sedang tidak dapat dijangkau (Server Down / Error $statusCode). Silakan coba lagi nanti.';
    }

    if (error is SocketException) {
      return 'Koneksi internet Anda terputus atau tidak stabil. Periksa jaringan Anda dan coba lagi.';
    } else if (error is TimeoutException) {
      return 'Koneksi timeout. Internet Anda lambat atau server Balansing belum merespons.';
    } else if (error is http.ClientException) {
      return 'Gagal terhubung ke server Balansing. Silakan periksa koneksi internet Anda.';
    } else if (error is FormatException) {
      return 'Gagal memproses data dari server. Format data tidak sesuai.';
    } else if (error is Exception) {
      final msg = error.toString().replaceFirst('Exception: ', '').trim();
      if (msg.contains('SocketException') ||
          msg.contains('ClientException') ||
          msg.contains('Failed host lookup') ||
          msg.contains('Connection refused')) {
        return 'Koneksi internet Anda terputus atau tidak stabil. Periksa jaringan Anda.';
      }
      return msg.isEmpty ? 'Terjadi kesalahan pada sistem. Silakan coba lagi.' : msg;
    }

    return 'Terjadi kesalahan tak terduga. Silakan coba lagi.';
  }
}
