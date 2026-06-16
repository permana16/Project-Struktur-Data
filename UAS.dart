import 'dart:io';

// ENUMERATION
enum StatusPrioritas {
  darurat,
  logistikEsensial,
  feriPemudik,
  reguler
}

// MIXIN
mixin NotifikasiFerizy {
  void kirimJadwalPeringatan(String namaKMP, String pesan) {
    print('>> [SISTEM FERIZY] Notifikasi ke manifes $namaKMP: "$pesan"');
  }
}

// INTERFACE
abstract class ValidasiPraMasuk {
  void cekTiketDigital();
}

// ABSTRACT CLASS
abstract class KapalPenyeberangan {
  String idManifes;
  String namaKMP;
  StatusPrioritas tingkatPrioritas;

  KapalPenyeberangan(
      this.idManifes, this.namaKMP, this.tingkatPrioritas);

  void prosesBongkarMuat();
}

// KMP PENUMPANG
class KMPPenumpang extends KapalPenyeberangan
    with NotifikasiFerizy
    implements ValidasiPraMasuk {

  KMPPenumpang(
      String id,
      String nama,
      StatusPrioritas prioritas)
      : super(id, nama, prioritas);

  @override
  void prosesBongkarMuat() {
    print(
        '>> [MUAT KAPAL] $namaKMP membuka Ramp Door. Mobil & Bus mulai masuk.');
  }

  @override
  void cekTiketDigital() {
    print(
        '>> [AUTO-GATE] Scan QR Ferizy berhasil untuk $namaKMP.');
  }

  @override
  String toString() {
    return '$namaKMP [ID: $idManifes | ${tingkatPrioritas.name}]';
  }
}

// KMP LOGISTIK
class KMPLogistik extends KapalPenyeberangan
    with NotifikasiFerizy
    implements ValidasiPraMasuk {

  String jenisMuatan;

  KMPLogistik(
      String id,
      String nama,
      StatusPrioritas prioritas,
      this.jenisMuatan)
      : super(id, nama, prioritas);

  @override
  void prosesBongkarMuat() {
    print(
        '>> [MUAT KAPAL] $namaKMP memuat truk: $jenisMuatan.');
  }

  @override
  void cekTiketDigital() {
    print(
        '>> [AUTO-GATE] Jembatan timbang sinkron dengan $namaKMP.');
  }

  @override
  String toString() {
    return '$namaKMP [ID: $idManifes | ${tingkatPrioritas.name} | $jenisMuatan]';
  }
}

// GENERIC CLASS
class BufferZoneKetapang<T extends KapalPenyeberangan> {
  final List<T> _jalurAntrean = [];

  void filterMasukJalurPenyangga(T kapal) {
    _jalurAntrean.add(kapal);
    print('>> [BUFFER ZONE] $kapal masuk antrean.');
  }

  T? alokasikanKeDermaga() {
    if (_jalurAntrean.isEmpty) return null;

    return _jalurAntrean.removeAt(0);
  }

  void urutkanJadwalBerdasarkanPrioritas() {
    _jalurAntrean.sort((a, b) =>
        a.tingkatPrioritas.index.compareTo(
            b.tingkatPrioritas.index));

    print(
        '>> [SORTING] Antrean berhasil diurutkan berdasarkan prioritas.');
  }

  void pantauKepadatan() {
    if (_jalurAntrean.isEmpty) {
      print('Antrean kosong.');
    } else {
      print('\n--- DAFTAR ANTREAN ---');

      for (int i = 0; i < _jalurAntrean.length; i++) {
        print('${i + 1}. ${_jalurAntrean[i]}');
      }
    }
  }
}

// KONTROL TRAFIK
class KontrolTrafikKetapang {
  final Map<String, KapalPenyeberangan> _databaseFerizy = {};
  final List<KapalPenyeberangan> _logDermagaGilimanuk = [];

  final BufferZoneKetapang<KapalPenyeberangan> _bufferZone;

  KontrolTrafikKetapang(this._bufferZone);

  void sinkronisasiE_Tiket(KapalPenyeberangan kapal) {
    _databaseFerizy[kapal.idManifes] = kapal;

    print(
        '>> [FERIZY CLOUD] ${kapal.namaKMP} berhasil disinkronkan.');
  }

