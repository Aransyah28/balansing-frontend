import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:balansing/models/user_model.dart';
import 'package:path/path.dart' as p;
//import 'package:balansing/models/kader_model.dart'; 
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Import paket
import 'package:balansing/services/network_error_handler.dart';


class IbuServices {
  final String _baseUrl = '${dotenv.env['API_USER_URL']}/api/ibu';


Future<List<dynamic>> getMonthlyRecap(String id, int month, int year) async {
  final url = Uri.parse('$_baseUrl/recapMonthly');
  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${User.instance.token}',
      },
      body: jsonEncode({'ibuId': id, 'month': month, 'year': year}),
    ).timeout(const Duration(seconds: 15), onTimeout: () => throw Exception('Koneksi internet lambat atau server tidak merespons. Silakan coba lagi.'));

    if (response.statusCode == 200) {
      // Dekode body sebagai List<dynamic> karena API mengembalikan array
      final List<dynamic> responseData = jsonDecode(response.body);
      return responseData;
    } else {
      final Map<String, dynamic> errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
    }
  } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
}

Future<List<Map<String, dynamic>>> getArticle() async {
  final url = Uri.parse('$_baseUrl/artikel');
  try {
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${User.instance.token}',
      }
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      // Mengonversi response.body ke List<Map<String, dynamic>>
      final List<dynamic> responseData = jsonDecode(response.body);
      return responseData.cast<Map<String, dynamic>>();
    } else {
      final Map<String, dynamic> errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
    }
  } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
}

Future<Map<String, dynamic>> getDetailArticle(String id) async {
    final url = Uri.parse('$_baseUrl/artikel/$id');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        }
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        // Mengonversi response.body ke satu Map
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return responseData;
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

Future<List<dynamic>> cekMakanan(String filePath) async {
  // Ganti nama method agar lebih sesuai dengan fungsinya
  final url = Uri.parse('$_baseUrl/makanan');

  try {
    // 1. Buat request multipart
    final request = http.MultipartRequest('POST', url);

    // 2. Tambahkan header otentikasi
    request.headers.addAll({
      'Authorization': 'Bearer ${User.instance.token}',
    });

    // 3. Tambahkan file ke request
    final file = await http.MultipartFile.fromPath(
      'file', // Nama field harus "file" sesuai dengan upload.single('file') di backend
      filePath,
      contentType: MediaType('image', p.extension(filePath).substring(1)),
    );
    request.files.add(file);

    // 4. Kirim request dan tunggu respons dengan timeout 30 detik
    final response = await request.send().timeout(const Duration(seconds: 30));

    // 5. Baca respons dari stream
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      // Dekode respons body
      final List<dynamic> responseData = jsonDecode(responseBody);
      return responseData;
    } else {
      final Map<String, dynamic> errorBody = jsonDecode(responseBody);
      throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
    }
  } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
}

  // Mengubah tipe kembalian menjadi Future<Map<String, dynamic>>
  Future<Map<String, dynamic>> getIbu(String email) async {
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
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'] ?? errorBody['error'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<List<Map<String, dynamic>>> getAllAnak(String email) async {
    final String emailParam = email.isEmpty ? 'null' : email;
    final url = Uri.parse('$_baseUrl/anak/$emailParam');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded.map((x) => Map<String, dynamic>.from(x)));
        } else if (decoded is Map && decoded.containsKey('message')) {
          return [];
        }
        return [];
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'] ?? errorBody['error'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<Map<String, dynamic>> getDetailAnak(String id) async {
    final url = Uri.parse('$_baseUrl/anakDetail/$id');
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
        return responseData;
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'] ?? errorBody['error'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

  Future<Map<String, dynamic>> getDataDashboard(String id) async {
    final url = Uri.parse('$_baseUrl/dashboard/$id');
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
        return responseData;
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(NetworkErrorHandler.parseError(errorBody['message'] ?? errorBody['error'], statusCode: response.statusCode));
      }
    } catch (e) {
      throw Exception(NetworkErrorHandler.parseError(e));
    }
  }

Future<Map<String, dynamic>> getDashboardAnak(String id) async {
  final url = Uri.parse('$_baseUrl/allRecapAnak/$id');
  try {
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${User.instance.token}',
      },
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      // Decode body sebagai Map<String, dynamic> karena API mengembalikan objek tunggal
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      return responseData;
    } else {
      final Map<String, dynamic> errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
    }
  } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
}

Future<Map<String, dynamic>> getDetailRecap(String id) async {
  final url = Uri.parse('$_baseUrl/recap/$id');
  try {
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${User.instance.token}',
      },
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      // Decode body sebagai Map<String, dynamic> karena API mengembalikan objek tunggal
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      return responseData;
    } else {
      final Map<String, dynamic> errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
    }
  } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
}

  Future<Map<String, dynamic>> postAnakIbu(Map<String, dynamic> data) async {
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
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Gagal mengupload data anak (Status ${response.statusCode})');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> postRecapAnak(Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/recap');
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
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> editRecapAnak(String id, Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/recap/$id');
    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> postRecapKader(Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/recap-kader');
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
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> deleteAnak(String id) async {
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
      // Decode body sebagai Map<String, dynamic> karena API mengembalikan objek tunggal
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      return responseData;
    } else {
      final Map<String, dynamic> errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
    }
  } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
}

  Future<Map<String, dynamic>> editAnakIbu(Map<String, dynamic> data) async {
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
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
      }} catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

   Future<Map<String, dynamic>> generateKeberagamanMakanan(List<String> dds) async {
    final url = Uri.parse('$_baseUrl/analisis-makanan'); // Ubah endpoint agar lebih spesifik
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
        body: jsonEncode({
          "DDS": dds, 
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(
            'Gagal melakukan analisis makanan. Status: ${response.statusCode}, Pesan: ${errorBody['message'] ?? errorBody['error'] ?? 'Tidak ada pesan error'}');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> generateSanitasi(List<Map<String, dynamic>> quizHistory) async {
    final url = Uri.parse('$_baseUrl/analisis-sanitasi');
    final emailUser = User.instance.email;
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
        body: jsonEncode({
          "quizResult": quizHistory, // <- ini penting!
          "email": emailUser,
        }),
      ).timeout(const Duration(seconds: 15));

      print(jsonEncode({
          "quizResult": quizHistory, // <- ini penting!
        }),);

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(
            'Gagal melakukan analisis sanitasi. Status: ${response.statusCode}, Pesan: ${errorBody['message'] ?? errorBody['error'] ?? 'Tidak ada pesan error'}');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }


    Future<Map<String, dynamic>> generateRekomendasi(String id) async {
    final url = Uri.parse('$_baseUrl/analisis-gizi/$id');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${User.instance.token}',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final Map<String, dynamic> errorBody = jsonDecode(response.body);
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
      }} catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

  Future<Map<String, dynamic>> updateIbu(String email, Map<String, dynamic> data) async {
    final url = Uri.parse('$_baseUrl/profile');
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
        throw Exception(errorBody['message'] ?? errorBody['error'] ?? 'Terjadi kesalahan pada server');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      print('Terjadi kesalahan: $e');
      throw Exception('Terjadi kesalahan jaringan atau server. Periksa koneksi Anda.');
    }
  }

}