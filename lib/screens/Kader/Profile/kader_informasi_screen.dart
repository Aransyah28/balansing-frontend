import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:balansing/services/kader_services.dart';
import 'package:balansing/models/user_model.dart';
import 'package:balansing/providers/KaderProvider.dart';
import 'package:provider/provider.dart';

class KaderInformasiScreen extends StatefulWidget {
  const KaderInformasiScreen({super.key});

  @override
  State<KaderInformasiScreen> createState() => _KaderInformasiScreenState();
}

class _KaderInformasiScreenState extends State<KaderInformasiScreen> {
  // --- Deklarasi TextEditingController untuk setiap TextField ---
  final TextEditingController _provinsiController = TextEditingController();
  final TextEditingController _kotaController = TextEditingController();

  final KaderServices _kaderServices = KaderServices();
  String _kaderProfileRawData = "Loading..."; // Tetap bisa digunakan untuk debugging

  // --- State untuk mengontrol status tombol (jika diperlukan, misal untuk validasi) ---
  bool _isButtonEnabled = false;
  bool _isLinkedToPosyandu = false;

  @override
  void initState() {
    super.initState();
    _provinsiController.addListener(_updateButtonState);
    _kotaController.addListener(_updateButtonState);

    // Panggil _fetchKaderProfile di initState agar data diambil saat layar pertama kali dibuat
    _fetchKaderProfile();
  }

  Future<void> _fetchKaderProfile() async {
    try {
        Map<String, dynamic> data = await _kaderServices.getKader(User.instance.email);

        setState(() {
          _kaderProfileRawData = jsonEncode(data);
          _provinsiController.text = data['provinsi'] ?? '';
          _kotaController.text = data['kota'] ?? '';
          _isLinkedToPosyandu = data['posyanduId'] != null;
        });
        print("Kader Profile Data: $data");
    } catch (e) {
      setState(() {
        _kaderProfileRawData = "Gagal memuat profil: $e";
        _provinsiController.text = 'Gagal memuat';
        _kotaController.text = 'Gagal memuat';
      });
      print('Error fetching kader profile: $e');
      print(_kaderProfileRawData); 
    }
  }

  Future<void> _updateKaderProfile() async {
    try {
      Map<String, dynamic> data = {
        'email': User.instance.email,
        'provinsi': _provinsiController.text,
        'kota': _kotaController.text,
      };

      Map<String, dynamic> response = await _kaderServices.updateKader(User.instance.email, data);
      Provider.of<DashboardProvider>(context, listen: false).fetchKaderProfile();
      print("Update Response: $response");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil kader berhasil diperbarui!')),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui profil: $e')),
      );
      print('Error updating kader profile: $e');
    }
  }

  // --- Fungsi untuk memperbarui status tombol "Simpan Perubahan" ---
  void _updateButtonState() {
    setState(() {
      _isButtonEnabled = _provinsiController.text.isNotEmpty &&
          _kotaController.text.isNotEmpty;
    });
  }

  // --- Fungsi handle untuk tombol "Simpan Perubahan" ---
  void _handleSimpanPerubahan() {
    print("--- Data Informasi Kader ---");
    print("Provinsi: ${_provinsiController.text}");
    print("Kota: ${_kotaController.text}");
    print("--------------------------");

     _updateKaderProfile(); // Panggil update profil setiap kali ada perubahan

    // Di sini Anda bisa menambahkan logika untuk menyimpan data ke database atau API
    // Misalnya:
    // SomeApiService().saveKaderInfo({
    //   'puskesmas': _puskesmasController.text,
    //   'posyandu': _posyanduController.text,
    //   // ... data lainnya
    // });

    // Tampilkan notifikasi atau navigasi setelah menyimpan
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Perubahan Diproses!')),
    );
  }

  @override
  void dispose() {
    _provinsiController.dispose();
    _kotaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Container(
        color: Colors.white,
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: width * 0.05, vertical: 10.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // --- Bagian atas yang dapat digulir (ListView) ---
            Expanded(
              child: ListView(
                children: [
                  Container(
                    color: Colors.transparent,
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Back Button
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            alignment: Alignment.centerLeft,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: height * 0.035,
                                height: height * 0.035,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  border: Border.all(
                                    color: const Color(0xFFE2E8F0),
                                    width: 1.0,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.arrow_back,
                                  color: Color(0xFF020617),
                                  size: 20.0,
                                ),
                              ),
                              const SizedBox(width: 8.0),
                              Text(
                                "Kembali",
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF020617),
                                  fontSize: width * 0.04,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: height * 0.02),
                  // --- Bagian input field dalam Container dengan border ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0), // Padding di dalam container input
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Input for Provinsi
                        Text(
                          "Provinsi",
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: width * 0.035,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: height * 0.01),
                        TextField(
                          controller: _provinsiController,
                          readOnly: _isLinkedToPosyandu,
                          decoration: InputDecoration(
                            filled: _isLinkedToPosyandu,
                            fillColor: Colors.grey.shade100,
                            hintText: "Masukan nama Provinsi",
                            hintStyle: GoogleFonts.poppins(
                              color: const Color(0xFF64748B),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                              enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFF9FC86A), width: 2.0),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                          ),
                        ),
                        SizedBox(height: height * 0.02),
                        // Input for Kota
                        Text(
                          "Kota",
                          style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: width * 0.035,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: height * 0.01),
                        TextField(
                          controller: _kotaController,
                          readOnly: _isLinkedToPosyandu,
                          decoration: InputDecoration(
                            filled: _isLinkedToPosyandu,
                            fillColor: Colors.grey.shade100,
                            hintText: "Masukan nama kota",
                            hintStyle: GoogleFonts.poppins(
                              color: const Color(0xFF64748B),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                              enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(color: Color(0xFF9FC86A), width: 2.0),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                          ),
                        ),
                        SizedBox(height: height * 0.015), // Akhir dari padding di dalam container input
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // --- Tombol Simpan Perubahan (fixed di bagian bawah) ---
            SizedBox(height: height * 0.03), // Spasi antara ListView dan tombol
            ElevatedButton(
              onPressed: _isButtonEnabled ? _handleSimpanPerubahan : null, // Tombol aktif jika _isButtonEnabled true
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9FC86A), // Warna hijau #9FC86A
                foregroundColor: Colors.white, // Warna tulisan putih
                minimumSize: Size(width * 0.87, height * 0.05), // Lebar 90% dan tinggi 6% dari layar
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), // Ujung melengkung
                ),
                textStyle: GoogleFonts.poppins(
                  fontSize: height * 0.017,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text("Simpan Perubahan"),
            ),
            SizedBox(height: height * 0.02), // Padding di bawah tombol
          ],
        ),
      ),
    );
  }
}