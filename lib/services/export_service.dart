import 'dart:io';
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:balansing/models/user_model.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:balansing/services/kader_services.dart';

class ExportService {
  static Future<void> exportRiwayatToExcel(
      List<Map<String, dynamic>> dataRiwayat) async {
    try {
      // Ambil data kader terbaru (untuk statistik dan edukasi)
      final email = User.instance.email;
      final kaderInfo = await KaderServices().getKader(email);

      var excel = Excel.createExcel();

      // 1. Sheet Data Riwayat Mentah
      Sheet sheetData = excel['Data Riwayat'];
      excel.setDefaultSheet('Data Riwayat');

      // Header Row
      List<String> headers = [
        'Tanggal Pemeriksaan',
        'Nama Anak',
        'Nama Ibu',
        'Jenis Kelamin',
        'Usia (Bulan)',
        'Berat Badan (kg)',
        'Tinggi Badan (cm)',
        'Status Stunting',
        'Status Anemia'
      ];

      CellStyle headerStyle = CellStyle(
        bold: true,
        leftBorder: Border(borderStyle: BorderStyle.Thin),
        rightBorder: Border(borderStyle: BorderStyle.Thin),
        topBorder: Border(borderStyle: BorderStyle.Thin),
        bottomBorder: Border(borderStyle: BorderStyle.Thin),
      );

      CellStyle dataStyle = CellStyle(
        leftBorder: Border(borderStyle: BorderStyle.Thin),
        rightBorder: Border(borderStyle: BorderStyle.Thin),
        topBorder: Border(borderStyle: BorderStyle.Thin),
        bottomBorder: Border(borderStyle: BorderStyle.Thin),
      );

      Map<int, int> maxColWidths = {};
      for (int i = 0; i < headers.length; i++) {
        maxColWidths[i] = headers[i].length;
      }

      sheetData.appendRow(headers.map((e) => TextCellValue(e)).toList());
      for (int i = 0; i < headers.length; i++) {
        sheetData
            .cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
            .cellStyle = headerStyle;
      }

      // Mengisi baris data dan kalkulasi statistik
      int stuntingCount = 0;
      int anemiaCount = 0;
      int lakiCount = 0;
      int perempuanCount = 0;
      DateTime? minDate;
      DateTime? maxDate;

      for (var anak in dataRiwayat) {
        DateTime? tanggalPemeriksaan;
        if (anak['tanggal'] != null) {
          tanggalPemeriksaan = DateTime.tryParse(anak['tanggal'].toString());
        }

        // Rentang Waktu
        if (tanggalPemeriksaan != null) {
          if (minDate == null || tanggalPemeriksaan.isBefore(minDate)) {
            minDate = tanggalPemeriksaan;
          }
          if (maxDate == null || tanggalPemeriksaan.isAfter(maxDate)) {
            maxDate = tanggalPemeriksaan;
          }
        }

        // Statistik Kasus
        final statusStunting = anak['stunting']?.toString() ?? 'Normal';
        if (statusStunting.toLowerCase().contains('pendek')) {
          stuntingCount++;
        }

        final statusAnemia =
            (anak['anemia'] == true || anak['anemia'] == 'true')
                ? 'Anemia'
                : 'Normal';
        if (anak['anemia'] == true || anak['anemia'] == 'true') {
          anemiaCount++;
        }

        final gender = anak['jenisKelamin']?.toString() ?? 'Laki-laki';
        if (gender.toLowerCase() == 'laki-laki') {
          lakiCount++;
        } else {
          perempuanCount++;
        }

        List<String> rowData = [
          tanggalPemeriksaan != null
              ? DateFormat('dd/MM/yyyy').format(tanggalPemeriksaan)
              : '-',
          anak['nama']?.toString() ?? '-',
          anak['namaIbu']?.toString() ?? '-',
          gender,
          anak['usia']?.toString() ?? '-',
          anak['beratBadan']?.toString() ?? '-',
          anak['tinggiBadan']?.toString() ?? '-',
          statusStunting,
          statusAnemia,
        ];

        for (int i = 0; i < rowData.length; i++) {
          if (rowData[i].length > (maxColWidths[i] ?? 0)) {
            maxColWidths[i] = rowData[i].length;
          }
        }

        sheetData.appendRow(rowData.map((e) => TextCellValue(e)).toList());

        int currentRowIndex = sheetData.maxRows - 1;
        for (int i = 0; i < rowData.length; i++) {
          sheetData
              .cell(CellIndex.indexByColumnRow(
                  columnIndex: i, rowIndex: currentRowIndex))
              .cellStyle = dataStyle;
        }
      }

      for (int i = 0; i < headers.length; i++) {
        sheetData.setColumnWidth(i, (maxColWidths[i]! + 3).toDouble());
      }

      // Rentang waktu string
      String rentangWaktuStr = "Tidak ada data";
      if (minDate != null && maxDate != null) {
        final df = DateFormat('dd MMM yyyy');
        if (minDate == maxDate) {
          rentangWaktuStr = df.format(minDate);
        } else {
          rentangWaktuStr = "${df.format(minDate)} - ${df.format(maxDate)}";
        }
      }

      // 2. Sheet Statistik
      Sheet sheetStat = excel['Statistik'];

      List<List<String>> statRows = [
        ['Laporan Statistik Posyandu', ''],
        ['', ''],
        ['Posyandu', kaderInfo['namaPosyandu']?.toString() ?? '-'],
        [
          'Wilayah',
          '${kaderInfo['kelurahan']?.toString() ?? '-'}, ${kaderInfo['kecamatan']?.toString() ?? '-'}'
        ],
        [
          'Provinsi/Kota',
          '${kaderInfo['provinsi']?.toString() ?? '-'} / ${kaderInfo['kota']?.toString() ?? '-'}'
        ],
        ['Rentang Waktu Data', rentangWaktuStr],
        ['', ''],
        ['Total Anak Diperiksa', dataRiwayat.length.toString()],
        ['Total Laki-laki', lakiCount.toString()],
        ['Total Perempuan', perempuanCount.toString()],
        ['Total Kasus Stunting', stuntingCount.toString()],
        ['Total Kasus Anemia', anemiaCount.toString()]
      ];

      Map<int, int> maxStatColWidths = {0: 0, 1: 0};

      for (int r = 0; r < statRows.length; r++) {
        sheetStat.appendRow(statRows[r].map((e) => TextCellValue(e)).toList());
        for (int c = 0; c < statRows[r].length; c++) {
          if (statRows[r][c].length > maxStatColWidths[c]!) {
            maxStatColWidths[c] = statRows[r][c].length;
          }
          if (statRows[r][c].isNotEmpty) {
            sheetStat
                .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r))
                .cellStyle = dataStyle;
          }
        }
      }

