import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:balansing/services/ibu_services.dart';
import 'package:balansing/screens/Ibu/Cek/ibu_cek_II_screen.dart';
import 'package:provider/provider.dart';
import 'package:balansing/providers/IbuProvider.dart';
import 'package:balansing/models/user_model.dart';

class IbuTambahAnakIIScreen extends StatefulWidget {
  final Map<String, dynamic> dataAnak;

  const IbuTambahAnakIIScreen({super.key, required this.dataAnak});

  @override
  State<IbuTambahAnakIIScreen> createState() => _IbuTambahAnakIIScreenState();
}

class _IbuTambahAnakIIScreenState extends State<IbuTambahAnakIIScreen> {
  bool? _konjungtivitaNormal;
  bool? _kukuBersih;
  bool? _tampakLemas;
  bool? _tampakPucat;
  bool? _riwayatAnemia;

  bool _isLoading = false;
  
  bool _isContohVisible = false;
  bool _isContohVisibleII = false;
  final Color _colorSembunyikan = const Color(0xFF64748B);
  final Color _colorLihat = const Color(0xFF9FC86A);

  void _toggleContohVisibility() {
    setState(() {
      _isContohVisible = !_isContohVisible;
    });
  }

  void _toggleContohVisibilityII() {
    setState(() {
      _isContohVisibleII = !_isContohVisibleII;
    });
  }

