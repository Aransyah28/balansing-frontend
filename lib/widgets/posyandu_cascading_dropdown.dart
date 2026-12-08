import 'package:flutter/material.dart';
import 'package:balansing/models/posyandu_model.dart';
import 'package:balansing/services/auth_services.dart';
import 'package:google_fonts/google_fonts.dart';

class PosyanduCascadingDropdown extends StatefulWidget {
  final String? initialPosyanduId;
  final Function(Posyandu?) onPosyanduSelected;
  final bool showUntilKelurahanOnly;
  final bool hideRtRwJalanForPosyandu;
  final bool isPosyanduMandatory;
  final String? posyanduAdditionalText;
  final Function(String? provinsi, String? kota, String? kecamatan, String? kelurahan)? onLocationChanged;

  const PosyanduCascadingDropdown({
    Key? key,
    this.initialPosyanduId,
    required this.onPosyanduSelected,
    this.showUntilKelurahanOnly = false,
    this.hideRtRwJalanForPosyandu = false,
    this.isPosyanduMandatory = true,
    this.posyanduAdditionalText,
    this.onLocationChanged,
  }) : super(key: key);

  @override
  _PosyanduCascadingDropdownState createState() => _PosyanduCascadingDropdownState();
}

class _PosyanduCascadingDropdownState extends State<PosyanduCascadingDropdown> {
  final AuthService _authService = AuthService();
  List<Posyandu> _allPosyandu = [];
  bool _isLoading = true;

  // Selected Values
  String? _selectedProvinsi;
  String? _selectedKota;
  String? _selectedKecamatan;
  String? _selectedKelurahan;
  String? _selectedRT;
  String? _selectedRW;
  String? _selectedJalan;
  String? _selectedPosyanduId;

