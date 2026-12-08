import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:balansing/models/user_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:balansing/services/network_error_handler.dart';

class KaderServices {
  final String _baseUrl = '${dotenv.env['API_USER_URL']}/api/kader';

  // Mengubah tipe kembalian menjadi Future<Map<String, dynamic>>
  Future<Map<String, dynamic>> getKader(String email) async {
    final String emailParam = email.isEmpty ? 'null' : email;
    final url = Uri.parse('$_baseUrl/profile/$emailParam');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<List<Map<String, dynamic>>> getDetailAnakKader(String id) async {
  final url = Uri.parse('$_baseUrl/detailRecap/$id');
  try {
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${User.instance.token}',
      },
    ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return [responseData]; // ✅ Bungkus ke dalam List
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<List<Map<String, dynamic>>> deleteAnakKader(String id) async {
    final url = Uri.parse('$_baseUrl/anak/$id');
    try {
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return [responseData]; // ✅ Bungkus ke dalam List
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<List<Map<String, dynamic>>> getRecap(String email) async {
    final String emailParam = email.isEmpty ? 'null' : email;
    final url = Uri.parse('$_baseUrl/recap/$emailParam');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        return responseData.cast<Map<String, dynamic>>();
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<List<Map<String, dynamic>>> getRecapFilter(String email, int month, int year, int count) async {
    final url = Uri.parse('$_baseUrl/filterAnak');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}'
        },
        body: jsonEncode({
          'email': email,
          'month': month,
          'year': year,
          'count': count,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> responseData = jsonDecode(response.body);
        return responseData.cast<Map<String, dynamic>>();
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<Map<String, dynamic>> ubahPassword(String email, String oldPassword, String newPassword) async {
    final url = Uri.parse('$_baseUrl/password');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
        body: jsonEncode({
          'email': email,
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> postAnakKader(Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/anak');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Terjadi kesalahan pada server');
      }} catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }
  

  Future<Map<String, dynamic>> editAnakKader(Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/anak');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Terjadi kesalahan pada server');
      }} catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> updateKader(String email, Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/profile/edit');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 15));

      print(jsonEncode(data)); // Debugging: cetak data yang dikirim

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }
}