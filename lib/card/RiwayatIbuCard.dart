import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:balansing/screens/Ibu/Cek/ibu_cek_II_screen.dart';
import 'package:balansing/screens/Ibu/Cek/ibu_edit_cek_screen.dart';

// Enum untuk status stunting
enum StuntingStatus {
  normal,
  tall,
  short,
  veryShort,
}

// Kelas data untuk anak
class ChildData {
  final String name;
  final String age;
  final String gender;
  final double weight;
  final double height;
  final String stuntingStatus;
  final bool hasAnemia;
  final int childNumber;
  final String id;
  final String anakId;
  final DateTime? tanggal;
  final bool isEditable;

  ChildData({
    required this.name,
    required this.age,
    required this.gender,
    required this.weight,
    required this.height,
    required this.stuntingStatus,
    required this.hasAnemia,
    required this.childNumber,
    required this.id,
    required this.anakId,
    this.tanggal,
    this.isEditable = false,
  });
}

// Widget card untuk menampilkan data anak
class ChildCard extends StatefulWidget {
  final ChildData child;

  const ChildCard({
    super.key,
    required this.child,
  });

  @override
  State<ChildCard> createState() => _ChildCardState();
}

class _ChildCardState extends State<ChildCard> {
  bool _isExpanded = false;
  bool isStunting = true;

  @override
  void initState() {
    super.initState();
    // Set isStunting based on stuntingStatus
    isStunting = widget.child.stuntingStatus == 'short' ||
        widget.child.stuntingStatus == 'veryShort';
  }

  Color get _statusColor {
    if (isStunting && widget.child.hasAnemia) {
      return const Color(0xFFF96262); // Merah
    } else if (isStunting || widget.child.hasAnemia) {
      return const Color(0xFFE9B958); // Kuning Pastel
    } else {
      return const Color(0xFF67B056); // Hijau
    }
  }

  String get _statusText {
    if (isStunting && widget.child.hasAnemia) {
      return 'Stunting & Anemia';
    } else if (isStunting) {
      return 'Stunting';
    } else if (widget.child.hasAnemia) {
      return 'Anemia';
    } else {
      return 'Sehat';
    }
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  String _getOrdinal(int number) {
    switch (number) {
      case 1: return 'Pertama';
      case 2: return 'Kedua';
      case 3: return 'Ketiga';
      case 4: return 'Keempat';
      case 5: return 'Kelima';
      case 6: return 'Keenam';
      case 7: return 'Ketujuh';
      case 8: return 'Kedelapan';
      case 9: return 'Kesembilan';
      case 10: return 'Kesepuluh';
      default: return 'Ke-$number';
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    isStunting = widget.child.stuntingStatus == 'Pendek' ||
        widget.child.stuntingStatus == 'SangatPendek';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1.0),
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: width * 0.03, vertical: height * 0.015),
              decoration: BoxDecoration(
                color: _statusColor.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Anak ${_getOrdinal(widget.child.childNumber)}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: width * 0.03, vertical: height * 0.005),
                    decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: width * 0.02),
                        Text(
                          _statusText,
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: width * 0.03, vertical: height * 0.015),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.child.name,
                    style: GoogleFonts.poppins(
                      fontSize: width * 0.04,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: height * 0.01),
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 300),
                    crossFadeState: _isExpanded
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    firstChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.calendar_month,
                                size: width * 0.04, color: Colors.grey),
                            SizedBox(width: width * 0.02),
                            Text(widget.child.age,
                                style: GoogleFonts.poppins()),
                          ],
                        ),
                        SizedBox(height: height * 0.005),
                        Row(
                          children: [
                            Icon(Icons.person_outline,
                                size: width * 0.04, color: Colors.grey),
                            SizedBox(width: width * 0.02),
                            Text(widget.child.gender,
                                style: GoogleFonts.poppins()),
                          ],
                        ),
                        SizedBox(height: height * 0.005),
                        Row(
                          children: [
                            Icon(Icons.balance,
                                size: width * 0.04, color: Colors.grey),
                            SizedBox(width: width * 0.02),
                            Text(
                              '${widget.child.weight} kg/${widget.child.height} cm',
                              style: GoogleFonts.poppins(),
                            ),
                          ],
                        ),
                        SizedBox(height: height * 0.02),
                        Container(
                          height: height * 0.045,
                          child: Row(
                            children: [
                              Container(
                                width: width * 0.25,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF4F9EC),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFF76A73B)),
                                ),
                                child: TextButton(
                                  onPressed: () async {
                                    print('Button "Lihat Hasil" pressed!');
                                    print(widget.child.id);
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => IbuCekIIScreen(
                                            id: widget.child.id,
                                            idAnak: widget.child.anakId),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    'Lihat Hasil',
                                    style: GoogleFonts.poppins(
                                      color: const Color(0xFF76A73B),
                                      fontSize: width * 0.032,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              if (widget.child.isEditable && widget.child.tanggal != null &&
                                  DateTime.now().difference(widget.child.tanggal!).inDays <= 7)
                                Padding(
                                  padding: EdgeInsets.only(left: width * 0.02),
                                  child: Container(
                                    width: width * 0.25,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFE9B958)),
                                    ),
                                    child: TextButton(
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => IbuEditCekScreen(
                                                id: widget.child.id,
                                                idAnak: widget.child.anakId),
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: Text(
                                        'Edit Data',
                                        style: GoogleFonts.poppins(
                                          color: const Color(0xFFE9B958),
                                          fontSize: width * 0.032,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    secondChild: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: width * 0.03, vertical: height * 0.005),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _statusColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            SizedBox(width: width * 0.02),
                            Text(
                              _statusText,
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: height * 0.01),
                  Center(
                    child: InkWell(
                      onTap: _toggleExpansion,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          _isExpanded
                              ? 'Sembunyikan informasi ^'
                              : 'Tampilkan informasi v',
                          style: GoogleFonts.poppins(
                            color: _isExpanded
                                ? const Color(0xFFF96262)
                                : const Color(0xFF67B056),
                            fontWeight: FontWeight.w500,
                          ),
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
    );
  }
}
