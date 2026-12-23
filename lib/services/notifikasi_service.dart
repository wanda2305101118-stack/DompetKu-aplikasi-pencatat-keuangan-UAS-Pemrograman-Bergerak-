import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../db/database_helper.dart';
import '../utils/format.dart';

/// Notifikasi lokal perangkat: pengingat harian dan peringatan anggaran.
class NotifikasiService {
  NotifikasiService._();
  static final NotifikasiService instance = NotifikasiService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _siap = false;

  static const _idPengingat = 1;
  static const _idAnggaran = 2;

  static const NotificationDetails _detail = NotificationDetails(
    android: AndroidNotificationDetails(
      'dompetku_umum',
      'Notifikasi DompetKu',
      channelDescription: 'Pengingat harian dan peringatan anggaran',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    if (_siap) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    await _android?.requestNotificationsPermission();
    _siap = true;
  }

  Future<bool> _punyaIzin() async =>
      await _android?.requestNotificationsPermission() ?? true;

  /// Pengingat berulang setiap 24 jam sejak diaktifkan.
  /// Mengembalikan false jika izin notifikasi ditolak.
  Future<bool> aktifkanPengingat() async {
    if (!await _punyaIzin()) return false;
    await _plugin.periodicallyShow(
      _idPengingat,
      'Sudah catat keuangan hari ini?',
      'Yuk catat pemasukan dan pengeluaranmu di DompetKu.',
      RepeatInterval.daily,
      _detail,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    return true;
  }

  Future<void> matikanPengingat() => _plugin.cancel(_idPengingat);

  /// Dipanggil setelah menyimpan pengeluaran. Memberi peringatan jika
  /// anggaran kategori tersebut sudah 80% atau terlampaui.
  Future<void> cekAnggaran(int kategoriId) async {
    try {
      final list = await DatabaseHelper.instance.getAnggaran(DateTime.now());
      for (final a in list) {
        if (a['kategori_id'] != kategoriId) continue;
        final batas = (a['batas'] as num).toDouble();
        final terpakai = (a['terpakai'] as num).toDouble();
        if (batas <= 0) return;
        final rasio = terpakai / batas;
        final nama = a['kategori_nama'] as String;

        if (rasio > 1) {
          await _plugin.show(
            _idAnggaran,
            'Anggaran terlampaui',
            'Pengeluaran $nama melebihi batas ${rupiah(batas)}.',
            _detail,
          );
        } else if (rasio >= 0.8) {
          await _plugin.show(
            _idAnggaran,
            'Anggaran hampir habis',
            'Pengeluaran $nama sudah ${(rasio * 100).toStringAsFixed(0)}% dari batas.',
            _detail,
          );
        }
      }
    } catch (_) {
      // Notifikasi gagal tidak boleh menggagalkan penyimpanan transaksi.
    }
  }
}