  // Option Lists
  List<String> _provinsiList = [];
  List<String> _kotaList = [];
  List<String> _kecamatanList = [];
  List<String> _kelurahanList = [];
  List<String> _rtList = [];
  List<String> _rwList = [];
  List<String> _jalanList = [];
  List<Posyandu> _filteredPosyanduList = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    try {
      final List<Posyandu> data = await _authService.fetchMasterPosyandu();
      if (mounted) {
        setState(() {
          _allPosyandu = data;
          _isLoading = false;
          _populateInitialData();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      print("Failed to fetch posyandu: $e");
    }
  }

  void _triggerLocationChanged() {
    if (widget.onLocationChanged != null) {
      widget.onLocationChanged!(
        _selectedProvinsi,
        _selectedKota,
        _selectedKecamatan,
        _selectedKelurahan,
      );
    }
  }

  void _populateInitialData() {
    _provinsiList = _allPosyandu.map((p) => p.provinsi ?? '-').toSet().where((k) => k != '-').toList();

    if (widget.initialPosyanduId != null) {
      try {
        final selectedP = _allPosyandu.firstWhere(
          (p) => p.id == widget.initialPosyanduId,
        );

        _selectedProvinsi = selectedP.provinsi;
        _updateKotaList();
        _selectedKota = selectedP.kota;
        _updateKecamatanList();
        _selectedKecamatan = selectedP.kecamatan;
        _updateKelurahanList();
        _selectedKelurahan = selectedP.kelurahan;
        _updateFilteredLists();
        _selectedRT = selectedP.rt;
        _selectedRW = selectedP.rw;
        _selectedJalan = selectedP.alamatLengkap;
        _selectedPosyanduId = selectedP.id;
        
        widget.onPosyanduSelected(selectedP);
        _triggerLocationChanged();
      } catch (e) {
        print("Initial Posyandu ID not found in master data");
      }
    }
  }

  void _updateKotaList() {
    if (_selectedProvinsi == null) {
      _kotaList = [];
      return;
    }
    _kotaList = _allPosyandu
        .where((p) => p.provinsi == _selectedProvinsi)
        .map((p) => p.kota ?? '-')
        .toSet()
        .where((k) => k != '-')
        .toList();
  }

  void _updateKecamatanList() {
    if (_selectedKota == null) {
      _kecamatanList = [];
      return;
    }
    _kecamatanList = _allPosyandu
        .where((p) => p.provinsi == _selectedProvinsi && p.kota == _selectedKota)
        .map((p) => p.kecamatan ?? '-')
        .toSet()
        .where((k) => k != '-')
        .toList();
  }

  void _updateKelurahanList() {
    if (_selectedKecamatan == null) {
      _kelurahanList = [];
      return;
    }
    _kelurahanList = _allPosyandu
        .where((p) => p.provinsi == _selectedProvinsi && p.kota == _selectedKota && p.kecamatan == _selectedKecamatan)
        .map((p) => p.kelurahan)
        .toSet()
        .where((k) => k != '-')
        .toList();
  }

  void _updateFilteredLists() {
    if (_selectedKelurahan == null) {
      _filteredPosyanduList = [];
      _rtList = [];
      _rwList = [];
      _jalanList = [];
      return;
    }

    var baseFilter = _allPosyandu.where((p) =>
        p.provinsi == _selectedProvinsi &&
        p.kota == _selectedKota &&
        p.kecamatan == _selectedKecamatan &&
        p.kelurahan == _selectedKelurahan);

    if (_selectedRT != null) {
      baseFilter = baseFilter.where((p) => p.rt == _selectedRT);
    }
    if (_selectedRW != null) {
      baseFilter = baseFilter.where((p) => p.rw == _selectedRW);
    }
    if (_selectedJalan != null) {
      baseFilter = baseFilter.where((p) => p.alamatLengkap == _selectedJalan);
    }

    _filteredPosyanduList = baseFilter.toList();

    var kelurahanFilter = _allPosyandu.where((p) =>
        p.provinsi == _selectedProvinsi &&
        p.kota == _selectedKota &&
        p.kecamatan == _selectedKecamatan &&
        p.kelurahan == _selectedKelurahan);

    _rtList = kelurahanFilter.map((p) => p.rt ?? '-').toSet().where((x) => x != '-').toList();
    _rwList = kelurahanFilter.map((p) => p.rw ?? '-').toSet().where((x) => x != '-').toList();
    _jalanList = kelurahanFilter.map((p) => p.alamatLengkap ?? '-').toSet().where((x) => x != '-').toList();
  }

  void _onPosyanduPicked(String? id) {
    Posyandu? selectedP;
    setState(() {
      _selectedPosyanduId = id;
      if (id != null) {
        selectedP = _allPosyandu.firstWhere((p) => p.id == id);
        _selectedRT = selectedP!.rt;
        _selectedRW = selectedP!.rw;
        _selectedJalan = selectedP!.alamatLengkap;
      }
    });
    widget.onPosyanduSelected(selectedP);
    _triggerLocationChanged();
  }

  Widget _buildDropdown(String label, List<String> items, String? selectedValue, Function(String?) onChanged, {bool isMandatory = false, bool hasClearOption = false}) {
    List<String> displayItems = List.from(items);
    if (hasClearOption && displayItems.isNotEmpty) {
      displayItems.insert(0, "Batal (Kosongkan)");
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label + (isMandatory ? ' *' : ''),
            style: GoogleFonts.poppins(
              color: Colors.black,
              fontSize: MediaQuery.of(context).size.width * 0.035,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8.0),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              hintText: "Pilih $label",
              hintStyle: GoogleFonts.poppins(color: const Color(0xFF64748B)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
              filled: true,
              fillColor: Colors.white,
            ),
            value: items.contains(selectedValue) ? selectedValue : null,
            items: displayItems.map((item) => DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontSize: 14)),
            )).toList(),
            onChanged: (val) {
              if (val == "Batal (Kosongkan)") {
                onChanged(null);
              } else {
                onChanged(val);
              }
            },
            validator: isMandatory ? (value) => value == null ? 'Mohon pilih $label' : null : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.showUntilKelurahanOnly)
          Text(
            'Lokasi Posyandu',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        if (!widget.showUntilKelurahanOnly)
          const SizedBox(height: 12),
          
        _buildDropdown('Provinsi', _provinsiList, _selectedProvinsi, (val) {
          setState(() {
            _selectedProvinsi = val;
            _selectedKota = null;
            _selectedKecamatan = null;
            _selectedKelurahan = null;
            _selectedRT = null;
            _selectedRW = null;
            _selectedJalan = null;
            _selectedPosyanduId = null;
            _updateKotaList();
            _updateKecamatanList();
            _updateKelurahanList();
            _updateFilteredLists();
            widget.onPosyanduSelected(null);
            _triggerLocationChanged();
          });
        }, isMandatory: true),

        if (_selectedProvinsi != null)
          _buildDropdown('Kota', _kotaList, _selectedKota, (val) {
            setState(() {
              _selectedKota = val;
              _selectedKecamatan = null;
              _selectedKelurahan = null;
              _selectedRT = null;
              _selectedRW = null;
              _selectedJalan = null;
              _selectedPosyanduId = null;
              _updateKecamatanList();
              _updateKelurahanList();
              _updateFilteredLists();
              widget.onPosyanduSelected(null);
              _triggerLocationChanged();
            });
          }, isMandatory: true),

        if (_selectedKota != null)
          _buildDropdown('Kecamatan', _kecamatanList, _selectedKecamatan, (val) {
            setState(() {
              _selectedKecamatan = val;
              _selectedKelurahan = null;
              _selectedRT = null;
              _selectedRW = null;
              _selectedJalan = null;
              _selectedPosyanduId = null;
              _updateKelurahanList();
              _updateFilteredLists();
              widget.onPosyanduSelected(null);
              _triggerLocationChanged();
            });
          }, isMandatory: true),

        if (_selectedKecamatan != null)
          _buildDropdown('Kelurahan', _kelurahanList, _selectedKelurahan, (val) {
            setState(() {
              _selectedKelurahan = val;
              _selectedRT = null;
              _selectedRW = null;
              _selectedJalan = null;
              _selectedPosyanduId = null;
              _updateFilteredLists();
              widget.onPosyanduSelected(null);
              _triggerLocationChanged();
            });
          }, isMandatory: true),

        if (_selectedKelurahan != null && !widget.showUntilKelurahanOnly) ...[
          if (!widget.hideRtRwJalanForPosyandu) ...[
            Row(
              children: [
                Expanded(
                  child: _buildDropdown('RT (Opsional)', _rtList, _selectedRT, (val) {
                    setState(() {
                      _selectedRT = val;
                      _selectedPosyanduId = null;
                      _updateFilteredLists();
                      widget.onPosyanduSelected(null);
                    });
                  }, hasClearOption: true),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildDropdown('RW (Opsional)', _rwList, _selectedRW, (val) {
                    setState(() {
                      _selectedRW = val;
                      _selectedPosyanduId = null;
                      _updateFilteredLists();
                      widget.onPosyanduSelected(null);
                    });
                  }, hasClearOption: true),
                ),
              ],
            ),
            _buildDropdown('Nama Jalan (Opsional)', _jalanList, _selectedJalan, (val) {
              setState(() {
                _selectedJalan = val;
                _selectedPosyanduId = null;
                _updateFilteredLists();
                widget.onPosyanduSelected(null);
              });
            }, hasClearOption: true),
          ],

          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isPosyanduMandatory ? 'Posyandu *' : 'Posyandu (Opsional)',
                  style: GoogleFonts.poppins(
                    color: Colors.black,
                    fontSize: MediaQuery.of(context).size.width * 0.035,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8.0),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: InputDecoration(
                    hintText: "Pilih Posyandu",
                    hintStyle: GoogleFonts.poppins(color: const Color(0xFF64748B)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    filled: true,
                    fillColor: Colors.blue.shade50,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  ),
                  value: _filteredPosyanduList.any((p) => p.id == _selectedPosyanduId) ? _selectedPosyanduId : null,
                  items: [
                    if (!widget.isPosyanduMandatory && _filteredPosyanduList.isNotEmpty)
                      DropdownMenuItem(
                        value: "Kosong",
                        child: Text("Batal (Kosongkan)", style: GoogleFonts.poppins(fontSize: 14)),
                      ),
                    ..._filteredPosyanduList.map((p) => DropdownMenuItem(
                      value: p.id,
                      child: Text('${p.namaPosyandu} (${p.namaPuskesmas})', overflow: TextOverflow.ellipsis, style: GoogleFonts.poppins(fontSize: 14)),
                    )).toList()
                  ],
                  onChanged: (val) {
                    if (val == "Kosong") {
                      _onPosyanduPicked(null);
                    } else {
                      _onPosyanduPicked(val);
                    }
                  },
                  validator: widget.isPosyanduMandatory ? (value) => value == null || value == "Kosong" ? 'Mohon pilih Posyandu' : null : null,
                ),
                if (widget.posyanduAdditionalText != null) ...[
                  const SizedBox(height: 8.0),
                  Text(
                    widget.posyanduAdditionalText!,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF64748B),
                      fontSize: MediaQuery.of(context).size.width * 0.03,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ]
              ],
            ),
          ),
        ],
      ],
    );
  }
}
