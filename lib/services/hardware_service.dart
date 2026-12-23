import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class HardwareException implements Exception {
  final String pesan;
  HardwareException(this.pesan);
  @override
  String toString() => pesan;
}

/// Akses hardware perangkat: kamera/galeri dan GPS.
class HardwareService {
  HardwareService._();

  static final ImagePicker _picker = ImagePicker();

  /// Mengambil foto (kamera atau galeri), menyalin ke penyimpanan aplikasi,
  /// dan mengembalikan path file-nya. Null jika dibatalkan.
  static Future<String?> ambilFoto(ImageSource sumber) async {
    final x = await _picker.pickImage(
      source: sumber,
      imageQuality: 70,
      maxWidth: 1280,
    );
    if (x == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(dir.path, 'struk'));
    if (!await folder.exists()) await folder.create(recursive: true);

    final tujuan = p.join(
        folder.path, 'struk_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(x.path).copy(tujuan);
    return tujuan;
  }

  /// Mengambil lokasi saat ini lewat GPS.
  /// Melempar [HardwareException] dengan pesan yang bisa ditampilkan.
  static Future<Position> ambilLokasi() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw HardwareException('GPS belum aktif. Nyalakan lokasi di HP.');
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.denied) {
      throw HardwareException('Izin lokasi ditolak.');
    }
    if (izin == LocationPermission.deniedForever) {
      throw HardwareException(
          'Izin lokasi ditolak permanen. Aktifkan lewat Pengaturan aplikasi.');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }
}
