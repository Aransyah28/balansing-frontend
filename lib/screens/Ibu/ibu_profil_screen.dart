import 'dart:convert';
import 'package:balansing/providers/IbuProvider.dart';
import 'package:balansing/screens/Ibu/Profile/ibu_data_anak_screen.dart';
import 'package:balansing/services/ibu_services.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:balansing/models/user_model.dart';
import 'package:balansing/screens/onboarding_screen.dart';
import 'package:balansing/screens/Ibu/Profile/ibu_informasi_screen.dart';
import 'package:balansing/screens/Ibu/Profile/ibu_posyandu_screen.dart';
import 'package:balansing/screens/Ibu/Profile/ibu_email_screen.dart';
import 'package:balansing/screens/Kader/Profile/kader_password_screen.dart';
import 'package:provider/provider.dart';

class IbuProfilScreen extends StatefulWidget {
  const IbuProfilScreen({super.key});

  @override
  State<IbuProfilScreen> createState() => _IbuProfilScreenState();
}

class _IbuProfilScreenState extends State<IbuProfilScreen> {
  final IbuServices _ibuServices = IbuServices();
  String _ibuProfileRawData = "Loading";
  String _namaIbu = "Tidak Tersedia";
  String _jumlahAnak = "??";

  @override
  void initState() {
    super.initState();
    _fetchKaderProfile(); // Fetch data once when the screen is initialized
  }

  Future<void> _fetchKaderProfile() async {
    // Backend sekarang menggunakan authId dari token, jadi tidak apa-apa jika email kosong.

    // Set initial loading state
    setState(() {
      _namaIbu = "Memuat...";
      _jumlahAnak = "Memuat...";
    });

    try {
      Map<String, dynamic> data =
          await _ibuServices.getIbu(User.instance.email);

      setState(() {
        _ibuProfileRawData = jsonEncode(data);
        _namaIbu = data['nama'] ?? 'Tidak Tersedia';
        _jumlahAnak = data['jumlah'] ?? '??';
        _jumlahAnak = data['_count']['anakAnak'].toString();
      });
      print("Kader Profile Data: $data");
    } catch (e) {
      setState(() {
        _ibuProfileRawData = "Gagal memuat profil: $e";
        _namaIbu = "Gagal memuat";
        _jumlahAnak = "-";
      });
      print('Error fetching kader profile: $e');
      print(_ibuProfileRawData);
    }
  }

