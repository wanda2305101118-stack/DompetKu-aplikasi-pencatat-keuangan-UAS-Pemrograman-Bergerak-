import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../db/database_helper.dart';
import '../models/transaksi.dart';
import '../services/hardware_service.dart';
import '../services/notifikasi_service.dart';
import '../utils/format.dart';

class TambahTransaksiScreen extends StatefulWidget {
  const TambahTransaksiScreen({super.key});

  @override
  State<TambahTransaksiScreen> createState() => _TambahTransaksiScreenState();
}

class _TambahTransaksiScreenState extends State<TambahTransaksiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nominalCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  String _jenis = 'pengeluaran';
  DateTime _tanggal = DateTime.now();
  List<Map<String, dynamic>> _kategori = [];
  int? _kategoriId;

  // Hardware
  String? _fotoPath;
  double? _lat;
  double? _lng;
  bool _mencariLokasi = false;

  @override
  void initState() {
    super.initState();
    _muatKategori();
  }

  @override
  void dispose() {
    _nominalCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _muatKategori() async {
    final data = await DatabaseHelper.instance.getKategori(_jenis);
    setState(() {
      _kategori = data;
      _kategoriId = data.isNotEmpty ? data.first['id'] as int : null;
    });
  }

  Future<void> _pilihTanggal() async {
    final p = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (p != null) setState(() => _tanggal = p);
  }

  // ---------- Kamera ----------
  Future<void> _pilihFoto() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Ambil dengan kamera'),
              onTap: () => Navigator.pop(c, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(c, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (sumber == null) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await HardwareService.ambilFoto(sumber);
      if (path != null && mounted) setState(() => _fotoPath = path);
    } catch (e) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Gagal mengambil foto.')));
    }
  }

  // ---------- GPS ----------
  Future<void> _ambilLokasi() async {
    setState(() => _mencariLokasi = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pos = await HardwareService.ambilLokasi();
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
        });
      }
    } on HardwareException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.pesan)));
    } catch (e) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Gagal mengambil lokasi.')));
    } finally {
      if (mounted) setState(() => _mencariLokasi = false);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate() || _kategoriId == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    await DatabaseHelper.instance.tambahTransaksi(Transaksi(
      jenis: _jenis,
      nominal: double.parse(_nominalCtrl.text),
      kategoriId: _kategoriId!,
      tanggal: _tanggal,
      catatan:
          _catatanCtrl.text.trim().isEmpty ? null : _catatanCtrl.text.trim(),
      fotoPath: _fotoPath,
      latitude: _lat,
      longitude: _lng,
    ));
    if (_jenis == 'pengeluaran') {
      await NotifikasiService.instance.cekAnggaran(_kategoriId!);
    }
    messenger.showSnackBar(const SnackBar(content: Text('Transaksi disimpan')));
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'pengeluaran', label: Text('Pengeluaran')),
                ButtonSegment(value: 'pemasukan', label: Text('Pemasukan')),
              ],
              selected: {_jenis},
              onSelectionChanged: (s) {
                setState(() => _jenis = s.first);
                _muatKategori();
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nominalCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder()),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Nominal wajib diisi';
                if (double.tryParse(v) == null || double.parse(v) <= 0) {
                  return 'Nominal harus lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _kategoriId,
              decoration: const InputDecoration(
                  labelText: 'Kategori', border: OutlineInputBorder()),
              items: _kategori
                  .map((k) => DropdownMenuItem<int>(
                      value: k['id'] as int, child: Text(k['nama'] as String)))
                  .toList(),
              onChanged: (v) => setState(() => _kategoriId = v),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today)),
                child: Text(tanggalPendek(_tanggal)),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _catatanCtrl,
              decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),

            // ---- Bukti & lokasi (hardware) ----
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pilihFoto,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Foto Struk'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _mencariLokasi ? null : _ambilLokasi,
                    icon: _mencariLokasi
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location),
                    label: const Text('Lokasi'),
                  ),
                ),
              ],
            ),
            if (_fotoPath != null) ...[
              const SizedBox(height: 12),
              Stack(
                alignment: Alignment.topRight,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(_fotoPath!),
                        height: 180, width: double.infinity, fit: BoxFit.cover),
                  ),
                  IconButton.filled(
                    onPressed: () => setState(() => _fotoPath = null),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ],
            if (_lat != null && _lng != null) ...[
              const SizedBox(height: 12),
              InputChip(
                avatar: const Icon(Icons.place, size: 18),
                label: Text(
                    '${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}'),
                onDeleted: () => setState(() {
                  _lat = null;
                  _lng = null;
                }),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _simpan,
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