  void panggilDariBufferZone(String idManifes) {
    if (_databaseFerizy.containsKey(idManifes)) {
      _bufferZone.filterMasukJalurPenyangga(
          _databaseFerizy[idManifes]!);
    } else {
      print('>> [DENIED] Data tidak ditemukan!');
    }
  }

void eksekusiPenyeberangan() {
  KapalPenyeberangan? kapalSiap =
      _bufferZone.alokasikanKeDermaga();

  if (kapalSiap != null) {
    print('\n=== PROSES PENYEBERANGAN ===');

    if (kapalSiap is ValidasiPraMasuk) {
      (kapalSiap as ValidasiPraMasuk)
          .cekTiketDigital();
    }

    if (kapalSiap is NotifikasiFerizy) {
      (kapalSiap as NotifikasiFerizy)
          .kirimJadwalPeringatan(
        kapalSiap.namaKMP,
        'Persiapan berlayar ke Gilimanuk.',
      );
    }

    kapalSiap.prosesBongkarMuat();

    _logDermagaGilimanuk.add(kapalSiap);

    print(
        '>> [SUKSES] ${kapalSiap.namaKMP} berhasil berangkat.');
  } else {
    print('Tidak ada kapal dalam antrean.');
  }
}

  void cekKapalTerakhirTibaDiBali() {
    print('\n--- TRACKING GILIMANUK ---');

    if (_logDermagaGilimanuk.isEmpty) {
      print('Belum ada kapal tiba.');
    } else {
      print(
          'Kapal terakhir tiba: ${_logDermagaGilimanuk.last}');
    }
  }

  void cariManifesKapal(String keyword) {
    print('\n--- HASIL PENCARIAN ---');

    var hasil = _databaseFerizy.values
        .where((k) =>
            k.namaKMP.toLowerCase().contains(
                keyword.toLowerCase()))
        .toList();

    if (hasil.isEmpty) {
      print('Data tidak ditemukan.');
    } else {
      for (var kapal in hasil) {
        print(kapal);
      }
    }
  }

  BufferZoneKetapang<KapalPenyeberangan> get buffer =>
      _bufferZone;
}

// ======================= MAIN =======================

void main() {
  var buffer =
      BufferZoneKetapang<KapalPenyeberangan>();

  var sistem = KontrolTrafikKetapang(buffer);

  int jumlah;

  print('=== INPUT DATA KAPAL ===');
  stdout.write('Masukkan jumlah kapal: ');
  jumlah = int.parse(stdin.readLineSync()!);

  for (int i = 0; i < jumlah; i++) {
    print('\nData Kapal ke-${i + 1}');

    stdout.write('ID Manifes : ');
    String id = stdin.readLineSync()!;

    stdout.write('Nama KMP : ');
    String nama = stdin.readLineSync()!;

    print('Pilih Prioritas:');
    print('1. Darurat');
    print('2. Logistik Esensial');
    print('3. Feri Pemudik');
    print('4. Reguler');

    stdout.write('Pilihan : ');
    int pilihan = int.parse(stdin.readLineSync()!);

    StatusPrioritas prioritas;

    switch (pilihan) {
      case 1:
        prioritas = StatusPrioritas.darurat;
        break;
      case 2:
        prioritas = StatusPrioritas.logistikEsensial;
        break;
      case 3:
        prioritas = StatusPrioritas.feriPemudik;
        break;
      default:
        prioritas = StatusPrioritas.reguler;
    }

    print('Jenis Kapal:');
    print('1. Penumpang');
    print('2. Logistik');

    stdout.write('Pilihan : ');
    int jenis = int.parse(stdin.readLineSync()!);

    if (jenis == 1) {
      var kapal =
          KMPPenumpang(id, nama, prioritas);

      sistem.sinkronisasiE_Tiket(kapal);
      sistem.panggilDariBufferZone(id);

    } else {
      stdout.write('Jenis Muatan : ');
      String muatan = stdin.readLineSync()!;

      var kapal = KMPLogistik(
          id,
          nama,
          prioritas,
          muatan);

      sistem.sinkronisasiE_Tiket(kapal);
      sistem.panggilDariBufferZone(id);
    }
  }

  print('\n=== KONDISI ANTREAN AWAL ===');
  sistem.buffer.pantauKepadatan();

  print('\n=== SORTING PRIORITAS ===');
  sistem.buffer.urutkanJadwalBerdasarkanPrioritas();

  print('\n=== ANTREAN SETELAH SORTING ===');
  sistem.buffer.pantauKepadatan();

  print('\n=== PROSES PENYEBERANGAN ===');

  while (true) {
    stdout.write('\nLanjut proses kapal? (y/n): ');

    String jawab =
        stdin.readLineSync()!.toLowerCase();

    if (jawab == 'y') {
      sistem.eksekusiPenyeberangan();
    } else {
      break;
    }
  }

  sistem.cekKapalTerakhirTibaDiBali();

  stdout.write('\nCari nama kapal: ');
  String keyword = stdin.readLineSync()!;

  sistem.cariManifesKapal(keyword);
}