  void _showSnackbar(String message, Color backgroundColor, Color textColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: textColor, fontWeight: FontWeight.w500),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildRadioRow({
    required String title,
    required String question,
    required bool valueForYes,
    required String labelForYes,
    required bool valueForNo,
    required String labelForNo,
    required bool? groupValue,
    required ValueChanged<bool?> onChanged,
    required double width,
    required double height,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontSize: width * 0.04,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: height * 0.01),
        Text(
          question,
          style: GoogleFonts.poppins(
            color: const Color(0xFF64748B),
            fontSize: width * 0.035,
            fontWeight: FontWeight.w400,
          ),
        ),
        SizedBox(height: height * 0.015),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: InkWell(
                onTap: () => onChanged(valueForYes),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: groupValue == valueForYes ? const Color(0xFFF4F9EC) : Colors.white,
                    border: Border.all(
                      color: groupValue == valueForYes ? const Color(0xFF9FC86A) : const Color(0xFFE2E8F0),
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Center(
                    child: Text(
                      labelForYes,
                      style: GoogleFonts.poppins(
                        color: groupValue == valueForYes ? const Color(0xFF9FC86A) : Colors.black,
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: width * 0.04),
            Expanded(
              child: InkWell(
                onTap: () => onChanged(valueForNo),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  decoration: BoxDecoration(
                    color: groupValue == valueForNo ? const Color(0xFFF4F9EC) : Colors.white,
                    border: Border.all(
                      color: groupValue == valueForNo ? const Color(0xFF9FC86A) : const Color(0xFFE2E8F0),
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Center(
                    child: Text(
                      labelForNo,
                      style: GoogleFonts.poppins(
                        color: groupValue == valueForNo ? const Color(0xFF9FC86A) : Colors.black,
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool get _isButtonActive {
    return _konjungtivitaNormal != null &&
        _kukuBersih != null &&
        _tampakLemas != null &&
        _tampakPucat != null &&
        _riwayatAnemia != null;
  }

  Future<void> _submitData() async {
    if (!_isButtonActive) return;

    setState(() {
      _isLoading = true;
    });

    final dataToSubmit = Map<String, dynamic>.from(widget.dataAnak);
    dataToSubmit.addAll({
      "konjungtivitaNormal": _konjungtivitaNormal,
      "kukuBersih": _kukuBersih,
      "tampakLemas": _tampakLemas,
      "tampakPucat": _tampakPucat,
      "riwayatAnemia": _riwayatAnemia,
    });

    try {
      final responseData = await IbuServices().postAnakIbu(dataToSubmit);
      
      if (mounted) {
        _showSnackbar("Data anak dan kesehatan berhasil ditambahkan!", const Color(0xFF9FC86A), Colors.white);
        
        // Memanggil generateRekomendasi untuk menghasilkan markdown AI
        final String? kodeRecap = responseData['kodeRecap'];
        if (kodeRecap != null) {
          try {
            await IbuServices().generateRekomendasi(kodeRecap);
          } catch (e) {
            print("Gagal generate rekomendasi: $e");
          }
        }

        // Refresh profil agar data anak muncul
        final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
        profileProvider.fetchProfile(User.instance.email);
        
        final dynamic anakData = responseData['anakKader'];
        final String? idAnak = anakData != null ? anakData['id'] : null;
        
        if (kodeRecap != null && idAnak != null) {
          // Gantikan halaman Tambah Anak II dan I, lalu push layar Hasil
          Navigator.pop(context); // Kembali ke Tambah Anak 1
          Navigator.pop(context); // Kembali ke Profil
          
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => IbuCekIIScreen(
                id: kodeRecap,
                idAnak: idAnak,
              ),
            ),
          );
        } else {
          // Fallback jika respons tidak memiliki ID (seharusnya selalu ada dengan update terbaru)
          Navigator.pop(context); // Kembali ke Tambah Anak 1
          Navigator.pop(context); // Kembali ke Profil
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackbar("Gagal menambahkan data: ${e.toString()}", Colors.red, Colors.white);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: !_isLoading,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: width * 0.05, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () {
                              if (!_isLoading) Navigator.pop(context);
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
                              color: const Color(0xFF64748B),
                              fontSize: width * 0.035,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: height * 0.03),
                      Text(
                        "Gejala Klinis (Anemia)",
                        style: GoogleFonts.poppins(
                          color: const Color.fromARGB(255, 0, 1, 3),
                          fontSize: width * 0.05,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: height * 0.01),
                      Text(
                        "Lengkapi data gejala berikut untuk analisis awal kesehatan anak yang lebih akurat.",
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF64748B),
                          fontSize: width * 0.035,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: height * 0.03),
                      
                      // Gejala Card
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Konjungtiva
                            _buildRadioRow(
                              title: "Konjungtiva",
                              question: "Saat kelopak mata bawah ditarik perlahan, apakah warnanya merah segar?",
                              valueForYes: true,
                              labelForYes: "Merah Segar",
                              valueForNo: false,
                              labelForNo: "Pucat",
                              groupValue: _konjungtivitaNormal,
                              onChanged: (value) => setState(() => _konjungtivitaNormal = value),
                              width: width,
                              height: height,
                            ),
                            TextButton(
                              onPressed: _toggleContohVisibility,
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_isContohVisible ? 'Sembunyikan Contoh' : 'Lihat Contoh', style: TextStyle(color: _isContohVisible ? _colorSembunyikan : _colorLihat, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 4),
                                  Icon(_isContohVisible ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: _isContohVisible ? _colorSembunyikan : _colorLihat),
                                ],
                              ),
                            ),
                            if (_isContohVisible)
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(children: [
                                  SizedBox(height: height * 0.15, child: Image.asset('assets/images/konjungtivaI.png')),
                                  SizedBox(width: width * 0.05),
                                  SizedBox(height: height * 0.15, child: Image.asset('assets/images/konjungtivaII.jpg')),
                                ]),
                              ),
                            SizedBox(height: height * 0.02),

                            // Kuku
                            _buildRadioRow(
                              title: "Kuku",
                              question: "Apakah kuku anak bersih dan tidak rapuh?",
                              valueForYes: true,
                              labelForYes: "Ya, bersih",
                              valueForNo: false,
                              labelForNo: "Rapuh/Pucat",
                              groupValue: _kukuBersih,
                              onChanged: (value) => setState(() => _kukuBersih = value),
                              width: width,
                              height: height,
                            ),
                            TextButton(
                              onPressed: _toggleContohVisibilityII,
                              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_isContohVisibleII ? 'Sembunyikan Contoh' : 'Lihat Contoh', style: TextStyle(color: _isContohVisibleII ? _colorSembunyikan : _colorLihat, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 4),
                                  Icon(_isContohVisibleII ? Icons.arrow_drop_up : Icons.arrow_drop_down, color: _isContohVisibleII ? _colorSembunyikan : _colorLihat),
                                ],
                              ),
                            ),
                            if (_isContohVisibleII)
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(children: [
                                  SizedBox(height: height * 0.15, child: Image.asset('assets/images/kukuI.png')),
                                  SizedBox(width: width * 0.05),
                                  SizedBox(height: height * 0.15, child: Image.asset('assets/images/kukunew.png')),
                                ]),
                              ),
                            SizedBox(height: height * 0.02),

                            // Lemas
                            _buildRadioRow(
                              title: "Lemas",
                              question: "Anak terlihat Lemas?",
                              valueForYes: true,
                              labelForYes: "Ya",
                              valueForNo: false,
                              labelForNo: "Tidak",
                              groupValue: _tampakLemas,
                              onChanged: (value) => setState(() => _tampakLemas = value),
                              width: width,
                              height: height,
                            ),
                            SizedBox(height: height * 0.02),

                            // Pucat
                            _buildRadioRow(
                              title: "Pucat",
                              question: "Anak terlihat pucat?",
                              valueForYes: true,
                              labelForYes: "Ya",
                              valueForNo: false,
                              labelForNo: "Tidak",
                              groupValue: _tampakPucat,
                              onChanged: (value) => setState(() => _tampakPucat = value),
                              width: width,
                              height: height,
                            ),
                            SizedBox(height: height * 0.02),

                            // Riwayat Anemia
                            _buildRadioRow(
                              title: "Riwayat Anemia",
                              question: "Apakah anak memiliki riwayat anemia?",
                              valueForYes: true,
                              labelForYes: "Ya",
                              valueForNo: false,
                              labelForNo: "Tidak",
                              groupValue: _riwayatAnemia,
                              onChanged: (value) => setState(() => _riwayatAnemia = value),
                              width: width,
                              height: height,
                            ),
                          ],
                        ),
                      ),
                      
                      SizedBox(height: height * 0.04),
                      
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isButtonActive ? _submitData : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isButtonActive ? const Color(0xFF9FC86A) : Colors.grey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            elevation: 0,
                          ),
                          child: Text(
                            "Simpan dan Cek Hasil",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: width * 0.035,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.06),
                    ],
                  ),
                ),
              ),
            ),
            if (_isLoading)
              Material(
                color: Colors.black.withValues(alpha: 0.3),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9FC86A)),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Menyimpan data...\nMohon tunggu.",
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: width * 0.04,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