      sheetStat
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
          .cellStyle = headerStyle;
      sheetStat.setColumnWidth(0, (maxStatColWidths[0]! + 3).toDouble());
      sheetStat.setColumnWidth(1, (maxStatColWidths[1]! + 3).toDouble());

      // 3. Sheet Edukasi & Tinjauan
      Sheet sheetEdu = excel['Edukasi & Tinjauan'];

      String cleanMarkdown(String text) {
        if (text.isEmpty) return text;

        // Remove bold (**) and just keep the text
        text = text.replaceAllMapped(
            RegExp(r'\*\*(.*?)\*\*'), (match) => match.group(1)!);
        text = text.replaceAllMapped(
            RegExp(r'__(.*?)__'), (match) => match.group(1)!);

        // Replace markdown headers (### Header) with ALL CAPS
        text = text.replaceAllMapped(RegExp(r'^\s*#+\s+(.*)', multiLine: true),
            (match) {
          return match.group(1)!.toUpperCase();
        });

        // Replace list items (* or -) with bullet • but keep indentation
        text = text.replaceAllMapped(RegExp(r'^(\s*)[\*-]\s+', multiLine: true),
            (match) {
          return '${match.group(1)}• ';
        });

        return text.trim();
      }

      String rawTinjauan = kaderInfo['tinjauan']?.toString() ??
          'Tinjauan belum tersedia untuk posyandu ini.';

      String tinjauanPart = rawTinjauan;
      String rekomendasiPart = 'Rekomendasi belum tersedia.';

