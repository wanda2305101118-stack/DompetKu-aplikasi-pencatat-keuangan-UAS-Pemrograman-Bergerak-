import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../db/database_helper.dart';

/// Dinaikkan setiap status login berubah (masuk, daftar, keluar, ubah nama).
final ValueNotifier<int> authVersion = ValueNotifier<int>(0);

/// Login lokal memakai tabel `users` di SQLite.
/// Password disimpan dalam bentuk hash SHA-256, bukan teks asli.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _kUserId = 'user_id';

  String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> register(String nama, String email, String password) async {
    final db = await DatabaseHelper.instance.database;
    final e = email.trim().toLowerCase();
    final ada = await db.query('users', where: 'email = ?', whereArgs: [e]);
    if (ada.isNotEmpty) return 'Email sudah terdaftar';
    final id = await db.insert('users', {
      'nama': nama.trim(),
      'email': e,
      'password': _hash(password),
    });
    await _simpanSesi(id);
    return null;
  }

  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> login(String email, String password) async {
    final db = await DatabaseHelper.instance.database;
    final r = await db.query('users',
        where: 'email = ? AND password = ?',
        whereArgs: [email.trim().toLowerCase(), _hash(password)]);
    if (r.isEmpty) return 'Email atau password salah';
    await _simpanSesi(r.first['id'] as int);
    return null;
  }

  Future<void> _simpanSesi(int id) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kUserId, id);
  }

  Future<Map<String, Object?>?> currentUser() async {
    final p = await SharedPreferences.getInstance();
    final id = p.getInt(_kUserId);
    if (id == null) return null;
    final db = await DatabaseHelper.instance.database;
    final r = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return r.isEmpty ? null : r.first;
  }

  Future<void> ubahNama(int id, String nama) async {
    final db = await DatabaseHelper.instance.database;
    await db.update('users', {'nama': nama.trim()},
        where: 'id = ?', whereArgs: [id]);
    authVersion.value++;
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kUserId);
    authVersion.value++;
  }
}
