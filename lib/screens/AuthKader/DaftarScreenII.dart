import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:balansing/screens/AuthKader/ConfirmDaftar.dart';
import 'package:balansing/models/kader_model.dart'; // Ensure this path is correct
import 'package:balansing/services/auth_services.dart'; // <-- IMPORT YOUR AUTH SERVICE HERE
import 'package:balansing/widgets/posyandu_cascading_dropdown.dart';
import 'package:balansing/models/posyandu_model.dart';

class DaftarscreenII extends StatefulWidget {
  final String initialEmail;
  final String initialPassword;

  const DaftarscreenII({
    super.key,
    required this.initialEmail,
    required this.initialPassword,
  });

  @override
  State<DaftarscreenII> createState() => _DaftarScreenStateII();
}

class _DaftarScreenStateII extends State<DaftarscreenII> {
  Posyandu? _selectedPosyandu;

  final AuthService _authService = AuthService(); // <-- Instantiate your AuthService

  @override
  void initState() {
    super.initState();
    _updateButtonState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool _buttonEnabled = false;

  void _updateButtonState() {
    setState(() {
      _buttonEnabled = _selectedPosyandu != null;
    });
  }

  Future<void> _performRegistration() async {
    if (!_buttonEnabled) {
      return;
    }

    final Kader completeKaderData = Kader(
      email: widget.initialEmail,
      password: widget.initialPassword,
      namaPuskesmas: _selectedPosyandu!.namaPuskesmas,
      namaPosyandu: _selectedPosyandu!.namaPosyandu,
      provinsi: _selectedPosyandu!.provinsi ?? '-',
      kota: _selectedPosyandu!.kota ?? '-',
      kecamatan: _selectedPosyandu!.kecamatan ?? '-',
      kelurahan: _selectedPosyandu!.kelurahan,
      rt: _selectedPosyandu!.rt ?? '-',
      rw: _selectedPosyandu!.rw ?? '-',
      posyanduId: _selectedPosyandu!.id,
    );

    // Debugging: Print all data from the complete Kader object
    print("Complete Kader Data for Registration (from Kader model):");
    print("Email: ${completeKaderData.email}");
    // print("Password: ${completeKaderData.password}"); // Be cautious with logging sensitive data in production
    print("Nama Puskesmas: ${completeKaderData.namaPuskesmas}");
    print("Nama Posyandu: ${completeKaderData.namaPosyandu}"); // Print namaPosyandu
    print("Provinsi: ${completeKaderData.provinsi}");
    print("Kota: ${completeKaderData.kota}");
    print("Kecamatan: ${completeKaderData.kecamatan}");
    print("Kelurahan: ${completeKaderData.kelurahan}");
    print("RT: ${completeKaderData.rt}");
    print("RW: ${completeKaderData.rw}");

    // You can also print the JSON representation
    print("Kader JSON: ${completeKaderData.toJson()}");

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Mendaftarkan akun..."),
              ],
            ),
          );
        },
      );

      // --- Call your actual registration service here ---
      final String registrationMessage = await _authService.registerKader(completeKaderData);

      Navigator.pop(context); // Close loading dialog

      // If registration successful, show a success message and navigate to ConfirmDaftar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(registrationMessage),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const Confirmdaftar()),
      );
    } catch (e) {
      Navigator.pop(context); // Close loading dialog on error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')), // Clean up "Exception: " prefix
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    final Color buttonColor = _buttonEnabled ? const Color(0xFF9FC86A) : const Color(0xFF878b94);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: height * 0.07,
            left: width * 0.05,
            right: width * 0.07,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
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
                Text(
                  "Langkah 2 dari 2",
                  style: GoogleFonts.poppins(
                    color: const Color(0xFFA1A1AA),
                    fontSize: width * 0.03,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: height * 0.12,
            left: 0,
            right: 0,
            bottom: 0,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 0.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: width * 0.9,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1.0,
                      ),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Daftar",
                              style: GoogleFonts.poppins(
                                color: Colors.black,
                                fontSize: width * 0.06,
                                fontWeight: FontWeight.w600,
                                height: 1.0,
                              ),
                            ),
                            SizedBox(height: height * 0.01),
                            Text(
                              "Hampir selesai. Tetap semangat bergabung menjadi Garda Terdepan.",
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF64748B),
                                fontSize: width * 0.030,
                                fontWeight: FontWeight.normal,
                                height: 1.25,
                                letterSpacing: 0.0,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: height * 0.025,
                          width: width * 1,
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Color(0xFFE2E8F0),
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          constraints: BoxConstraints(maxHeight: height * 0.6, minHeight: height * 0.6),
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: height * 0.015),
                                PosyanduCascadingDropdown(
                                  onPosyanduSelected: (posyandu) {
                                    setState(() {
                                      _selectedPosyandu = posyandu;
                                    });
                                    _updateButtonState();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: height * 0.03),
                        SizedBox(
                          width: double.infinity,
                          height: height * 0.04,
                          child: ElevatedButton(
                            onPressed: _buttonEnabled ? _performRegistration : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: buttonColor,
                              minimumSize: Size(width * 0.9, height * 0.05),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                            child: Text(
                              "Lanjut",
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: width * 0.03,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}