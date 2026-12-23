import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaksi.dart';

/// Dinaikkan setiap data berubah supaya layar yang mendengarkan ikut refresh.
final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async => _db ??= await _init();

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'dompetku.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE kategori(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        jenis TEXT NOT NULL
      )''');
    await db.execute('''
      CREATE TABLE transaksi(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis TEXT NOT NULL,
        nominal REAL NOT NULL,
        kategori_id INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        catatan TEXT,
        foto_path TEXT,
        latitude REAL,
        longitude REAL,
        FOREIGN KEY(kategori_id) REFERENCES kategori(id)
      )''');
    await db.execute('''
      CREATE TABLE anggaran(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kategori_id INTEGER NOT NULL,
        batas REAL NOT NULL,
        bulan TEXT NOT NULL,
        FOREIGN KEY(kategori_id) REFERENCES kategori(id)
      )''');

    const pengeluaran = [
      'Makan & Minum', 'Transportasi', 'Belanja', 'Tagihan',
      'Hiburan', 'Kesehatan', 'Pendidikan', 'Lainnya',
    ];
    const pemasukan = ['Gaji', 'Uang Saku', 'Bonus', 'Lainnya'];
    final batch = db.batch();
    for (final n in pengeluaran) {
      batch.insert('kategori', {'nama': n, 'jenis': 'pengeluaran'});
    }
    for (final n in pemasukan) {
      batch.insert('kategori', {'nama': n, 'jenis': 'pemasukan'});
    }
    await batch.commit(noResult: true);
  }

  // ---------- Kategori ----------
  Future<List<Map<String, dynamic>>> getKategori(String jenis) async {
    final db = await database;
    return db.query('kategori',
        where: 'jenis = ?', whereArgs: [jenis], orderBy: 'id');
  }

  // ---------- Transaksi ----------
  Future<int> tambahTransaksi(Transaksi t) async {
    final db = await database;
    final id = await db.insert('transaksi', t.toMap());
    dataVersion.value++;
    return id;
  }

  Future<void> hapusTransaksi(int id) async {
    final db = await database;
    await db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
    dataVersion.value++;
  }

  Future<List<Transaksi>> getTransaksi({int? limit}) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT t.*, k.nama AS kategori_nama
      FROM transaksi t JOIN kategori k ON k.id = t.kategori_id
      ORDER BY t.tanggal DESC, t.id DESC
      ${limit != null ? 'LIMIT $limit' : ''}''');
    return rows.map(Transaksi.fromMap).toList();
  }

  /// Total nominal per jenis. Jika [bulan] diisi, hanya bulan tersebut.
  Future<double> total(String jenis, {DateTime? bulan}) async {
    final db = await database;
    final args = <Object>[jenis];
    var where = 'jenis = ?';
    if (bulan != null) {
      where += " AND strftime('%Y-%m', tanggal) = ?";
      args.add('${bulan.year}-${bulan.month.toString().padLeft(2, '0')}');
    }
    final r = await db.rawQuery(
        'SELECT COALESCE(SUM(nominal), 0) AS total FROM transaksi WHERE $where',
        args);
    return (r.first['total'] as num).toDouble();
  }

  // ---------- Statistik ----------
  /// Total per kategori untuk satu bulan, terbesar dulu.
  Future<List<Map<String, Object?>>> totalPerKategori(
      String jenis, DateTime bulan) async {
    final db = await database;
    return db.rawQuery('''
      SELECT k.nama AS nama, SUM(t.nominal) AS total
      FROM transaksi t JOIN kategori k ON k.id = t.kategori_id
      WHERE t.jenis = ? AND strftime('%Y-%m', t.tanggal) = ?
      GROUP BY k.id
      ORDER BY total DESC''', [jenis, '${bulan.year}-${bulan.month.toString().padLeft(2, '0')}']);
  }

  // ---------- Anggaran ----------
  Future<List<Map<String, Object?>>> getAnggaran(DateTime bulan) async {
    final db = await database;
    return db.rawQuery('''
      SELECT a.id, a.kategori_id, a.batas, k.nama AS kategori_nama,
        COALESCE((SELECT SUM(t.nominal) FROM transaksi t
                  WHERE t.kategori_id = a.kategori_id
                    AND t.jenis = 'pengeluaran'
                    AND strftime('%Y-%m', t.tanggal) = a.bulan), 0) AS terpakai
      FROM anggaran a JOIN kategori k ON k.id = a.kategori_id
      WHERE a.bulan = ?
      ORDER BY k.nama''', ['${bulan.year}-${bulan.month.toString().padLeft(2, '0')}']);
  }

  /// Membuat anggaran; jika kategori itu sudah punya anggaran bulan ini, diganti.
  Future<void> setAnggaran(int kategoriId, double batas, DateTime bulan) async {
    final db = await database;
    final key = '${bulan.year}-${bulan.month.toString().padLeft(2, '0')}';
    await db.delete('anggaran',
        where: 'kategori_id = ? AND bulan = ?', whereArgs: [kategoriId, key]);
    await db.insert('anggaran',
        {'kategori_id': kategoriId, 'batas': batas, 'bulan': key});
    dataVersion.value++;
  }

  Future<void> hapusAnggaran(int id) async {
    final db = await database;
    await db.delete('anggaran', where: 'id = ?', whereArgs: [id]);
    dataVersion.value++;
  }
}
