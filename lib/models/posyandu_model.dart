class Posyandu {
  final String id;
  final String namaPosyandu;
  final String puskesmasId;
  final String? provinsi;
  final String? kota;
  final String? kecamatan;
  final String kelurahan;
  final String? rt;
  final String? rw;
  final String? alamatLengkap;
  final String namaPuskesmas;

  Posyandu({
    required this.id,
    required this.namaPosyandu,
    required this.puskesmasId,
    this.provinsi,
    this.kota,
    this.kecamatan,
    required this.kelurahan,
    this.rt,
    this.rw,
    this.alamatLengkap,
    required this.namaPuskesmas,
  });

  factory Posyandu.fromJson(Map<String, dynamic> json) {
    return Posyandu(
      id: json['id'],
      namaPosyandu: json['namaPosyandu'],
      puskesmasId: json['puskesmasId'],
      provinsi: json['provinsi'],
      kota: json['kota'],
      kecamatan: json['kecamatan'],
      kelurahan: json['kelurahan'] ?? '-',
      rt: json['rt'],
      rw: json['rw'],
      alamatLengkap: json['alamatLengkap'],
      namaPuskesmas: json['puskesmas'] != null ? json['puskesmas']['namaPuskesmas'] : '-',
    );
  }
}
