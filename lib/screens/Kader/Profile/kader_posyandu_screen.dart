import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:balansing/services/kader_services.dart';
import 'package:balansing/models/user_model.dart';
import 'package:balansing/providers/KaderProvider.dart';
import 'package:provider/provider.dart';
import 'package:balansing/widgets/posyandu_cascading_dropdown.dart';
import 'package:balansing/models/posyandu_model.dart';

class KaderPosyanduScreen extends StatefulWidget {
  const KaderPosyanduScreen({super.key});

  @override
  State<KaderPosyanduScreen> createState() => _KaderPosyanduScreenState();
}

class _KaderPosyanduScreenState extends State<KaderPosyanduScreen> {
  String? _initialPosyanduId;
  Posyandu? _selectedPosyandu;

  final KaderServices _kaderServices = KaderServices();
  String _kaderProfileRawData = "Loading...";

  bool _isButtonEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchKaderProfile();
  }

  Future<void> _fetchKaderProfile() async {
    try {
      if (User.instance.email.isNotEmpty) {
        Map<String, dynamic> data = await _kaderServices.getKader(User.instance.email);

        setState(() {
          _kaderProfileRawData = jsonEncode(data);
          _initialPosyanduId = data['posyanduId']?.toString();
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateKaderPosyandu() async {
    try {
      Map<String, dynamic> data = {
        'email': User.instance.email,
      };

      if (_selectedPosyandu != null) {
        data['posyanduId'] = _selectedPosyandu!.id;
        if (_selectedPosyandu!.provinsi != null) data['provinsi'] = _selectedPosyandu!.provinsi;
        if (_selectedPosyandu!.kota != null) data['kota'] = _selectedPosyandu!.kota;
        if (_selectedPosyandu!.kecamatan != null) data['kecamatan'] = _selectedPosyandu!.kecamatan;
        data['kelurahan'] = _selectedPosyandu!.kelurahan;
      }

      await _kaderServices.updateKader(User.instance.email, data);
      Provider.of<DashboardProvider>(context, listen: false).fetchKaderProfile();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Posyandu berhasil diperbarui!')),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui posyandu: $e')),
      );
    }
  }

  void _updateButtonState() {
    setState(() {
      _isButtonEnabled = (_selectedPosyandu != null || _initialPosyanduId != null);
    });
  }

  void _handleSimpanPerubahan() {
    _updateKaderPosyandu();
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
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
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
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Pengaturan Posyandu",
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: height * 0.02),
                              if (_initialPosyanduId != null || _kaderProfileRawData != "Memuat...")
                                PosyanduCascadingDropdown(
                                  initialPosyanduId: _initialPosyanduId,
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
                      ],
                    ),
                  ),
                  SizedBox(height: height * 0.03),
                  ElevatedButton(
                    onPressed: _isButtonEnabled ? _handleSimpanPerubahan : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9FC86A),
                      foregroundColor: Colors.white,
                      minimumSize: Size(width * 0.87, height * 0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: GoogleFonts.poppins(
                        fontSize: height * 0.017,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text("Simpan Perubahan"),
                  ),
                  SizedBox(height: height * 0.06),
                ],
              ),
      ),
    );
  }
}