      int splitIndex = rawTinjauan.indexOf('## Rekomendasi');
      if (splitIndex != -1) {
        tinjauanPart = rawTinjauan.substring(0, splitIndex).trim();
        rekomendasiPart = rawTinjauan.substring(splitIndex).trim();
      } else {
        // Jika backend keliru menyimpan tanggal ke kolom rekomendasi, kita abaikan saja.
        String potentialRekomendasi =
            kaderInfo['rekomendasi']?.toString() ?? '';
        if (potentialRekomendasi.isNotEmpty &&
            !potentialRekomendasi.contains('Z')) {
          rekomendasiPart = potentialRekomendasi;
        }
      }

      String tinjauanText = cleanMarkdown(tinjauanPart);
      String rekomendasiText = cleanMarkdown(rekomendasiPart);

      CellStyle wrapStyle = CellStyle(
        textWrapping: TextWrapping.WrapText,
        verticalAlign: VerticalAlign.Top,
        leftBorder: Border(borderStyle: BorderStyle.Thin),
        rightBorder: Border(borderStyle: BorderStyle.Thin),
        topBorder: Border(borderStyle: BorderStyle.Thin),
        bottomBorder: Border(borderStyle: BorderStyle.Thin),
      );
      CellStyle boldWrapStyle = CellStyle(
        bold: true,
        verticalAlign: VerticalAlign.Top,
        leftBorder: Border(borderStyle: BorderStyle.Thin),
        rightBorder: Border(borderStyle: BorderStyle.Thin),
        topBorder: Border(borderStyle: BorderStyle.Thin),
        bottomBorder: Border(borderStyle: BorderStyle.Thin),
      );

      sheetEdu.appendRow(
          [TextCellValue('Tinjauan AI Berdasarkan Kondisi Posyandu')]);
      sheetEdu.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
          CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 0),
          customValue:
              TextCellValue('Tinjauan AI Berdasarkan Kondisi Posyandu'));
      sheetEdu
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
          .cellStyle = headerStyle;
      sheetEdu.appendRow([TextCellValue('')]);

      sheetEdu.appendRow([
        TextCellValue('Tinjauan:'),
        TextCellValue(tinjauanText),
        TextCellValue('Rekomendasi:'),
        TextCellValue(rekomendasiText),
      ]);

      sheetEdu
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 2))
          .cellStyle = boldWrapStyle;
      sheetEdu
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 2))
          .cellStyle = wrapStyle;
      sheetEdu
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: 2))
          .cellStyle = boldWrapStyle;
      sheetEdu
          .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: 2))
          .cellStyle = wrapStyle;

      sheetEdu.setColumnWidth(0, 15.0);
      sheetEdu.setColumnWidth(1, 60.0);
      sheetEdu.setColumnWidth(2, 18.0);
      sheetEdu.setColumnWidth(3, 60.0);

      // Hapus sheet "Sheet1" default
      if (excel.tables.containsKey('Sheet1')) {
        excel.delete('Sheet1');
      }

      final dateStr = DateFormat('dd-MM-yyyy').format(DateTime.now());
      final posyanduName = kaderInfo['namaPosyandu'] ?? 'Posyandu';
      final kelurahan = kaderInfo['kelurahan'] ?? 'Kelurahan';
      final kecamatan = kaderInfo['kecamatan'] ?? 'Kecamatan';

      final fileName =
          'Laporan Posyandu $posyanduName $kelurahan, $kecamatan $dateStr.xlsx'
              .replaceAll('  ', ' ');

      if (kIsWeb) {
        // excel.save() dengan parameter fileName akan otomatis mengunduh file di Web
        excel.save(fileName: fileName);
      } else {
        var fileBytes = excel.save();
        if (fileBytes != null) {
          final directory = await getApplicationDocumentsDirectory();
          final String filePath = '${directory.path}/$fileName';

          File file = File(filePath);
          await file.writeAsBytes(fileBytes);

          // Share file
          await Share.shareXFiles([XFile(filePath)],
              text:
                  'Laporan Kader Posyandu ${kaderInfo['namaPosyandu'] ?? ''}');
        }
      }
    } catch (e) {
      throw Exception('Gagal membuat file Excel: ${e.toString()}');
    }
  }
}