  void _handleLogout() async {
    User.instance.email = '';
    User.instance.token = '';
    User.instance.jenis = '';

    print('DEBUG: User data reset. Navigating to OnboardingScreen.');

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF9FC86A),
          onRefresh: () async {
            await _fetchKaderProfile();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
            color: Colors.white,
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: height * 0.025),
                Container(
                  width: width * 0.9,
                  color: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: width * 0.25,
                        height: width * 0.25,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey.shade200,
                        ),
                        child: Image.network(
                          'https://fqpalkzlylkiqmnsizji.supabase.co/storage/v1/object/public/Video/Images/Ibu.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.person,
                              size: width * 0.15,
                              color: Colors.grey.shade500,
                            );
                          },
                        ),
                      ),
                      SizedBox(height: height * 0.03),
                      Text(
                        _namaIbu,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: height * 0.027,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        "Ibu dari $_jumlahAnak Anak",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: height * 0.018,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      SizedBox(height: height * 0.025),
                    ],
                  ),
                ),
                SizedBox(
                  width: width * 0.9,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Detail Pribadi",
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontSize: height * 0.017,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          // Make it async to await the push
                          final profileProvider = Provider.of<ProfileProvider>(
                              context,
                              listen: false);
                          profileProvider.fetchProfile(User.instance.email);
                          print("Informasi Dasar Page");
                          await Navigator.push(
                            // Await the push so you can refresh
                            context,
                            MaterialPageRoute(
                              builder: (context) => const IbuInformasiScreen(),
                            ),
                          );
                          // After returning from KaderInformasiScreen, refresh the profile data
                          _fetchKaderProfile();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size(width * 0.9, height * 0.06),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(
                                width: 1.5, color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Informasi dasar",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w400,
                                fontSize: height * 0.017,
                                color: Colors.black,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_right,
                              color: Colors.black,
                              size: height * 0.023,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: height * 0.01,
                      ),
                      TextButton(
                        onPressed: () async {
                          // Make it async to await the push
                          print("Anak Page");
                          await Navigator.push(
                            // Await the push so you can refresh
                            context,
                            MaterialPageRoute(
                              builder: (context) => const IbuDataAnakScreen(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size(width * 0.9, height * 0.06),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(
                                width: 1.5, color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Data anak",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w400,
                                fontSize: height * 0.017,
                                color: Colors.black,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_right,
                              color: Colors.black,
                              size: height * 0.023,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: height * 0.01),
                      TextButton(
                        onPressed: () async {
                          // Make it async to await the push
                          print("Posyandu Terkait Page");
                          await Navigator.push(
                            // Await the push so you can refresh
                            context,
                            MaterialPageRoute(
                              builder: (context) => const IbuPosyanduScreen(),
                            ),
                          );
                          _fetchKaderProfile();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size(width * 0.9, height * 0.06),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(
                                width: 1.5, color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Posyandu Terkait",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w400,
                                fontSize: height * 0.017,
                                color: Colors.black,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_right,
                              color: Colors.black,
                              size: height * 0.023,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: height * 0.02),
                      Text(
                        "Keamanan dan Privasi",
                        style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontSize: height * 0.017,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          print("Ubah password Page");
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const KaderPasswordScreen(), // Replace with actual email change screen
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size(width * 0.9, height * 0.06),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(
                                width: 1.5, color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Ubah password",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w400,
                                fontSize: height * 0.017,
                                color: Colors.black,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_right,
                              color: Colors.black,
                              size: height * 0.023,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: height * 0.01),
                      TextButton(
                        onPressed: () async {
                          print("Ubah email Page");
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const IbuEmailScreen(),
                            ),
                          );
                          _fetchKaderProfile();
                        },
                        style: TextButton.styleFrom(
                          minimumSize: Size(width * 0.9, height * 0.06),
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(
                                width: 1.5, color: Color(0xFFE2E8F0)),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Ubah email",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w400,
                                fontSize: height * 0.017,
                                color: Colors.black,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_right,
                              color: Colors.black,
                              size: height * 0.023,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: height * 0.02),
                // Kotak Peringatan Email
                Container(
                  width: width * 0.9,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: User.instance.email.isEmpty ? const Color(0xFFFFFBEB) : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: User.instance.email.isEmpty ? const Color(0xFFFCD34D) : const Color(0xFF86EFAC),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        User.instance.email.isEmpty ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                        color: User.instance.email.isEmpty ? const Color(0xFFD97706) : const Color(0xFF16A34A),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          User.instance.email.isEmpty 
                              ? "Email tidak didaftarkan, segera masukkan email di form ubah email untuk fitur lupa password."
                              : "Pastikan email sudah benar dan terdaftar di perangkat untuk fitur lupa password.",
                          style: GoogleFonts.poppins(
                            fontSize: height * 0.015,
                            color: User.instance.email.isEmpty ? const Color(0xFFB45309) : const Color(0xFF15803D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: height * 0.02),
                ElevatedButton(
                  onPressed: _handleLogout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 255, 229, 229),
                    foregroundColor: const Color.fromARGB(172, 255, 132, 132),
                    minimumSize: Size(width * 0.9, height * 0.05),
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 221, 102, 102),
                        width: 1.0,
                      ),
                    ),
                    textStyle: GoogleFonts.poppins(
                      fontSize: height * 0.02,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  child: const Text("Keluar"),
                ),
              ],
            ),
          ), // Container
        ), // SingleChildScrollView
      ), // RefreshIndicator
      ), // SafeArea
    ); // Scaffold
  }
}
